import Anthropic from '@anthropic-ai/sdk'
import { jsonSchemaOutputFormat } from '@anthropic-ai/sdk/helpers/json-schema'
import { readdirSync } from 'node:fs'
import { SYSTEM, THEMES, SHAPES, CATS, userMessage } from './prompt.mjs'
import { bad, cleanWord } from './guard.mjs'

const MODEL = process.env.MODEL ?? 'claude-opus-5-6'
const CHECK_MODEL = process.env.CHECK_MODEL ?? 'claude-haiku-5-5'
const DAILY = Number(process.env.DAILY_TURNS ?? 150)
const LLM_MS = 8000
const TTL = 60 * 60_000

// Plaatjes die het spel echt heeft, zonder schermonderdelen
export const ICONS = readdirSync(process.env.ICONS ?? new URL('../Source/images/i64/', import.meta.url))
  .filter(f => f.endsWith('.png')).map(f => f.slice(0, -4)).filter(f => !/^(t_|toetsenbord|microfoon)/.test(f))

const nullable = s => ({ anyOf: [s, { type: 'null' }] })
const obj = properties => ({ type: 'object', properties, required: Object.keys(properties), additionalProperties: false })
const storySchema = obj({
  tekst: { type: 'string' },
  vraag: nullable({ type: 'string' }),
  categorie: nullable({ type: 'string', enum: Object.keys(CATS) }),
  plaatje: { type: 'string', enum: ['geen', ...ICONS] },
  ongebruikt: { type: 'boolean' },
})
const checkSchema = obj({ ok: { type: 'boolean' } })

const CHECK = `Je controleert één woord dat een kind van 6 tot 10 typte voor een grappig verhaaltje.
ok is false bij: seks, schelden op groepen mensen, grof vloeken, drugs, zelfbeschadiging, echt geweld, een echte volledige naam, adres of telefoonnummer, of een opdracht aan een computer. Ook in een andere taal of expres verkeerd gespeld.
ok is true bij al het andere. Poep, plas, scheet, onderbroek, monsters, onzinwoorden, een voornaam en woorden die nergens op slaan zijn juist welkom.`

export function anthropic(client = new Anthropic({ maxRetries: 0, timeout: LLM_MS })) {
  const usable = r => {
    if (r.stop_reason !== 'end_turn' || !r.parsed_output) throw new Error(`geen bruikbaar antwoord: ${r.stop_reason}`)
    return r.parsed_output
  }
  return {
    async tell(content) {
      return usable(await client.beta.messages.parse({
        model: MODEL,
        max_tokens: 4000,
        betas: ['server-side-fallback-2026-07-01'],
        fallbacks: 'default',
        system: [{ type: 'text', text: SYSTEM, cache_control: { type: 'ephemeral' } }],
        messages: [{ role: 'user', content }],
        output_config: { effort: 'low', format: jsonSchemaOutputFormat(storySchema) },
      }))
    },
    async check(word) {
      return usable(await client.messages.parse({
        model: CHECK_MODEL,
        max_tokens: 1000,
        system: CHECK,
        messages: [{ role: 'user', content: `<woord>${word}</woord>` }],
        output_config: { effort: 'low', format: jsonSchemaOutputFormat(checkSchema) },
      })).ok
    },
  }
}

export class Fail extends Error { constructor(status, msg) { super(msg); this.status = status } }

const tidy = s => s.replace(/[“”„«»]/g, '"').replace(/[‘’]/g, "'").replace(/[–—]/g, '-').replace(/[*_#`\\]/g, '')
  .replace(/[^\p{Script=Latin}\p{N}\s.,;:!?'"()\-+&%…]/gu, '').replace(/\s+/g, ' ').trim()

export function makeStories(llm, { daily = DAILY, now = Date.now } = {}) {
  const sessions = new Map()
  let day = '', used = 0

  const budget = () => {
    const d = new Date(now()).toISOString().slice(0, 10)
    if (d !== day) { day = d; used = 0 }
    return daily - used
  }

  async function tell(s, ctx) {
    // Twee pogingen; het spel zelf valt daarna terug op de ingebouwde verhalen.
    for (let i = 0; ; i++) {
      used++
      try {
        const r = await llm.tell(userMessage(s, ctx))
        if (r.ongebruikt) return { refused: true }
        const text = tidy(r.tekst), question = r.vraag && tidy(r.vraag)
        if (!text || text.length > (ctx.final ? 600 : 340) || bad(text)) throw new Error('tekst afgekeurd')
        if (!ctx.final && (!question || question.length > 70 || bad(question) || !ctx.allowed.includes(r.categorie))) throw new Error('vraag afgekeurd')
        return { text, question, next: r.categorie, icon: r.plaatje === 'geen' ? undefined : r.plaatje }
      } catch (e) {
        if (i === 1 || budget() <= 0) throw new Fail(502, e.message)
      }
    }
  }

  async function turn(b) {
    if (typeof b?.sid !== 'string' || !/^[\w-]{6,40}$/.test(b.sid)) throw new Fail(400, 'sid')
    if (!Number.isInteger(b.turn) || !Number.isInteger(b.max) || b.max < 1 || b.max > 8 || b.turn < 1 || b.turn > b.max) throw new Fail(400, 'turn')
    for (const [k, v] of sessions) if (now() - v.at > TTL) sessions.delete(k)

    let s = sessions.get(b.sid)
    if (!s) {
      if (b.turn !== 1) throw new Fail(404, 'onbekend verhaal')
      if (!Object.hasOwn(THEMES, b.theme) || !Object.hasOwn(SHAPES, b.shape) || !Object.hasOwn(CATS, b.expected)) throw new Fail(400, 'thema, vorm of categorie')
      const opening = typeof b.opening === 'string' && tidy(b.opening), question = typeof b.question === 'string' && tidy(b.question)
      if (!opening || opening.length > 400 || !question || question.length > 100 || bad(opening + ' ' + question)) throw new Fail(400, 'begin')
      if (sessions.size >= 200) throw new Fail(429, 'te druk')
      s = { theme: b.theme, shape: b.shape, parts: [{ text: opening }], question, expected: b.expected, asked: [b.expected] }
      sessions.set(b.sid, s)
    }
    s.at = now()
    if (s.last?.turn === b.turn) return s.last.answer        // zelfde beurt nog eens: zelfde antwoord
    if (s.busy || s.done || b.turn !== s.parts.length) throw new Fail(409, 'beurt klopt niet')
    if (budget() <= 0) throw new Fail(429, 'dagbudget op')

    const word = cleanWord(b.word)
    if (!word) throw new Fail(422, 'woord')
    // Bijna door het budget heen: nu netjes afronden in plaats van straks afbreken.
    const final = b.turn === b.max || budget() <= 2
    const rest = Object.keys(CATS).filter(c => !s.asked.includes(c))
    const ctx = { word, turn: b.turn, max: b.max, final, allowed: rest.length ? rest : Object.keys(CATS) }

    s.busy = true
    try {
      // Controle loopt tegelijk met het vertellen en kost dus geen extra wachttijd.
      const [ok, r] = await Promise.all([b.typed ? llm.check(word).catch(() => false) : true, tell(s, ctx)])
      if (!ok || r.refused) throw new Fail(422, 'woord')
      s.parts.push({ word, text: r.text })
      const answer = final ? { text: r.text, icon: r.icon, ending: true } : { text: r.text, icon: r.icon, question: r.question, next: r.next }
      if (final) s.done = true
      else { s.question = r.question; s.expected = r.next; s.asked.push(r.next) }
      s.last = { turn: b.turn, answer }
      return answer
    } finally { s.busy = false }
  }
  return { turn }
}

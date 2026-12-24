import test from 'node:test'
import assert from 'node:assert/strict'
import { makeStories, anthropic, ICONS } from './story.mjs'
import { makeServer } from './server.mjs'
import { cleanWord, bad } from './guard.mjs'
import { SYSTEM } from './prompt.mjs'

const good = c => {
  const final = c.includes('SLOT')
  const word = c.match(/<woord>(.*)<\/woord>/)[1]
  const next = final ? null : c.match(/volgende vraag: (\w+)/)[1]
  return { tekst: `Daar kwam “${word}” aan — héél vrolijk! 🎉`, vraag: final ? null : 'Wat nu?', categorie: next, plaatje: 'geen', ongebruikt: false }
}
const mk = (over = {}, opt) => { const calls = []; return Object.assign(makeStories({ tell: async c => { calls.push(c); return good(c) }, check: async () => true, ...over }, opt), { calls }) }
const b = (turn, word = 'stofzuiger', x = {}) => ({ sid: 'abcdef1', turn, max: 5, theme: 'bos', shape: 'zoektocht', opening: 'Er was eens Flap.', question: 'Wie helpt?', expected: 'dier', word, ...x })
const status = n => e => e.status === n

test('heel verhaal: elke categorie één keer, einde op beurt 5, tekens passen in het font', async () => {
  const s = mk(), cats = ['dier']
  for (let t = 1; t <= 5; t++) {
    const r = await s.turn(b(t, 'woord' + 'abcde'[t - 1]))
    assert.doesNotMatch(r.text, /[“”—🎉]/u)
    if (t < 5) cats.push(r.next); else assert.equal(r.ending, true)
  }
  assert.equal(new Set(cats).size, 5)
  assert.match(s.calls[4], /worda, wordb|woorda, woordb/)
  await assert.rejects(s.turn(b(6, 'x', { max: 6 })), status(409))
})
test('herhaalde beurt geeft zelfde antwoord zonder tweede aanroep', async () => {
  const s = mk(); const a = await s.turn(b(1)); assert.deepEqual(await s.turn(b(1)), a); assert.equal(s.calls.length, 1)
})
test('stout woord: 422, ook als alleen het model het ziet', async () => {
  await assert.rejects(mk().turn(b(1, 'k.u.t')), status(422))
  await assert.rejects(mk({ check: async () => false }).turn(b(1, 'iets', { typed: true })), status(422))
  await assert.rejects(mk({ check: async () => { throw new Error('stuk') } }).turn(b(1, 'iets', { typed: true })), status(422))
  await assert.rejects(mk({ tell: async c => ({ ...good(c), ongebruikt: true }) }).turn(b(1)), status(422))
})
test('slechte modeltekst: één nieuwe poging, daarna 502 en het verhaal kan door', async () => {
  let n = 0
  const s = mk({ tell: async c => (++n === 1 ? { ...good(c), tekst: 'x'.repeat(900) } : good(c)) })
  assert.ok((await s.turn(b(1))).text); assert.equal(n, 2)
  const d = mk({ tell: async c => ({ ...good(c), tekst: 'wat een klootzak' }) })
  await assert.rejects(d.turn(b(1)), status(502))
  await assert.rejects(d.turn(b(1)), status(502))
})
test('budget: rondt op tijd af en stopt dan', async () => {
  const s = mk({}, { daily: 3 })
  assert.ok(!(await s.turn(b(1))).ending)
  assert.equal((await s.turn(b(2))).ending, true)
  await s.turn(b(1, 'kip', { sid: 'zzzzzz1' }))
  await assert.rejects(s.turn(b(1, 'kip', { sid: 'zzzzzz2' })), status(429))
})
test('rare invoer', async () => {
  for (const x of [{ sid: '../' }, { theme: 'constructor' }, { turn: 0 }, { max: 99 }, { opening: 'x'.repeat(500) }, { word: 'x'.repeat(50) }, { word: 5 }])
    await assert.rejects(mk().turn(b(1, 'kip', x)), e => e.status === 400 || e.status === 422)
  await assert.rejects(mk().turn(b(2)), status(404))
})
test('filter', () => {
  for (const w of ['kaka', 'poep', 'scheet', 'eikel', 'hoera', 'pikdonker', 'pinguïn', 'T-rex', "opa's bril"]) assert.ok(cleanWord(w), w)
  for (const w of ['kut', 'K U T', 'f@ck fuck', 'kank3r', '0612345678', '', null]) assert.equal(cleanWord(w), null, String(w))
  assert.equal(bad('Dat is zo leuk, uit de kast!'), false)
})
test('http: token, omvang en antwoord', async t => {
  const srv = makeServer(mk(), 'geheim').listen(0); t.after(() => srv.close())
  const url = `http://127.0.0.1:${srv.address().port}/v1/turn`
  const post = (body, tok = 'geheim') => fetch(url, { method: 'POST', headers: { authorization: `Bearer ${tok}` }, body })
  assert.equal((await post('{}', 'fout')).status, 401)
  assert.equal((await post('{')).status, 400)
  assert.equal((await post('x'.repeat(5000))).status, 413)
  const r = await post(JSON.stringify(b(1))); assert.equal(r.status, 200); assert.equal((await r.json()).question, 'Wat nu?')
})
test('SDK-verzoek heeft de juiste vorm', async () => {
  const seen = []
  const { default: Anthropic } = await import('@anthropic-ai/sdk')
  const client = new Anthropic({ apiKey: 'test', baseURL: 'http://127.0.0.1:1', maxRetries: 0, fetch: async (u, i) => {
    const req = JSON.parse(i.body); seen.push({ u: String(u), req, h: new Headers(i.headers) })
    const out = req.output_config.format.schema.properties.ok ? { ok: true } : { tekst: 'Hoi.', vraag: null, categorie: null, plaatje: 'geen', ongebruikt: false }
    return new Response(JSON.stringify({ id: 'm', type: 'message', role: 'assistant', model: req.model, stop_reason: 'end_turn', content: [{ type: 'text', text: JSON.stringify(out) }], usage: { input_tokens: 1, output_tokens: 1 } }), { headers: { 'content-type': 'application/json' } })
  } })
  const llm = anthropic(client)
  assert.equal((await llm.tell('hoi')).tekst, 'Hoi.'); assert.equal(await llm.check('kip'), true)
  assert.equal(seen[0].req.fallbacks, 'default'); assert.match(seen[0].h.get('anthropic-beta'), /server-side-fallback/)
  assert.equal(seen[0].req.system[0].text, SYSTEM); assert.equal(seen[0].req.temperature, undefined)
  assert.ok(ICONS.includes('stofzuiger') && !ICONS.includes('toetsenbord'))
})

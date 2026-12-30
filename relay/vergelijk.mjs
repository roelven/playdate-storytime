// Blinde vergelijking: ingebouwde verhalen tegen de AI-verteller, met dezelfde vijf woorden.
//   node vergelijk.mjs            maakt ../build/vergelijk.html (kost echt geld, zie de schatting aan het eind)
//   MODEL=claude-haiku-5-5 node vergelijk.mjs
import Anthropic from '@anthropic-ai/sdk'
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
import { makeStories, anthropic } from './story.mjs'

const MODEL = process.env.MODEL ?? 'claude-opus-5-6'
const rondes = JSON.parse(readFileSync(new URL('./vergelijk-ingebouwd.json', import.meta.url)))
// Dollar per miljoen tokens: invoer, uitvoer, cache schrijven, cache lezen. Prijzen van december 2026.
const PRIJS = { 'claude-opus-5-6': [4, 20, 5, .2], 'claude-haiku-5-5': [.1, .5, .125, .01] }
let kosten = 0, onbekend = false
const meet = fn => async args => {
  const r = await fn(args), u = r.usage
  const p = PRIJS[Object.keys(PRIJS).find(k => r.model?.startsWith(k))]
  if (p) kosten += (u.input_tokens * p[0] + u.output_tokens * p[1] + (u.cache_creation_input_tokens ?? 0) * p[2] + (u.cache_read_input_tokens ?? 0) * p[3]) / 1e6
  else onbekend = true
  return r
}
let echt
try { echt = new Anthropic({ maxRetries: 0, timeout: 8000 }) } catch (e) { stop(e.message) }
const llm = anthropic({
  beta: { messages: { parse: meet(a => echt.beta.messages.parse(a)) } },
  messages: { parse: meet(a => echt.messages.parse(a)) },
})
const verhalen = makeStories(llm, { daily: 200 })

function stop(waarom) {
  console.error(`\nHet lukt niet: ${waarom}\nLog in met "ant auth login" of zet ANTHROPIC_API_KEY. Zie README.md.`)
  process.exit(1)
}

const tijden = [], mis = [], paren = []
for (const [i, r] of rondes.entries()) {
  const sid = `vergelijk-${Date.now()}-${i}`
  const beurten = []
  let vraag = r.question, cat = r.expected
  try {
    for (let turn = 1; turn <= 5; turn++) {
      // de AI kiest zelf de volgorde van de vragen, maar krijgt per soort vraag hetzelfde woord
      const woord = r.woorden[cat], t = Date.now()
      const a = await verhalen.turn({ sid, turn, max: 5, theme: r.theme, shape: r.shape, opening: r.opening, question: vraag, expected: r.expected, word: woord, typed: true })
      tijden.push(Date.now() - t)
      beurten.push({ vraag, woord, tekst: a.text })
      vraag = a.question; cat = a.next
    }
    paren.push({ opening: r.opening, a: r.beurten, b: beurten })
    console.log(`verhaal ${i + 1} van ${rondes.length} klaar`)
  } catch (e) {
    mis.push(`verhaal ${i + 1}, beurt ${beurten.length + 1}, "${r.woorden[cat]}": ${e.message}`)
    console.log(`verhaal ${i + 1} van ${rondes.length} mislukt`)
    if (i === 0 && !beurten.length && e.status !== 422) stop(e.message)
  }
}
if (!paren.length) stop('geen enkel AI-verhaal is gelukt:\n' + mis.join('\n'))

tijden.sort((a, b) => a - b)
const sec = q => (tijden[Math.min(tijden.length - 1, Math.floor(tijden.length * q))] / 1000).toFixed(1)
const cijfers = [`Model: ${MODEL}`,
  `Wachttijd per beurt: meestal ${sec(.5)} s, 1 op de 10 langer dan ${sec(.9)} s, langste ${sec(1)} s`,
  `Kosten: $${kosten.toFixed(2)} voor deze test, ongeveer $${(kosten / rondes.length).toFixed(3)} per verhaal${onbekend ? ' (niet alles meegeteld: onbekend model)' : ''}`,
  `Mislukt: ${mis.length} van ${rondes.length}`, ...mis]

const data = paren.map(p => {
  const om = Math.random() < .5
  return { opening: p.opening, links: om ? p.b : p.a, rechts: om ? p.a : p.b, ai: om ? 'links' : 'rechts' }
})
const json = JSON.stringify({ data, cijfers }).replace(/</g, '\\u003c')
mkdirSync(new URL('../build/', import.meta.url), { recursive: true })
writeFileSync(new URL('../build/vergelijk.html', import.meta.url), `<!doctype html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Welk verhaal is leuker?</title>
<style>
body{font:18px/1.5 system-ui,sans-serif;max-width:1100px;margin:0 auto;padding:16px;color:#111;background:#fff}
.paar{border-top:3px solid #111;padding:16px 0 32px}.twee{display:grid;grid-template-columns:1fr 1fr;gap:24px}
@media(max-width:700px){.twee{grid-template-columns:1fr}}
.v{color:#555;margin:12px 0 0}.v b{color:#111}p{margin:4px 0}
label{display:inline-block;border:2px solid #111;border-radius:8px;padding:8px 14px;margin:12px 8px 0 0;cursor:pointer}
label:has(:checked){background:#111;color:#fff}label:has(:focus-visible){outline:3px solid #06c}input{accent-color:#111}
button{font:inherit;padding:10px 18px;border:0;border-radius:8px;background:#111;color:#fff;cursor:pointer}
</style>
<h1>Welk verhaal is leuker?</h1>
<p>Links en rechts krijgen dezelfde vijf woorden. Lees ze voor, kies de leukste, en bekijk onderaan de uitslag.</p>
<div id="lijst"></div><button id="klaar">Toon de uitslag</button><div id="uitslag" aria-live="polite"></div>
<script>
const D=${json}
const el=(t,x,c)=>{const e=document.createElement(t);if(x!=null)e.textContent=x;if(c)e.className=c;return e}
D.data.forEach((p,i)=>{
  const s=el('section',null,'paar');s.append(el('h2','Verhaal '+(i+1)),el('p',p.opening))
  const g=el('div',null,'twee')
  for(const k of['links','rechts']){const d=el('div');d.append(el('h3',k==='links'?'Links':'Rechts'))
    for(const b of p[k]){const v=el('p',b.vraag+' ','v');v.append(el('b',b.woord));d.append(v,el('p',b.tekst))}
    g.append(d)}
  s.append(g)
  for(const[k,t]of[['links','Links is leuker'],['rechts','Rechts is leuker'],['gelijk','Even leuk']]){
    const l=el('label'),r=el('input');r.type='radio';r.name='p'+i;r.value=k;l.append(r,' '+t);s.append(l)}
  document.getElementById('lijst').append(s)})
document.getElementById('klaar').onclick=()=>{
  let ai=0,ing=0,gelijk=0,leeg=0
  const u=document.getElementById('uitslag');u.replaceChildren()
  const per=el('ul')
  D.data.forEach((p,i)=>{const c=document.querySelector('input[name=p'+i+']:checked')?.value
    if(!c)leeg++;else if(c==='gelijk')gelijk++;else if(c===p.ai)ai++;else ing++
    per.append(el('li','Verhaal '+(i+1)+': de AI stond '+p.ai))})
  u.append(el('h2','AI '+ai+', ingebouwd '+ing+', even leuk '+gelijk+(leeg?', niet gekozen '+leeg:'')),per)
  for(const c of D.cijfers)u.append(el('p',c))}
</script></html>`)
console.log(`\n${cijfers.join('\n')}\n\nOpen build/vergelijk.html om blind te kiezen.`)

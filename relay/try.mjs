// Speel één verhaal in de terminal met het echte model:
//   node try.mjs bos zoektocht stofzuiger kaka spijkers maan vuurtoren
import { makeStories, anthropic } from './story.mjs'
const [theme = 'bos', shape = 'zoektocht', ...words] = process.argv.slice(2)
const s = makeStories(anthropic()), sid = 'probeer-' + Date.now()
const w = words.length ? words : ['stofzuiger', 'kaka', 'spijkers', 'maan', 'vuurtoren']
const opening = 'Op een ochtend was er iets heel raars aan de hand.', question = 'Wie ziet het als eerste?'
console.log(`${opening}\n  ? ${question}`)
for (let i = 0; i < w.length; i++) {
  const t = Date.now()
  const r = await s.turn({ sid, turn: i + 1, max: w.length, theme, shape, opening, question, expected: 'dier', word: w[i], typed: true })
  console.log(`  > ${w[i]}  (${Date.now() - t} ms)\n${r.text}${r.question ? `\n  ? ${r.question} [${r.next}]` : ''}`)
}

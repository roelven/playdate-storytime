// Speelt de verzoeken uit een Simulator-run na tegen de echte relay, over http, met een nep-verteller.
import { readFileSync } from 'node:fs'
import { makeStories } from './story.mjs'
import { makeServer } from './server.mjs'
const { sent } = JSON.parse(readFileSync(process.argv[2]))
const llm = {
  check: async () => true,
  tell: async c => {
    const word = c.match(/<woord>(.*)<\/woord>/)[1], final = c.includes('SLOT')
    return { tekst: `Hallo ${word}!`, vraag: final ? null : 'Wat nu?', categorie: final ? null : c.match(/volgende vraag: (\w+)/)[1], plaatje: 'geen', ongebruikt: word === 'tractor' }
  },
}
const srv = makeServer(makeStories(llm), 'mock').listen(0, '127.0.0.1')
await new Promise(r => srv.once('listening', r))
let fout = sent.length < 5
for (const q of sent) {
  const r = await fetch(`http://127.0.0.1:${srv.address().port}/v1/turn`, { method: 'POST', headers: { authorization: 'Bearer mock' }, body: JSON.stringify(q) })
  const want = q.word === 'tractor' ? 422 : 200
  console.log(`replay beurt ${q.turn} "${q.word}" -> ${r.status}`)
  if (r.status !== want) { fout = true; console.log(await r.text()) }
}
srv.close()
process.exit(fout ? 1 : 0)

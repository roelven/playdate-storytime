import { createServer } from 'node:http'
import { timingSafeEqual, createHash } from 'node:crypto'
import { pathToFileURL } from 'node:url'
import { makeStories, anthropic, Fail } from './story.mjs'

const hash = s => createHash('sha256').update(s).digest()

export function makeServer(stories, token) {
  const want = hash(`Bearer ${token}`)
  return createServer(async (req, res) => {
    const send = (status, o) => {
      const d = Buffer.from(JSON.stringify(o))
      res.writeHead(status, { 'content-type': 'application/json; charset=utf-8', 'content-length': d.length, connection: 'close' }).end(d)
    }
    try {
      if (req.method === 'GET' && req.url === '/healthz') return send(200, { ok: true })
      if (req.method !== 'POST' || req.url !== '/v1/turn') return send(404, { error: 'niet gevonden' })
      if (!timingSafeEqual(hash(req.headers.authorization ?? ''), want)) return send(401, { error: 'token' })
      let size = 0
      const chunks = []
      for await (const c of req) {
        if ((size += c.length) > 4096) throw new Fail(413, 'te groot')
        chunks.push(c)
      }
      let body
      try { body = JSON.parse(Buffer.concat(chunks)) } catch { throw new Fail(400, 'json') }
      const t = Date.now()
      const answer = await stories.turn(body)
      console.log(`beurt ${body.turn} ok ${Date.now() - t}ms`)   // bewust geen woorden of verhalen in het log
      send(200, answer)
    } catch (e) {
      const status = e instanceof Fail ? e.status : 500
      console.error(`fout ${status}: ${e.message}`)
      if (!res.headersSent) send(status, { error: e instanceof Fail ? e.message : 'fout' })
    }
  })
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const token = process.env.RELAY_TOKEN
  if (!token || token.length < 20) { console.error('Zet RELAY_TOKEN (minstens 20 tekens), bijvoorbeeld: openssl rand -hex 24'); process.exit(1) }
  const port = Number(process.env.PORT ?? 8787)
  makeServer(makeStories(anthropic()), token).listen(port, () => console.log(`Verhalenrelay luistert op ${port}`))
}

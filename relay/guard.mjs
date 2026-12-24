import { readFileSync } from 'node:fs'

const whole = new Set(), part = []
for (const l of readFileSync(process.env.BLOCKLIST ?? new URL('../Source/data/blocklist.txt', import.meta.url), 'utf8').split('\n')) {
  const w = l.trim()
  if (!w || w.startsWith('#')) continue
  w.startsWith('~') ? part.push(w.slice(1)) : whole.add(w)
}
const LEET = { 0: 'o', 1: 'i', 3: 'e', 4: 'a', 5: 's', 7: 't', '@': 'a', $: 's' }

export function bad(text) {
  const norm = text.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[013457@$]/g, c => LEET[c])
  const words = norm.match(/[a-z]+/g) ?? []
  return words.some(w => whole.has(w) || part.some(p => w.includes(p)))
}

/** Invoer: ook uit elkaar getrokken letters ("k u t") tellen als één woord. */
export function cleanWord(raw) {
  if (typeof raw !== 'string') return null
  const w = raw.normalize('NFC').replace(/[^\p{L}\p{N}\s'-]/gu, '').replace(/\s+/g, ' ').trim()
  if (!w || w.length > 30 || /\d{4}/.test(w)) return null
  return bad(raw) || bad(raw.replace(/[^\p{L}\p{N}@$]/gu, '')) ? null : w
}

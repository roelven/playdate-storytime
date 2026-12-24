// Renders OpenMoji icons and the Andika font to 1-bit Playdate assets.
// Needs Playwright + Chromium. Output is committed, so only rerun after editing icons.json.
import { createRequire } from 'node:module'
import { readFileSync, writeFileSync, mkdirSync, rmSync } from 'node:fs'
import { execSync } from 'node:child_process'
const require = createRequire(import.meta.url)
let pw
try { pw = require('playwright') } catch { pw = require(execSync('npm root -g').toString().trim() + '/playwright') }
const here = new URL('.', import.meta.url).pathname
const out = here + '../Source/'
const icons = JSON.parse(readFileSync(here + 'icons.json'))
const uri = s => 'data:image/svg+xml;base64,' + Buffer.from(s.replace('<svg ', '<svg width="288" height="288" ')).toString('base64')
const save = (p, d) => writeFileSync(out + p, Buffer.from(d.split(',')[1], 'base64'))

const browser = await pw.chromium.launch()
const page = await browser.newPage()

for (const size of [96, 64]) {
  mkdirSync(`${out}images/i${size}`, { recursive: true })
  for (const [id, hex] of Object.entries(icons)) {
    const dir = here + 'node_modules/openmoji/'
    const color = readFileSync(hex === 'custom' ? `${here}${id}.svg` : `${dir}color/svg/${hex}.svg`, 'utf8')
    const line = hex === 'custom' ? color.replace(/<(path|circle) class="fill" fill="#9b9b9b"[^>]*>/g, '') : readFileSync(`${dir}black/svg/${hex}.svg`, 'utf8')
    save(`images/i${size}/${id}.png`, await page.evaluate(async ([c, l, n]) => {
      const load = async s => { const i = new Image(); i.src = s; await i.decode(); return i }
      const px = async (s) => { const k = document.createElement('canvas'); k.width = k.height = n; const g = k.getContext('2d'); g.imageSmoothingQuality = 'high'; const m = n * 0.06; g.drawImage(await load(s), -m, -m, n + 2 * m, n + 2 * m); return g.getImageData(0, 0, n, n).data }
      const C = await px(c), L = await px(l)
      const k = document.createElement('canvas'); k.width = k.height = n
      const g = k.getContext('2d'), o = g.createImageData(n, n)
      const bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
      for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
        const i = (y * n + x) * 4
        const ink = L[i + 3] / 255 * (1 - (L[i] + L[i + 1] + L[i + 2]) / 765)
        const lum = (C[i] * .3 + C[i + 1] * .59 + C[i + 2] * .11) / 255
        const inside = C[i + 3] > 110
        const shade = lum < .3 ? .6 : lum < .5 ? .3 : lum < .68 ? .125 : 0   // calm, readable dither
        const black = ink > .42 || (inside && shade > (bayer[(y % 4) * 4 + x % 4] + .5) / 16)
        o.data[i] = o.data[i + 1] = o.data[i + 2] = black ? 0 : 255
        o.data[i + 3] = black || inside ? 255 : 0
      }
      g.putImageData(o, 0, 0); return k.toDataURL()
    }, [uri(color), uri(line), size]))
  }
}

const chars = [...' !"#%&\'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_abcdefghijklmnopqrstuvwxyzÄÉËÏÖÜßàáäçèéêëíïñóôöùúûü…']
rmSync(out + 'fonts', { recursive: true, force: true })
mkdirSync(out + 'fonts', { recursive: true })
for (const [name, weight, size, W, H] of [['Andika', 400, 20, 28, 32], ['Andika-Bold', 700, 20, 28, 32], ['Andika-Big', 700, 28, 40, 44], ['Andika-Small', 700, 13, 20, 20]]) {
  const b64 = readFileSync(`${here}node_modules/@fontsource/andika/files/andika-latin-${weight}-normal.woff2`).toString('base64')
  const r = await page.evaluate(async ([b64, name, size, W, H, chars]) => {
    const f = new FontFace(name, `url(data:font/woff2;base64,${b64})`); await f.load(); document.fonts.add(f)
    const cols = 16, k = document.createElement('canvas'); k.width = cols * W; k.height = Math.ceil(chars.length / cols) * H
    const g = k.getContext('2d'); g.font = `${size}px ${name}`; g.textBaseline = 'alphabetic'
    const widths = chars.map((c, i) => { const x = (i % cols) * W, y = Math.floor(i / cols) * H; g.save(); g.beginPath(); g.rect(x, y, W, H); g.clip(); g.fillText(c, x + 1, y + Math.round(H * .76)); g.restore(); return Math.min(W, Math.round(g.measureText(c).width) + 1) })
    const d = g.getImageData(0, 0, k.width, k.height)
    for (let i = 0; i < d.data.length; i += 4) { const on = d.data[i + 3] > 105; d.data[i] = d.data[i + 1] = d.data[i + 2] = 0; d.data[i + 3] = on ? 255 : 0 }
    g.putImageData(d, 0, 0); return { png: k.toDataURL(), widths }
  }, [b64, name, size, W, H, chars])
  save(`fonts/${name}-table-${W}-${H}.png`, r.png)
  writeFileSync(`${out}fonts/${name}.fnt`, 'tracking=0\n' + chars.map((c, i) => `${c === ' ' ? 'space' : c}\t${r.widths[i]}`).join('\n') + '\n')
}
// Startscherm-kaart en icoon
mkdirSync(out + 'launcher', { recursive: true })
const machine = 'data:image/png;base64,' + readFileSync(here + 'machine.png').toString('base64')
for (const [name, w, h] of [['card', 350, 155], ['icon', 32, 32]]) {
  save(`launcher/${name}.png`, await page.evaluate(async ([src, w, h]) => {
    const i = new Image(); i.src = src; await i.decode()
    const k = document.createElement('canvas'); k.width = w; k.height = h
    const g = k.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, w, h); g.imageSmoothingQuality = 'high'
    if (w > 100) {
      g.drawImage(i, 4, 2, i.width * 150 / i.height, 150)
      g.fillStyle = '#000'; g.font = '27px Andika-Big'
      ;['De', 'Verhalen-', 'machine'].forEach((t, n) => g.fillText(t, 204, 50 + n * 36))
    } else g.drawImage(i, 52, 60, 84, 84, 0, 0, 32, 32)
    const d = g.getImageData(0, 0, w, h)
    for (let p = 0; p < d.data.length; p += 4) d.data[p] = d.data[p + 1] = d.data[p + 2] = d.data[p] > 150 ? 255 : 0
    g.putImageData(d, 0, 0); return k.toDataURL()
  }, [machine, w, h]))
}
await browser.close()

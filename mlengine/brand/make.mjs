import { createRequire } from 'node:module'; const { chromium } = createRequire('/home/user/x.js')('playwright'); import fs from 'node:fs';
// Sky blue, ice white, midnight blue
const A = '#6ec6ff', W = '#eaf3fc', K = '#0a1530';
export const mark = (x, y, k, m = W, l = A, w = 7) => `<g transform="translate(${x} ${y}) scale(${k})" fill="none" stroke-width="${w}" stroke-linejoin="miter" stroke-miterlimit="6"><path stroke="${m}" d="M8 52V13L25 37 42 13V52"/><path stroke="${l}" stroke-linecap="butt" d="M42 24V48.500H59"/></g>`;
const svg = (w, h, b) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${b}</svg>`;
const F = 'font-family="Inter Display, Inter"';
const app = `<rect width="128" height="128" rx="26" fill="${K}"/><rect x=".75" y=".75" width="126.500" height="126.500" rx="25.500" fill="none" stroke="#fff" stroke-opacity=".16" stroke-width="1.500"/>` + mark(13, 21, 1.6);
const out = {
  app_icon: [128, 128, app],
  icon_256: [256, 256, `<rect width="256" height="256" rx="52" fill="${K}"/>` + mark(26, 42, 3.2)],
  splash: [800, 600, mark(332, 160, 2.05) + `<text x="400" y="372" ${F} font-size="46" font-weight="300" letter-spacing="1" text-anchor="middle" fill="${W}">ML Engine</text><text x="400" y="560" ${F} font-size="14" text-anchor="middle" fill="#8ca0c0">Built on Godot Engine 4.8, MIT license</text>`],
  preview: [1600, 900, `<rect width="1600" height="900" fill="${K}"/>` + mark(630, 190, 5) + `<text x="800" y="650" ${F} font-size="96" font-weight="300" text-anchor="middle" fill="${W}">ML Engine</text>`],
  charter: [1600, 1500, charter()],
};
function charter() {
  const T = (x, y, z, c, s, o = '') => `<text x="${x}" y="${y}" ${F} font-size="${z}" fill="${c}" ${o}>${s}</text>`, thin = 'font-weight="300"', M = '#8ca0c0';
  const word = (x, y, c) => T(x, y, 58, c, 'ML Engine', thin + ' text-anchor="middle"');
  const sw = [['Bleu de nuit', K, 'Fonds, logo', W], ['Bleu panneau', '#14203b', "Panneaux de l'éditeur", W], ['Bleu ciel', A, 'Le L, boutons, sélection', K], ['Bleu ciel clair', '#cfeaff', 'Fonds clairs', K], ['Blanc glacé', W, 'Textes, le M', K]];
  return `<rect width="1600" height="1500" fill="${K}"/>`
    + mark(110, 105, 4.2) + T(480, 235, 104, W, 'ML Engine', thin) + T(486, 300, 26, M, 'Charte graphique')
    + sw.map(([n, c, u, t], i) => `<rect x="${100 + i * 280}" y="430" width="280" height="300" fill="${c}"/>` + T(124 + i * 280, 630, 27, t, n) + T(124 + i * 280, 664, 20, t, c.toUpperCase()) + T(124 + i * 280, 698, 18, t, u)).join('') + `<rect x="100.500" y="430.500" width="1399" height="299" fill="none" stroke="#2a3a5e"/>`
    + `<rect x="100" y="790" width="453" height="330" fill="#14203b"/>` + mark(238, 838, 2.7) + word(326, 1068, W)
    + `<rect x="573" y="790" width="454" height="330" fill="${A}"/>` + mark(711, 838, 2.7, K, '#ffffff') + word(800, 1068, K)
    + `<rect x="1047" y="790" width="453" height="330" fill="${W}"/>` + mark(1185, 838, 2.7, K, '#1f8fe0') + word(1273, 1068, K)
    + T(100, 1290, 120, W, 'Aa', thin) + T(290, 1238, 34, W, 'Inter, en traits fins', thin) + T(290, 1284, 24, M, 'Titres en léger, textes en normal')
    + [[16, 3], [32, 2], [64, 1], [128, 0]].reduce((r, [z]) => { r.s += `<g transform="translate(${r.x} ${1310 - z}) scale(${z / 128})">${app}</g>`; r.x += z + 36; return r; }, { s: '', x: 1010 }).s
    + T(1010, 1362, 20, M, 'Icône : 16, 32, 64 et 128 pixels');
}
const b = await chromium.launch(), p = await b.newPage();
for (const [n, [w, h, s]] of Object.entries(out)) { await p.setViewportSize({ width: w, height: h }); await p.setContent(`<style>body{margin:0}svg{display:block}</style>${svg(w, h, s)}`); await p.screenshot({ path: n + '.png', omitBackground: true }); }
await b.close();
fs.writeFileSync('Godot.svg', svg(16, 16, mark(0.4, 0.2, 0.235, '#e0e0e0', A, 8))); fs.writeFileSync('mono.svg', svg(16, 16, mark(0.4, 0.2, 0.235, '#e0e0e0', '#e0e0e0', 8)));
fs.writeFileSync('icon.svg', svg(128, 128, out.app_icon[2]));

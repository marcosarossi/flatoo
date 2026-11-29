// Genera arte TENTATIVO (SVG) con los tamaños de las plantillas de docs/flatoo.md.
// Uso: node tools/gen_placeholder_art.mjs   (desde la raíz del proyecto)
// Es un placeholder: se reemplaza por los dibujos a mano finales con el mismo nombre (.png).
import { mkdirSync, writeFileSync } from "node:fs";

const INK = "#2a1a0e";
const SW = 5;
const out = (path, svg) => {
  mkdirSync(path.substring(0, path.lastIndexOf("/")), { recursive: true });
  writeFileSync(path, svg);
};
const svg = (w, h, body, defs = "") =>
  `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${defs ? `<defs>${defs}</defs>` : ""}${body}</svg>\n`;
const st = (fill, w = SW) => `fill="${fill}" stroke="${INK}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"`;
const shade = (hex, f) => {
  const n = parseInt(hex.slice(1), 16);
  const c = [n >> 16, (n >> 8) & 255, n & 255].map((v) => Math.max(0, Math.min(255, Math.round(v * f))));
  return "#" + c.map((v) => v.toString(16).padStart(2, "0")).join("");
};
// PRNG determinista para que las nubes no cambien entre corridas.
const rng = (seed) => () => ((seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296);

// ---------------------------------------------------------------- personajes
// Lienzo 256x256, personaje ~200 px (2,5 cabezas): tope y=28, mentón y=108, hombros 118, cadera 172, piso 226.
function hair(kind, color, view) {
  const f = st(color);
  if (view === "back") return `<circle cx="128" cy="68" r="40" ${f}/>`;
  switch (kind) {
    case "bun":
      return `<circle cx="128" cy="22" r="14" ${f}/><path d="M88 66 A40 40 0 0 1 168 66 Q150 44 128 46 Q106 44 88 66Z" ${f}/>`;
    case "bald":
      return `<path d="M90 56 Q96 40 108 36 M166 56 Q160 40 148 36" fill="none" stroke="${color}" stroke-width="8" stroke-linecap="round"/>`;
    case "messy":
      return `<path d="M88 66 L92 40 L106 50 L112 28 L126 46 L140 26 L148 48 L164 36 L168 66 Q150 48 128 50 Q106 48 88 66Z" ${f}/>`;
    case "cap":
      return `<path d="M88 62 A40 40 0 0 1 168 62Z" ${st(color)}/><rect x="120" y="58" width="52" height="10" rx="5" ${st(shade(color, 0.8))}/>`;
    default:
      return `<path d="M88 66 A40 40 0 0 1 168 66 Q150 46 128 48 Q106 46 88 66Z" ${f}/>`;
  }
}

function face(expr, skin, view) {
  if (view === "back") return "";
  const sx = view === "side" ? 22 : 0; // en perfil la cara se corre a la derecha
  const lx = 112 + sx, rx = 144 + sx;
  const dark = shade(skin, 0.8);
  let s = "";
  if (view === "side") s += `<path d="M164 62 Q184 70 164 82Z" ${st(skin)}/>`;
  else s += `<ellipse cx="128" cy="78" rx="7" ry="6" ${st(dark, 3)}/>`;
  const eyes = view === "side" ? [rx] : [lx, rx];
  switch (expr) {
    case "sniff": // ojos entrecerrados + narices grandes + rayitas de olfateo
      for (const x of eyes) s += `<path d="M${x - 7} 62 Q${x} 56 ${x + 7} 62" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      s += view === "side"
        ? `<path d="M172 64 l12 -6 M174 74 l14 0 M172 84 l12 6" stroke="${INK}" stroke-width="3" stroke-linecap="round"/>`
        : `<ellipse cx="128" cy="80" rx="12" ry="9" ${st(dark, 3)}/><path d="M104 84 l-14 4 M152 84 l14 4" stroke="${INK}" stroke-width="3" stroke-linecap="round"/>`;
      s += `<path d="M${118 + sx} 96 q10 6 20 0" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      break;
    case "search": // ojos de costado, una ceja levantada
      for (const x of eyes) s += `<circle cx="${x}" cy="64" r="9" fill="#fff" stroke="${INK}" stroke-width="3"/><circle cx="${x + 4}" cy="64" r="4" fill="${INK}"/>`;
      s += `<path d="M${rx - 10} 48 q10 -8 20 0" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      s += `<path d="M${118 + sx} 96 h20" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      break;
    case "accuse": // cejas furiosas + boca abierta
      for (const x of eyes) s += `<circle cx="${x}" cy="66" r="5" fill="${INK}"/>`;
      s += `<path d="M${lx - 10} 50 L${lx + 8} 58 M${rx + 10} 50 L${rx - 8} 58" stroke="${INK}" stroke-width="5" stroke-linecap="round"/>`;
      s += `<ellipse cx="${128 + sx}" cy="98" rx="10" ry="8" ${st("#7a2a2a", 3)}/>`;
      break;
    case "guilty": // mirada de costado + gota de sudor + sonrisa nerviosa
      for (const x of eyes) s += `<circle cx="${x}" cy="64" r="8" fill="#fff" stroke="${INK}" stroke-width="3"/><circle cx="${x + 4}" cy="64" r="3.5" fill="${INK}"/>`;
      s += `<path d="M${116 + sx} 96 q4 -4 8 0 q4 4 8 0 q4 -4 8 0" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      s += `<path d="M168 44 q8 12 0 18 q-8 -6 0 -18Z" fill="#8ad0ff" stroke="${INK}" stroke-width="3"/>`;
      break;
    case "hold": // cachetes inflados, cara colorada
      for (const x of eyes) s += `<circle cx="${x}" cy="62" r="4.5" fill="${INK}"/>`;
      s += `<circle cx="${100 + sx}" cy="84" r="11" fill="#e86a6a" opacity="0.8"/><circle cx="${156 + sx}" cy="84" r="11" fill="#e86a6a" opacity="0.8"/>`;
      s += `<path d="M${120 + sx} 94 h16" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
      break;
    default: // calm
      for (const x of eyes) s += `<circle cx="${x}" cy="64" r="4.5" fill="${INK}"/>`;
      s += `<path d="M${118 + sx} 96 q10 5 20 0" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
  }
  return s;
}

function character(o) {
  const { view = "front", expr = "calm", skin = "#f3d3a8", shirt = "#d9a05b", pants = "#4a4a6a", hairKind = "short", hairColor = "#5a3a1e", tie, glasses, point } = o;
  const bw = view === "side" ? 22 : 36; // semiancho del torso
  let s = `<ellipse cx="128" cy="228" rx="56" ry="9" fill="#000" opacity="0.18"/>`;
  // piernas
  if (view === "side") {
    s += `<rect x="114" y="170" width="26" height="56" rx="8" ${st(pants)}/><ellipse cx="136" cy="226" rx="20" ry="8" ${st("#3a2a22")}/>`;
  } else {
    s += `<rect x="94" y="170" width="30" height="56" rx="8" ${st(pants)}/><rect x="132" y="170" width="30" height="56" rx="8" ${st(pants)}/>`;
    s += `<ellipse cx="108" cy="226" rx="20" ry="8" ${st("#3a2a22")}/><ellipse cx="148" cy="226" rx="20" ry="8" ${st("#3a2a22")}/>`;
  }
  // torso
  s += `<path d="M${128 - bw} 120 Q128 112 ${128 + bw} 120 L${128 + bw - 4} 176 L${128 - bw + 4} 176Z" ${st(shirt)}/>`;
  if (tie && view === "front") s += `<path d="M128 118 l-7 12 l7 40 l7 -40Z" ${st(tie, 3)}/>`;
  // brazos
  if (view === "side") {
    s += `<rect x="116" y="122" width="20" height="50" rx="9" ${st(shirt)}/><circle cx="126" cy="176" r="8" ${st(skin, 3)}/>`;
  } else {
    s += `<rect x="${128 - bw - 14}" y="122" width="18" height="52" rx="9" ${st(shirt)}/><circle cx="${128 - bw - 5}" cy="178" r="8" ${st(skin, 3)}/>`;
    if (point && view === "front") {
      s += `<path d="M${128 + bw - 2} 128 L214 96" stroke="${INK}" stroke-width="22" stroke-linecap="round"/><path d="M${128 + bw - 2} 128 L214 96" stroke="${shirt}" stroke-width="14" stroke-linecap="round"/><circle cx="218" cy="94" r="9" ${st(skin, 3)}/>`;
    } else {
      s += `<rect x="${128 + bw - 4}" y="122" width="18" height="52" rx="9" ${st(shirt)}/><circle cx="${128 + bw + 5}" cy="178" r="8" ${st(skin, 3)}/>`;
    }
  }
  // cuello y cabeza
  s += `<rect x="118" y="104" width="20" height="18" ${st(skin, 3)}/>`;
  s += `<circle cx="128" cy="68" r="40" ${st(view === "back" ? hairColor : skin)}/>`;
  s += hair(hairKind, hairColor, view);
  s += face(expr, skin, view);
  if (glasses && view !== "back") {
    const sx = view === "side" ? 22 : 0;
    s += view === "side"
      ? `<circle cx="${144 + sx}" cy="64" r="11" fill="#fff" fill-opacity="0.35" stroke="${INK}" stroke-width="3"/>`
      : `<circle cx="112" cy="64" r="11" fill="#fff" fill-opacity="0.35" stroke="${INK}" stroke-width="3"/><circle cx="144" cy="64" r="11" fill="#fff" fill-opacity="0.35" stroke="${INK}" stroke-width="3"/><path d="M123 64 h10" stroke="${INK}" stroke-width="3"/>`;
  }
  return svg(256, 256, s);
}

const protagonista = { skin: "#f3d3a8", shirt: "#e0b050", pants: "#3f4f7a", hairKind: "short", hairColor: "#5a3a1e" };
const types = {
  senora: { skin: "#f0cdb0", shirt: "#bf73b3", pants: "#6a4a6a", hairKind: "bun", hairColor: "#c9c9d0", glasses: true },
  jefe: { skin: "#eac29a", shirt: "#4d66b3", pants: "#2a2f4a", hairKind: "bald", hairColor: "#4a3a2a", tie: "#c0392b" },
  pasante: { skin: "#f3d3a8", shirt: "#4db373", pants: "#7a6a4a", hairKind: "messy", hairColor: "#a0522d" },
};

// Protagonista: 3 direcciones + estados (guilty = pose delatora, hold = aguantando, gas = soltando)
for (const [v, name] of [["front", "abajo"], ["side", "costado"], ["back", "arriba"]])
  out(`art/characters/pj_protagonista_idle_${name}_01.svg`, character({ ...protagonista, view: v }));
out("art/characters/pj_protagonista_culpable_abajo_01.svg", character({ ...protagonista, expr: "guilty" }));
out("art/characters/pj_protagonista_aguantar_abajo_01.svg", character({ ...protagonista, expr: "hold" }));
out("art/characters/pj_protagonista_aguantar_costado_01.svg", character({ ...protagonista, expr: "hold", view: "side" }));

// NPCs: quieto + 4 estados de sospecha (calm, sniff, search, accuse) de frente, y perfil quieto
for (const [id, t] of Object.entries(types)) {
  out(`art/npcs/npc_${id}_quieto_abajo_01.svg`, character({ ...t }));
  out(`art/npcs/npc_${id}_quieto_costado_01.svg`, character({ ...t, view: "side" }));
  out(`art/npcs/npc_${id}_quieto_arriba_01.svg`, character({ ...t, view: "back" }));
  for (const [expr, name] of [["sniff", "olfatea"], ["search", "busca"], ["accuse", "acusa"]])
    out(`art/npcs/npc_${id}_${name}_abajo_01.svg`, character({ ...t, expr, point: expr === "accuse" }));
  out(`art/npcs/npc_${id}_olfatea_costado_01.svg`, character({ ...t, expr: "sniff", view: "side" }));
}

// ---------------------------------------------------------------------- gas
// Nube = varios círculos con degradado radial (centro opaco, borde transparente).
function cloud(size, level, seed, grow = 1, fade = 1) {
  const r = rng(seed);
  const pal = [
    { c: "#c8e6a0", a: 0.45 }, // leve
    { c: "#a8d060", a: 0.62 }, // media
    { c: "#86b830", a: 0.8 },  // crítica
  ][level];
  const defs = `<radialGradient id="g"><stop offset="0" stop-color="${pal.c}" stop-opacity="${pal.a * fade}"/><stop offset="0.65" stop-color="${pal.c}" stop-opacity="${pal.a * fade * 0.6}"/><stop offset="1" stop-color="${pal.c}" stop-opacity="0"/></radialGradient>`;
  const c = size / 2;
  let s = "";
  const n = 6 + level * 2;
  for (let i = 0; i < n; i++) {
    const a = r() * Math.PI * 2, d = r() * size * 0.18 * grow;
    s += `<circle cx="${(c + Math.cos(a) * d).toFixed(1)}" cy="${(c + Math.sin(a) * d).toFixed(1)}" r="${((size * (0.2 + r() * 0.12)) * grow).toFixed(1)}" fill="url(#g)"/>`;
  }
  if (level === 2 && size >= 64) { // rayitas de «olor fuerte»
    const k = size / 128;
    s += `<g stroke="#4a6a10" stroke-width="${3 * k}" stroke-linecap="round" fill="none" opacity="${0.7 * fade}"><path d="M${c - 22 * k} ${c - 30 * k} q6 -8 0 -16 q-6 -8 0 -16"/><path d="M${c} ${c - 38 * k} q6 -8 0 -16 q-6 -8 0 -16"/><path d="M${c + 22 * k} ${c - 30 * k} q6 -8 0 -16 q-6 -8 0 -16"/></g>`;
  }
  return svg(size, size, s, defs);
}
const lv = ["leve", "media", "critica"];
for (let l = 0; l < 3; l++) {
  out(`art/gas/gas_nube_grande_${lv[l]}_01.svg`, cloud(128, l, 10 + l));
  for (let i = 1; i <= 3; i++) {
    out(`art/gas/gas_nube_mediana_${lv[l]}_0${i}.svg`, cloud(64, l, 100 + l * 10 + i));
    out(`art/gas/gas_nube_chica_${lv[l]}_0${i}.svg`, cloud(32, l, 200 + l * 10 + i));
  }
}
for (let f = 1; f <= 6; f++) // disipación: se agranda y se desvanece
  out(`art/gas/gas_disipacion_0${f}.svg`, cloud(128, 1, 77, 0.45 + f * 0.11, 1 - (f - 1) * 0.17));

// ------------------------------------------------------------------- íconos
// 128x128, dibujo dentro del área segura (~100 px).
const icons = {
  agua: () => `<path d="M44 40 h40 v-10 h-40Z" ${st("#e8e8e8")}/><path d="M44 40 Q34 60 38 104 h52 Q94 60 84 40Z" ${st("#6fb8f0")}/><path d="M46 70 Q64 62 82 70" fill="none" stroke="#fff" stroke-width="4" opacity="0.7"/>`,
  gaseosa: () => `<rect x="38" y="26" width="52" height="82" rx="8" ${st("#e03a3a")}/><rect x="38" y="52" width="52" height="24" ${st("#f4f4f4", 3)}/><ellipse cx="64" cy="26" rx="26" ry="5" ${st("#cfcfcf", 3)}/><circle cx="100" cy="30" r="5" fill="#fff" stroke="${INK}" stroke-width="2"/><circle cx="108" cy="48" r="4" fill="#fff" stroke="${INK}" stroke-width="2"/><circle cx="96" cy="60" r="3" fill="#fff" stroke="${INK}" stroke-width="2"/>`,
  huevo: () => `<path d="M64 20 Q92 28 92 74 Q92 106 64 106 Q36 106 36 74 Q36 28 64 20Z" ${st("#fbf3d8")}/><path d="M48 54 Q52 42 62 38" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round"/><circle cx="102" cy="88" r="9" ${st("#f2c230", 3)}/>`,
  porotos: () => `<path d="M22 66 h84 Q104 108 64 108 Q24 108 22 66Z" ${st("#c9a074")}/><ellipse cx="64" cy="66" rx="42" ry="10" ${st("#6a3a18")}/>` +
    [[46, 62], [60, 66], [74, 61], [88, 66], [54, 70], [70, 70]].map(([x, y]) => `<ellipse cx="${x}" cy="${y}" rx="7" ry="4" ${st("#8a5a2a", 2.5)}/>`).join("") +
    `<path d="M50 50 q-6 -8 0 -14 M66 48 q-6 -8 0 -14 M82 50 q-6 -8 0 -14" fill="none" stroke="#aaa" stroke-width="3.5" stroke-linecap="round"/>`,
  misterio_olfativo: () => `<circle cx="54" cy="54" r="30" ${st("#e8f4e0")}/><path d="M76 76 L104 104" stroke="${INK}" stroke-width="12" stroke-linecap="round"/><text x="54" y="68" font-family="Arial,sans-serif" font-weight="bold" font-size="44" text-anchor="middle" fill="${INK}">?</text>`,
};
for (const [id, fn] of Object.entries(icons))
  out(`art/ui/ico_${id}.svg`, svg(128, 128, fn()));

console.log("Arte tentativo generado en art/characters, art/npcs, art/gas y art/ui");

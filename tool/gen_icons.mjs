// Membuat lib/shared/widgets/termul_icons.g.dart dari paket ikon Termul Line (prototipe termul-icon-pack).
//
// Pakai: node tool/gen_icons.mjs <folder termul-icon-pack> [berkas keluaran]
// Contoh: node tool/gen_icons.mjs D:/prototyper-data/prototypes/termul-icon-pack
//
// Setiap bentuk SVG (path, rect, circle) diubah menjadi path data. Penanda paket dibawa:
// data-dot (titik terisi), data-accent (bagian berwarna kedua), dan warna tetap (ikon strike).
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [packDir, outArg] = process.argv.slice(2);
if (!packDir) {
  console.error('Pakai: node tool/gen_icons.mjs <folder termul-icon-pack> [berkas keluaran]');
  process.exit(2);
}
const out = outArg ?? 'lib/shared/widgets/termul_icons.g.dart';
const pack = (await import(pathToFileURL(resolve(packDir, 'packs/termul-line.js')).href)).default;

const num = (s) => Number.parseFloat(s);
const fmt = (n) => String(Math.round(n * 1000) / 1000);

function rectPath(a) {
  const x = num(a.x), y = num(a.y), w = num(a.width), h = num(a.height);
  const r = Math.min(num(a.rx ?? '0'), w / 2, h / 2);
  if (!r) return `M${fmt(x)} ${fmt(y)}h${fmt(w)}v${fmt(h)}h${fmt(-w)}z`;
  return `M${fmt(x + r)} ${fmt(y)}H${fmt(x + w - r)}A${fmt(r)} ${fmt(r)} 0 0 1 ${fmt(x + w)} ${fmt(y + r)}` +
    `V${fmt(y + h - r)}A${fmt(r)} ${fmt(r)} 0 0 1 ${fmt(x + w - r)} ${fmt(y + h)}` +
    `H${fmt(x + r)}A${fmt(r)} ${fmt(r)} 0 0 1 ${fmt(x)} ${fmt(y + h - r)}` +
    `V${fmt(y + r)}A${fmt(r)} ${fmt(r)} 0 0 1 ${fmt(x + r)} ${fmt(y)}Z`;
}

function circlePath(a) {
  const cx = num(a.cx), cy = num(a.cy), r = num(a.r);
  return `M${fmt(cx - r)} ${fmt(cy)}a${fmt(r)} ${fmt(r)} 0 1 0 ${fmt(2 * r)} 0a${fmt(r)} ${fmt(r)} 0 1 0 ${fmt(-2 * r)} 0Z`;
}

function color(v) {
  if (!v || v === 'none' || v === 'currentColor') return null;
  const m = /^#([0-9a-fA-F]{6})$/.exec(v);
  if (!m) throw new Error(`Warna tidak dikenal: ${v}`);
  return `0xFF${m[1].toUpperCase()}`;
}

function shapes(icon) {
  const list = [];
  // Atribut dari pembungkus <g> (hanya stroke="none" di ikon strike) diwariskan ke anaknya.
  let inherited = {};
  const re = /<(\/?)(g|path|rect|circle)\b([^>]*?)(\/?)>/g;
  for (const m of icon.body.matchAll(re)) {
    const [, closing, tag, attrText] = m;
    const attrs = {};
    for (const a of attrText.matchAll(/([\w-]+)(?:="([^"]*)")?/g)) attrs[a[1]] = a[2] ?? true;
    if (tag === 'g') {
      inherited = closing ? {} : attrs;
      continue;
    }
    const all = { ...inherited, ...attrs };
    const d = tag === 'path' ? all.d : tag === 'rect' ? rectPath(all) : circlePath(all);
    const accent = 'data-accent' in all;
    const dot = 'data-dot' in all;
    const fill = color(all.fill);
    const stroke = all.stroke === 'none' ? 'none' : color(all.stroke);
    const strokeWidth = all['stroke-width'] ? num(all['stroke-width']) : null;
    if (fill || stroke === 'none' || stroke) {
      // Bentuk berwarna tetap (strike): isi dan/atau garis dengan warnanya sendiri.
      if (fill) list.push(`TermulIconShape.fixedFill('${d}', Color(${fill}))`);
      if (stroke && stroke !== 'none') {
        list.push(`TermulIconShape.fixedStroke('${d}', Color(${stroke}), ${fmt(strokeWidth ?? pack.stroke)})`);
      }
      continue;
    }
    list.push(`TermulIconShape.${dot ? 'dot' : 'line'}('${d}'${accent ? ', accent: true' : ''})`);
  }
  return list;
}

const camel = (s) => s.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase());

const lines = [
  '// GENERATED, jangan diubah tangan. Sumber: paket ikon Termul Line (prototipe termul-icon-pack).',
  '// Buat ulang: node tool/gen_icons.mjs <folder termul-icon-pack>',
  '',
  "part of 'termul_icon.dart';",
  '',
  `/// Tebal garis paket di grid ${pack.grid} (Termul Line).`,
  `const double termulIconStroke = ${fmt(pack.stroke)};`,
  '',
  '/// Nama ikon, sama dengan nama di paket Termul Line (kebab-case menjadi camelCase).',
  'enum TermulIconName {',
];
const icons = pack.groups.flatMap((g) => g.icons.map((i) => ({ ...i, group: g.name })));
let group = null;
for (const icon of icons) {
  if (icon.group !== group) {
    group = icon.group;
    lines.push(`  // ${group}`);
  }
  const body = shapes(icon);
  lines.push(`  ${camel(icon.name)}('${icon.name}', '${icon.label.replace(/'/g, "\\'")}', [`);
  for (const s of body) lines.push(`    ${s},`);
  lines.push('  ]),');
}
lines[lines.length - 1] = '  ]);';
lines.push(
  '',
  '  const TermulIconName(this.id, this.title, this.shapes);',
  '',
  '  /// Nama asli di paket (kebab-case).',
  '  final String id;',
  '',
  '  /// Label paket dalam Bahasa Indonesia.',
  '  final String title;',
  '',
  '  final List<TermulIconShape> shapes;',
  '}',
  '',
);
writeFileSync(out, lines.join('\n'));
console.log(`${icons.length} ikon ditulis ke ${out}`);

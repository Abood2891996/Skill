/**
 * Builds the Saudi recorder documents (PDF, PNG) from docs/contracts/recorders/src/*.html.
 * Arabic, English and Urdu side by side, so it needs right-to-left fonts from Google Fonts.
 *
 *   node scripts/build-recorder-docs.cjs
 *
 * Each source file starts with an HTML comment holding JSON metadata:
 *   <!-- {"title": "...", "output": "File.pdf"} -->            → A4 PDF
 *   <!-- {"title": "...", "output": "File.png", "width": 1080} --> → image for WhatsApp
 */
const { chromium } = require("playwright");
const { readFileSync, readdirSync } = require("node:fs");
const { join } = require("node:path");

const dir = join(__dirname, "..", "docs/contracts/recorders");
const src = join(dir, "src");
const logo = readFileSync(join(__dirname, "..", "public/brand/jodesx-logo-horizontal-dark.svg"), "utf8").replace(/<title[^>]*>.*?<\/title>/, "");

const css = `
@import url("https://fonts.googleapis.com/css2?family=Instrument+Sans:wght@400;600;700&family=Noto+Naskh+Arabic:wght@400;600;700&family=Noto+Nastaliq+Urdu:wght@400;600;700&display=swap");
@page { size: A4; margin: 14mm 13mm 16mm; @bottom-center { content: counter(page) " / " counter(pages); font: 600 7.5pt "Instrument Sans"; color: #4A5970; } }
* { box-sizing: border-box; }
html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
body { margin: 0; font: 9.4pt/1.55 "Instrument Sans", sans-serif; color: #0B1220; }
.ar { direction: rtl; text-align: right; font-family: "Noto Naskh Arabic", serif; font-size: 10pt; line-height: 1.7; }
.ur { direction: rtl; text-align: right; font-family: "Noto Nastaliq Urdu", serif; font-size: 9.6pt; line-height: 2.35; }
.en { direction: ltr; text-align: left; }
.band { background: #0B1220; color: #F4F7FB; padding: 8mm 9mm 7mm; border-radius: 3mm; margin-bottom: 5mm; }
.band svg { height: 7mm; width: auto; display: block; margin-bottom: 5mm; }
.band .t { display: grid; grid-template-columns: 1fr 1fr; gap: 6mm; align-items: end; }
.band h1 { margin: 0; font-size: 17pt; line-height: 1.25; }
.band .ar h1 { font-size: 17pt; }
.band p { margin: 1.5mm 0 0; color: #B4BFD0; font-size: 9pt; }
.draft { border: 1px solid #C2334A; background: #FDEEF0; border-radius: 2mm; padding: 2.5mm 4mm; margin: 0 0 4mm; font-size: 8.6pt; display: grid; grid-template-columns: 1fr 1fr; gap: 6mm; }
.note { border-inline-start: 1mm solid #E0A030; background: #FFF6E8; padding: 2mm 3.5mm; margin: 1mm 0 3mm; font-size: 8.4pt; break-inside: avoid; }
.row { display: grid; grid-template-columns: 1fr 1fr; gap: 7mm; padding: 2.2mm 0; border-bottom: 1px solid #DCE3EE; break-inside: avoid; }
.row.three { grid-template-columns: 1fr 1fr 1fr; gap: 5mm; }
.row h2 { font-size: 11pt; margin: 0 0 1mm; color: #5B4FE0; }
.ar h2 { font-size: 11.5pt; } .ur h2 { font-size: 11pt; }
.row p { margin: 0 0 1.4mm; } .row ol, .row ul { margin: 0; padding-inline-start: 5mm; } .row li { margin: 0.6mm 0; }
.sec { margin: 6mm 0 2mm; padding: 2.5mm 4mm; background: #F4F7FB; border-radius: 2mm; display: grid; grid-template-columns: 1fr 1fr; gap: 7mm; break-after: avoid; }
.sec b { font-size: 12pt; }
.pb { break-before: page; }
table.f { width: 100%; border-collapse: collapse; margin: 2mm 0 4mm; }
table.f td { border: 1px solid #B4BFD0; padding: 2.2mm 3mm; vertical-align: top; height: 10mm; font-size: 8.6pt; }
table.f td.l { width: 34%; background: #F4F7FB; }
table.f .ar, table.f .ur { font-size: 8.8pt; line-height: 1.5; }
.sign { display: grid; grid-template-columns: 1fr 1fr; gap: 10mm; margin-top: 6mm; break-inside: avoid; }
.sign div { border-top: 1.2px solid #0B1220; padding-top: 2mm; min-height: 24mm; font-size: 8.6pt; color: #4A5970; }
.one { grid-template-columns: 1fr !important; }
.legal { font-family: "Noto Naskh Arabic", serif; direction: rtl; font-weight: 600; }
`;

(async () => {
  const browser = await chromium.launch();
  for (const file of readdirSync(src).filter((f) => f.endsWith(".html")).sort()) {
    const raw = readFileSync(join(src, file), "utf8");
    const meta = JSON.parse(/<!--\s*(\{[\s\S]*?\})\s*-->/.exec(raw)[1]);
    const body = raw.replace(/<!--[\s\S]*?-->/, "").replaceAll("{{LOGO}}", logo);
    const page = await browser.newPage(meta.width ? { viewport: { width: meta.width, height: 800 }, deviceScaleFactor: 1 } : {});
    await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><title>${meta.title}</title><style>${meta.width ? "" : css}</style></head><body>${body}</body></html>`, { waitUntil: "networkidle" });
    await page.evaluate(() => document.fonts.ready);
    if (meta.width) await page.screenshot({ path: join(dir, meta.output), fullPage: true });
    else await page.pdf({ path: join(dir, meta.output), format: "A4", printBackground: true, preferCSSPageSize: true });
    await page.close();
    console.log(`Wrote docs/contracts/recorders/${meta.output}`);
  }
  await browser.close();
})();

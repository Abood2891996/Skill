/**
 * Renders the Arabic social card (public/brand/jodesx-og-ar.png, 1200×630) with the
 * pre-installed Playwright Chromium. The English cards are drawn by next/og, which
 * cannot shape Arabic script, so the Arabic card is a committed static image.
 *   node scripts/build-og-ar.cjs
 * Run again only when the Arabic headline or the logo changes.
 */
const { chromium } = require("playwright");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");

const root = join(__dirname, "..");
const font = (w) => readFileSync(join(root, `src/app/fonts/IBMPlexSansArabic-${w}.woff2`)).toString("base64");
const logo = readFileSync(join(root, "public/brand/jodesx-logo-horizontal-dark.svg"), "utf8").replace(
  "<svg",
  '<svg style="height:44px;width:auto;display:block"',
);

const TITLE = "عمليات على مقاس عملك.";
const EYEBROW = "فرق تشغيلية بالعربية والإنجليزية، من الأردن";

// Signal lanes mirrored for right-to-left reading: they converge on the left.
const lanes = [150, 250, 410, 510]
  .map((y) => {
    const d = y < 330 ? 30 : -30;
    return `<path d="M560 ${y} H200 Q170 ${y} 170 ${y + d} V${330 - d} Q170 330 140 330 H80" stroke="#F4F7FB" stroke-opacity="0.16" stroke-width="2" fill="none"/>`;
  })
  .join("");

const html = `<!doctype html><html lang="ar" dir="rtl"><head><style>
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(400)}) format("woff2");font-weight:400}
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(600)}) format("woff2");font-weight:600}
html,body{margin:0}
.card{position:relative;width:1200px;height:630px;background:#0B1220;padding:72px 80px;box-sizing:border-box;
  display:flex;flex-direction:column;justify-content:space-between;font-family:Plex,sans-serif;overflow:hidden}
svg.bg{position:absolute;inset:0}
.logo{direction:ltr;align-self:flex-start}
.text{position:relative;max-width:640px}
.eyebrow{font-size:28px;color:#7FE6F1;margin-bottom:18px;font-weight:400}
.title{font-size:72px;line-height:1.3;color:#F4F7FB;font-weight:600}
</style></head><body><div class="card">
<svg class="bg" width="1200" height="630" viewBox="0 0 1200 630">${lanes}
<rect x="346" y="110" width="28" height="440" rx="8" fill="#172438" fill-opacity="0.6" stroke="#F4F7FB" stroke-opacity="0.14"/>
<rect x="236" y="110" width="28" height="440" rx="8" fill="#172438" fill-opacity="0.6" stroke="#F4F7FB" stroke-opacity="0.14"/>
<path d="M560 250 H300" stroke="#35D6E8" stroke-width="3"/>
<rect x="66" y="318" width="24" height="24" rx="3" fill="#786BFF"/></svg>
<div class="logo">${logo}</div>
<div class="text"><div class="eyebrow">${EYEBROW}</div><div class="title">${TITLE}</div></div>
</div></body></html>`;

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1200, height: 630 }, deviceScaleFactor: 1 });
  await page.setContent(html);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: join(root, "public/brand/jodesx-og-ar.png") });
  await browser.close();
  console.log("Wrote public/brand/jodesx-og-ar.png");
})();

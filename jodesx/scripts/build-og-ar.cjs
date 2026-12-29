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
const logo = readFileSync(join(root, "public/brand/jodesx-logo-mono-white.svg"), "utf8").replace(
  "<svg",
  '<svg style="height:44px;width:auto;display:block"',
);

const TITLE = "نُدير عنك عملياتك.";
const EYEBROW = "فرق عمل بالعربية والإنجليزية، من الأردن";

const html = `<!doctype html><html lang="ar" dir="rtl"><head><style>
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(400)}) format("woff2");font-weight:400}
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(600)}) format("woff2");font-weight:600}
html,body{margin:0}
.card{position:relative;width:1200px;height:630px;background:#0B3A42;padding:72px 80px;box-sizing:border-box;
  display:flex;flex-direction:column;justify-content:space-between;font-family:Plex,sans-serif;overflow:hidden}
.logo{direction:ltr;align-self:flex-start}
.text{max-width:960px}
.eyebrow{display:inline-block;font-size:30px;color:#0D1F23;background:#FFD84A;padding:2px 14px;margin-bottom:22px;font-weight:600}
.title{font-size:92px;line-height:1.3;color:#FFFFFF;font-weight:600}
</style></head><body><div class="card">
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

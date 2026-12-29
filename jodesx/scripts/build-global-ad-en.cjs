/** Global recruiting post for the video work (1080×1350). node scripts/build-global-ad-en.cjs */
const { chromium } = require("playwright");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const root = join(__dirname, "..");
const font = readFileSync(join(root, "src/app/fonts/InstrumentSans-Variable.woff2")).toString("base64");
const logo = readFileSync(join(root, "public/brand/jodesx-logo-mono-white.svg"), "utf8").replace("<svg", '<svg style="height:46px;width:auto;display:block"');
const html = `<!doctype html><html lang="en"><head><style>
@font-face{font-family:I;src:url(data:font/woff2;base64,${font}) format("woff2");font-weight:400 700;font-stretch:75% 100%}
body,h1,p,dl,dd{margin:0}
.c{width:1080px;height:1350px;background:#0B3A42;color:#fff;box-sizing:border-box;padding:72px 72px 60px;font:500 36px/1.4 I,sans-serif;display:flex;flex-direction:column;justify-content:space-between}
h1{font-size:148px;line-height:1.06;font-weight:700;font-stretch:82%;letter-spacing:-.02em}
h1 mark{display:inline-block;background:#FFD84A;color:#0D1F23;padding:0 .12em .04em;margin:.06em 0 0 -.06em;line-height:1}
.l{font-size:42px;line-height:1.35;font-weight:600}
dl{display:grid;grid-template-columns:270px 1fr;font-size:33px;line-height:1.35}
dt,dd{border-top:2px solid #2F5A62;padding:15px 0}dt{font-weight:700;color:#FFD84A}
.f{display:flex;justify-content:space-between;align-items:center}
.b{background:#FFD84A;color:#0D1F23;font-weight:700;font-size:38px;padding:16px 30px;border-radius:6px}
</style></head><body><div class="c">
<h1>Your hands<br>know things<br><mark>AI doesn’t.</mark></h1>
<p class="l">Film your normal workday with your phone.<br>Get paid for every approved hour of video.</p>
<dl><dt>Americas</dt><dd>USA, Canada, Mexico, Brazil, Colombia, Argentina and 19 more</dd>
<dt>Middle East</dt><dd>Saudi Arabia, UAE, Qatar</dd>
<dt>Asia-Pacific</dt><dd>Japan, South Korea, Taiwan, Singapore, Australia, New Zealand</dd>
<dt>Also open</dt><dd>South Africa, Ukraine</dd></dl>
<div class="f">${logo}<span class="b">Apply at jodesx.com/careers</span></div>
</div></body></html>`;
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1350 }, deviceScaleFactor: 2 });
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: join(root, "docs/sales/flyers/jodesx-global-video-ad-en.png") });
  await b.close();
})();

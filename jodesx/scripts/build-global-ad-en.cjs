/** Global recruiting post for the video work (1080×1350). node scripts/build-global-ad-en.cjs */
const { chromium } = require("playwright");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const root = join(__dirname, "..");
const font = readFileSync(join(root, "src/app/fonts/InstrumentSans-Variable.woff2")).toString("base64");
const logo = readFileSync(join(root, "public/brand/jodesx-logo-horizontal-dark.svg"), "utf8").replace("<svg", '<svg style="height:46px;width:auto;display:block"');
const html = `<!doctype html><html lang="en"><head><style>
@font-face{font-family:I;src:url(data:font/woff2;base64,${font}) format("woff2");font-weight:400 700;font-stretch:75% 100%}
body,h1,p,dl,dd{margin:0}
.c{width:1080px;height:1350px;background:#0B1220;color:#F4F7FB;box-sizing:border-box;padding:72px 72px 60px;font:500 36px/1.4 I,sans-serif;display:flex;flex-direction:column;justify-content:space-between}
.k{font-size:42px;font-weight:700;color:#35D6E8;margin-bottom:20px}
h1{font-size:140px;line-height:1.06;font-weight:700;font-stretch:82%;letter-spacing:-.02em}
h1 mark{display:inline-block;background:#35D6E8;color:#0B1220;padding:0 .12em .1em;margin:.06em 0 0 -.06em;line-height:1}
.l{font-size:40px;line-height:1.32;font-weight:600}
dl{display:grid;grid-template-columns:210px 1fr;font-size:34px;line-height:1.35}
dt,dd{border-top:2px solid #2A3A54;padding:17px 0}dd b{font-weight:700}dt{font-weight:700;color:#35D6E8}
.f{display:flex;justify-content:space-between;align-items:center}
.b{background:#35D6E8;color:#0B1220;font-weight:700;font-size:38px;padding:16px 30px;border-radius:6px}
</style></head><body><div class="c">
<div><p class="k">Hiring hands-on workers</p>
<h1>Get paid to<br><mark>film your work.</mark></h1></div>
<p class="l">Wear your phone on a head strap and do your normal job. We pay for every approved hour of video, used to teach AI how real work is done.</p>
<dl><dt>Who</dt><dd>Mechanics, carpenters, plumbers, electricians, cooks, barbers, cleaners, farm and factory workers</dd>
<dt>Where</dt><dd><b>Selected countries only:</b> USA, Canada, Mexico, Brazil, Saudi Arabia, UAE, Qatar, Japan and 28 more. Check yours before you apply.</dd>
<dt>You need</dt><dd>A hands-on job and a recent phone. No CV.</dd></dl>
<div class="f">${logo}<span class="b">Apply at jodesx.com/careers</span></div>
</div></body></html>`;
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1350 }, deviceScaleFactor: 2 });
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  if (await p.evaluate(() => { const c = document.querySelector(".c"); return c.scrollHeight > c.clientHeight; })) throw new Error("text overflows the image");
  await p.screenshot({ path: join(root, "docs/sales/flyers/jodesx-global-video-ad-en.png") });
  await b.close();
})();

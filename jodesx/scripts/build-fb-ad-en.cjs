/** English Facebook ad for the Saudi video role (1080×1080). node scripts/build-fb-ad-en.cjs */
const { chromium } = require("playwright");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const root = join(__dirname, "..");
const font = (w) => readFileSync(join(root, `src/app/fonts/InstrumentSans-Variable.woff2`)).toString("base64");
const logo = readFileSync(join(root, "public/brand/jodesx-logo-mono-white.svg"), "utf8").replace("<svg", '<svg style="height:44px;width:auto;display:block"');
const html = `<!doctype html><html lang="en"><head><style>
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(700)}) format("woff2");font-weight:400 700}
body{margin:0}
.c{width:1080px;height:1080px;background:#00682F;color:#fff;box-sizing:border-box;padding:48px 56px 48px;font:700 68px/1.25 Plex,sans-serif;
 text-align:center;display:flex;flex-direction:column;justify-content:space-between;align-items:center}
p{margin:0}b{color:#FFD84A}.n{font-size:44px;line-height:1.4}.k{background:#fff;color:#00682F;font-size:52px;line-height:1.4;padding:18px 48px;border-radius:8px}.f{width:100%;display:flex;justify-content:space-between;align-items:center;font-size:36px;direction:ltr}
</style></head><body><div class="c">
<p>Saudi Arabia:<br>Hands-on workers wanted<br>to film their daily work</p>
<p><b>USD 5 (about SAR 19)<br>per approved hour of video</b></p>
<p class="n">Free to apply. No CV needed.<br>No filming experience needed.<br>For people working at commercial sites.</p>
<p class="k">Comment your number<br>or apply on our website</p>
<div class="f">${logo}<span>www.jodesx.com</span></div>
</div></body></html>`;
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1080 }, deviceScaleFactor: 2 });
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: join(root, "docs/sales/flyers/jodesx-facebook-ad-saudi-video-en.png") });
  await b.close();
})();

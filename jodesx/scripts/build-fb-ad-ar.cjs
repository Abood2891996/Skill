/** Plain text Facebook ad for the Saudi video role (1080×1080). node scripts/build-fb-ad-ar.cjs */
const { chromium } = require("playwright");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const root = join(__dirname, "..");
const font = (w) => readFileSync(join(root, `src/app/fonts/IBMPlexSansArabic-${w}.woff2`)).toString("base64");
const logo = readFileSync(join(root, "public/brand/jodesx-logo-mono-white.svg"), "utf8").replace("<svg", '<svg style="height:44px;width:auto;display:block"');
const html = `<!doctype html><html lang="ar" dir="rtl"><head><style>
@font-face{font-family:Plex;src:url(data:font/woff2;base64,${font(700)}) format("woff2");font-weight:700}
body{margin:0}
.c{width:1080px;height:1080px;background:#00682F;color:#fff;box-sizing:border-box;padding:48px 56px 48px;font:700 62px/1.36 Plex,sans-serif;
 text-align:center;display:flex;flex-direction:column;justify-content:space-between;align-items:center}
p{margin:0}b{color:#FFD84A}.n{font-size:44px;line-height:1.5}.k{background:#fff;color:#00682F;font-size:52px;line-height:1.4;padding:14px 48px 20px;border-radius:8px}.f{width:100%;display:flex;justify-content:space-between;align-items:center;font-size:36px;direction:ltr}
</style></head><body><div class="c">
<p>السعودية:<br>مطلوب أصحاب مهن يدوية<br>يصوّرون شغلهم اليومي بالجوال</p>
<p><b>5 دولار (حوالي 19 ريال)<br>عن كل ساعة فيديو مقبولة</b></p>
<p class="n">ملاحظة: التقديم مجاني،<br>وبدون خبرة تصوير أو سيرة ذاتية.<br>للعاملين في أماكن تجارية بالسعودية.</p>
<p class="k">اكتب رقمك بالتعليقات<br>أو قدّم من خلال الموقع</p>
<div class="f">${logo}<span>www.jodesx.com</span></div>
</div></body></html>`;
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1080 }, deviceScaleFactor: 2 });
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: join(root, "docs/sales/flyers/jodesx-facebook-ad-saudi-video-ar.png") });
  await b.close();
})();

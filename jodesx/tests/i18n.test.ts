import { test } from "node:test";
import assert from "node:assert/strict";
import { counterpartPath, fmt, localizePath, parsePath, plural } from "../src/i18n/config.ts";
import { en } from "../src/i18n/ui/en.ts";
import { ar } from "../src/i18n/ui/ar.ts";
import { services } from "../src/content/ar/services.ts";
import * as pages from "../src/content/ar/pages.ts";
import * as why from "../src/content/ar/why.ts";
import * as careers from "../src/content/ar/careers.ts";
import { copy } from "../src/content/ar/copy.ts";
import { examples as examplesAr } from "../src/content/ar/examples.ts";
import { examples as examplesEn } from "../src/content/examples.ts";

test("localizePath prefixes internal links for Arabic and leaves the rest alone", () => {
  assert.equal(localizePath("ar", "/"), "/ar");
  assert.equal(localizePath("ar", "/services/sales"), "/ar/services/sales");
  assert.equal(localizePath("ar", "/#build-your-team"), "/ar#build-your-team");
  assert.equal(localizePath("ar", "/careers#roles"), "/ar/careers#roles");
  assert.equal(localizePath("ar", "/contact?service=sales"), "/ar/contact?service=sales");
  assert.equal(localizePath("ar", "/careers/apply"), "/ar/careers/apply");
  assert.equal(localizePath("ar", "/ar/about"), "/ar/about");
  // Job postings exist in their own language only.
  assert.equal(localizePath("ar", "/careers/content-moderator"), "/careers/content-moderator");
  // External and special links.
  assert.equal(localizePath("ar", "https://www.linkedin.com/company/jodesx/"), "https://www.linkedin.com/company/jodesx/");
  assert.equal(localizePath("ar", "mailto:info@jodesx.com"), "mailto:info@jodesx.com");
  assert.equal(localizePath("ar", "#main"), "#main");
  assert.equal(localizePath("ar", "//cdn.example.com/x"), "//cdn.example.com/x");
  assert.equal(localizePath("en", "/services"), "/services");
});

test("parsePath and counterpartPath move between the two languages", () => {
  assert.deepEqual(parsePath("/ar"), { locale: "ar", path: "/" });
  assert.deepEqual(parsePath("/ar/why-jodesx"), { locale: "ar", path: "/why-jodesx" });
  assert.deepEqual(parsePath("/arabic-page"), { locale: "en", path: "/arabic-page" });
  assert.equal(counterpartPath("/about", "ar"), "/ar/about");
  assert.equal(counterpartPath("/ar/about", "en"), "/about");
  assert.equal(counterpartPath("/ar", "en"), "/");
  assert.equal(counterpartPath("/careers/content-moderator", "ar"), "/ar/careers");
});

test("fmt fills placeholders and plural picks Arabic forms", () => {
  assert.equal(fmt("Discuss {name}", { name: "sales" }), "Discuss sales");
  assert.equal(fmt("{missing} stays", {}), "{missing} stays");
  const forms = ar.jobs.count;
  assert.equal(plural("ar", forms, 0), "لا توجد وظائف متاحة");
  assert.equal(plural("ar", forms, 1), "وظيفة واحدة متاحة");
  assert.equal(plural("ar", forms, 2), "وظيفتان متاحتان");
  assert.equal(plural("ar", forms, 3), "3 وظائف متاحة");
  assert.equal(plural("ar", forms, 11), "11 وظيفة متاحة");
  assert.equal(plural("en", en.jobs.count, 1), "1 open role");
  assert.equal(plural("en", en.jobs.count, 4), "4 open roles");
});

/** Every key in the English UI dictionary has an Arabic counterpart of the same kind. */
function sameShape(a: unknown, b: unknown, path = "ui"): void {
  if (Array.isArray(a)) {
    assert.ok(Array.isArray(b), `${path} should be a list`);
    assert.equal((b as unknown[]).length, a.length, `${path} should have ${a.length} items`);
    return;
  }
  if (a && typeof a === "object") {
    assert.ok(b && typeof b === "object", `${path} should be an object`);
    for (const key of Object.keys(a)) {
      if (key === "values" || key === "fieldErrors" || key === "count") continue; // language-specific maps
      sameShape((a as Record<string, unknown>)[key], (b as Record<string, unknown>)[key], `${path}.${key}`);
    }
    return;
  }
  assert.equal(typeof b, typeof a, `${path} should be a ${typeof a}`);
}

test("the Arabic UI dictionary covers every English key", () => {
  sameShape(en, ar);
});

/** All Arabic text of the site, for wording checks. */
function arabicText(): string {
  return JSON.stringify([ar, services, pages, why, careers, copy, examplesAr]);
}

test("Arabic copy avoids translationese and banned claims", () => {
  const text = arabicText();
  // Calques the Arabic style guide forbids: "قام بـ + verbal noun", detached "الخاص بك", passive agent "من قبل".
  // Also calques found in review: "تمّ" as an all-purpose passive, "capacity" as طاقة, "not just older" as لا عمرًا.
  for (const tell of ["قام ب", "قامت ب", "الخاص بك", "الخاصة بك", "من قبل فريق", "من قِبل", "يتم ", "طاقة إضافية", "طاقة مرنة", "لا عمرًا", "وزنًا حقيقيًا", "متّصل بذكاء", "على مقاس"]) {
    assert.ok(!text.includes(tell), `Arabic copy contains "${tell}"`);
  }
  // "تمّ / تمّت" as a standalone word (not inside words such as نهتمّ).
  const tamma = text.match(/(?<![\u0621-\u064A])تمّ?ت?(?![\u0621-\u064A\u064B-\u0652])/);
  assert.equal(tamma, null, `Arabic copy uses "${tamma?.[0]}" as a passive`);
  // Brand voice: no superlatives or unverifiable claims.
  for (const claim of ["الأفضل", "عالمي المستوى", "رائدة", "الرائد", "لا مثيل", "الأول في", "100%"]) {
    assert.ok(!text.includes(claim), `Arabic copy contains "${claim}"`);
  }
  // Only Arabic and English are offered.
  for (const lang of ["الفرنسية", "الألمانية", "الإسبانية", "الأردية", "التركية"]) {
    assert.ok(!text.includes(lang), `Arabic copy mentions ${lang}`);
  }
});

test("Arabic services keep the same slugs and links as English", () => {
  assert.deepEqual(
    services.map((s) => s.slug),
    ["content-moderation", "customer-support", "call-center", "sales", "back-office", "ai-data-operations"],
  );
  for (const s of services) assert.equal(s.href, `/services/${s.slug}`);
});

test("every service has a worked example in both languages, with one marked phrase", () => {
  const slugs = services.map((s) => s.slug).sort();
  for (const list of [examplesEn, examplesAr]) {
    assert.deepEqual(list.map((e) => e.slug).sort(), slugs);
    for (const e of list) assert.equal(e.review.match(/\[\[.+?\]\]/g)?.length, 1, `${e.slug}: one [[marked]] phrase`);
  }
  // The page must say that the examples are written by us.
  assert.match(en.example.disclaimer, /example/i);
  assert.match(ar.example.disclaimer, /مثال/);
});

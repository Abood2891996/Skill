# Project status

Last updated: 31 December 2026.

## Phases

| # | Phase | Status | Notes |
| --- | --- | --- | --- |
| 1 | Repository inspection | Done | Repo contained a Cloudflare `security-audit` Skill. The website was built in `jodesx/` so that work is untouched. |
| 2 | Skills discovery | Done | 2 official Anthropic Skills installed (`frontend-design`, `webapp-testing`); repo's `security-audit` used in guidance mode. See SKILLS-AUDIT.md. |
| 3 | Competitor research | **Partial** | All 13 competitor sites were blocked by the build environment's network policy. Only search-result evidence was available; nothing was fabricated. See COMPETITOR-RESEARCH.md §5 for the follow-up. |
| 4 | Brand strategy | Done | BRAND-GUIDELINES.md §1, CONTENT-STRATEGY.md |
| 5 | Logo and identity | Done | Original Signal Mark; 12 SVG variants + PNG exports, generated from one script |
| 6 | Design system | Done | Tokens, surfaces, type roles, controls, motion |
| 7 | Architecture | Done | |
| 8 | Homepage | Done | |
| 9 | Remaining pages | Done | Services overview, 4 service pages, How we work, About, Contact, Privacy, 404 |
| 10 | Operations Blueprint | Done | |
| 11 | Conversion experience | Done | Challenge selector, contextual CTAs, pre-filled inquiry, honest form states |
| 12 | Responsive optimisation | Done | 1440 / 768 / 390 verified; zero horizontal overflow |
| 13 | SEO, security, accessibility | Done | |
| 14 | Testing | Done | See ARCHITECTURE.md §11 |
| 15 | Refinement passes | Done | Pass 1: functional/a11y/perf fixes. Pass 2: visual, copy and motion refinements |
| 16 | Documentation | Done | |

## Decisions that need your confirmation

These are business facts or authorisations the site depends on. Each has a safe default in place.

| # | Item | Current default | Where to change |
| --- | --- | --- | --- |
| 1 | **Production domain** | `https://www.jodesx.com` — confirmed (domain purchased; `jodesx.com` redirects to www in Vercel) | `NEXT_PUBLIC_SITE_URL` |
| 2 | **Inquiry delivery** — webhook or Resend, and the receiving inbox | ✅ Done 17 Nov 2026: Resend (domain jodesx.com verified) → Zoho Mail inbox; end-to-end test email received | Vercel environment variables on project `skill-dawz` |
| 3 | **Public contact email** | Set by the owner in Vercel if desired | `NEXT_PUBLIC_CONTACT_EMAIL` |
| 4 | **Privacy policy legal review** | Privacy Policy completed and Terms of Use added 17 Nov 2026 (legal entity named, Jordan PDPL + GDPR rights, processors listed, 6-month applicant retention). **Still recommended: one review by a Jordanian lawyer.** Zoho alias `privacy@jodesx.com` created by the owner (17 Nov 2026). | `src/app/(en)/privacy/page.tsx`, `src/app/(en)/terms/page.tsx` (Arabic: `src/app/(ar)/ar/…`), `src/content/site.ts` |
| 5 | **Engagement models** — dedicated team / managed workflow / flexible capacity; "pilot first" approach | Presented as available options | `src/content/pages.ts` → `engagementModels`; service `engagement` arrays |
| 6 | **Coverage hours & languages** | Described as "agreed during scoping" / "confirmed before committing" | `services.ts` FAQs |
| 7 | **Data-handling commitments** (e.g. NDAs, access controls you can contractually offer) | Phrased as "agreed in writing during scoping" | `pages.ts` → `generalFaqs` |
| 8 | **AI data types beyond text** | Text-based work stated as the core | `services.ts` → AI Data Operations FAQ |
| 9 | **Social profiles** (LinkedIn etc.) | None linked | Footer + Organization JSON-LD `sameAs` |
| 10 | **Job postings** | ✅ Example postings removed 17 Nov 2026 at the owner's request; careers page shows open applications until real roles are posted | `src/content/jobs/` (see POSTING-JOBS.md) |
| 11 | **Candidate-facing commitments** — structured onboarding, supervised start, rotation/break planning for moderators, growth into QA/training/leadership, "every application is read by a person" | Stated on Careers | `src/content/careers.ts` |
| 12 | **Why JoDesx commitments** — named contact per client, documentation belongs to the client, scope in writing | Stated as commitments | `src/content/why.ts` |
| 13 | **Applicant data retention period** | ✅ Decided 17 Nov 2026: **6 months** from receipt, then deleted (hired candidates → employment records). Stated in Privacy §3 and the careers FAQ; applied in Zoho by a filter + monthly clean-up (see guide A9) | `src/app/(en)/privacy/page.tsx`, `src/content/careers.ts` |

## Markets (31 Dec 2026)

The owner confirmed that JoDesx works with companies worldwide, not only in Jordan and the Gulf. The site says so in both languages: home introduction, footer, FAQ ("Which countries do you work with?"), About, sales service page, page descriptions, and `areaServed: "Worldwide"` in the search-engine data (`src/lib/seo/structured-data.ts`). Languages stay Arabic and English.

## Finding clients (31 Dec 2026)

The method changed. It is written in the `find-clients` skill (`.claude/skills/find-clients/`) and, in Arabic for the owner, in `docs/sales/CLIENT-ACQUISITION-KIT.md`. Each company is first checked for whether it can legally buy from Jordan. Hiring posts are now one source among fourteen. Lists of companies, contacts, prices and partner rates stay out of this public repository.

## Live setup (17 Nov 2026)

- Hosting: Vercel project **`skill-dawz`**, deploying `main` with Root Directory `jodesx`. (Projects `skill` and `skill-h11f` are earlier duplicates and can be deleted.)
- Domain: **www.jodesx.com** (canonical); `jodesx.com` redirects to it. DNS managed by Vercel.
- Registrar: **Spaceship** (spaceship.com). Expires **16 Nov 2027**. Transfer lock **on** (verified in the .com registry 17 Nov 2026); auto-renew **on** and account 2FA set by the owner (17 Nov 2026). Nameservers: ns1/ns2.vercel-dns.com — do not change.
- Email: Zoho Mail mailboxes on jodesx.com; website forms delivered through Resend.
- Security headers: securityheaders.com grade **A** (17 Nov 2026). `'unsafe-inline'` scripts accepted deliberately (see ARCHITECTURE.md); CORS limited to the site's origin.
- DMARC: `_dmarc` TXT added 17 Nov 2026 with `p=none`; switched to `v=DMARC1; p=quarantine; rua=mailto:dmarc@jodesx.com` on 23 Dec 2026. SPF is `v=spf1 include:zohomail.com -all` (old Neo records removed 23 Dec 2026).

## Services update (18 Nov 2026)

Call Center added as a fifth service (inbound, outbound, technical support, telesales). Arabic and English confirmed for all services. Check with the TRC (Telecommunications Regulatory Commission) whether any licence or registration applies to JoDesx's voice operations before launching voice work.

## Security programme (18 Nov 2026)

Documents in `docs/security/` (v1.0): client-facing Security Overview, Information Security Policy (employee acknowledgement), Confidentiality Agreement (**draft — lawyer review and Arabic version required**), checklists. Decisions by the owner: company-owned laptops only; screening = identity + non-conviction certificate; client notification within 24 hours of a confirmed incident. **Do not send the Security Overview to clients until the "before sending" items in `docs/security/IMPLEMENTATION-AR.md` are complete** (security@ alias, MFA everywhere, Bitwarden, encrypted managed laptops with tested remote wipe, signed NDAs, office measures).

## Global video job (29 Dec 2026)

`/careers/hands-on-work-video-contributor-international`: the hands-on video work, open in the 36 countries and territories in its `countries` list. No CV; the form has a country list and the server refuses other countries. The page says the rate depends on the country, because only the Saudi rate is confirmed. Open point: get the other rates and say them on the page. New job-file options: `countries` and `cv: none` (see POSTING-JOBS.md).

## Arabic website (26 Dec 2026)

A full Arabic version of the site is live at **https://www.jodesx.com/ar** (published 26 Dec 2026 after the owner approved the preview), written for Arab readers in Modern Standard Arabic. A first draft read too literally; the owner flagged it and every page was rewritten as native Arabic before publishing.

- Typeface: IBM Plex Sans Arabic (open licence); JoDesx stays in Latin letters; Western digits.
- Every page, the forms (with Arabic error messages), the diagrams (mirrored to read from the right), the search menu, the privacy policy and the terms (each with a note that the English text prevails) and a 404 page.
- Visitors switch with the **English / العربية** button in the header; there is no automatic redirect. Job postings stay in their own language.
- Search engines: each page declares its other-language version (hreflang); the sitemap lists both; Arabic pages share the card `public/brand/jodesx-og-ar.png`.
- Where the Arabic text lives: `src/content/ar/` (same file names as English) and `src/i18n/ui/ar.ts` for buttons and labels. When English text changes, update the Arabic too (guide A-section “The Arabic site”).
- Checks: English pages compared word for word before and after (unchanged apart from the language button); all 16 Arabic pages pass accessibility checks at desktop and mobile widths, with no broken links or horizontal scrolling; `tests/i18n.test.ts` guards links, plurals, dictionary coverage and Arabic wording.
- Arabic skills used: `arabic-writing`, `arabic-design`, `arabic-rtl-best-practices`, `mena-marketing-localization` (in `.claude/skills/`).

## Email and DNS incident (19 Nov 2026)

- The owner had set up the mailboxes on **Neo** (neo.space) instead of Zoho. Setting up Neo also added four `A` records on the apex (AWS addresses) and a `www` CNAME to the apex in Vercel DNS, which took the website offline (`ERR_CERT_COMMON_NAME_INVALID`). Fixed by deleting those five records and adding Vercel's recommended `A @ 216.198.79.1`; both domains valid again.
- Mail moved to **Zoho Mail** on 19 Nov 2026 (verified, MX/DKIM switched). Aliases on the owner's mailbox: info@, careers@, security@, plus the owner's own name address. The website forms work again (Resend → Zoho), after removing the bounced address from Resend's suppression list.
- SPF is temporarily `v=spf1 include:zoho.<region> include:spf0001.neo.space ~all`. **Around 26 Nov 2026:** remove the Neo part, delete the Neo records in Vercel DNS (`neo1._domainkey`, `neo-verification`, Neo MX records if still present) and cancel the Neo subscription.
- Lesson: when connecting a mail provider, choose manual setup and add only mail records (MX, SPF, DKIM, verification) — never `A`/`CNAME` website records.
- Still to confirm: privacy@ and dmarc@ aliases exist in Zoho (privacy@ is published in the privacy policy; dmarc@ receives DMARC reports).

## Interface and security pass (30 Dec 2026, preview, waiting for the owner's approval)
- Kept the navy and cyan identity. Hero: the abstract dot diagram is replaced by one worked example per service (received, handled, reviewer's note), clearly labelled as written by us; the headline word follows the open example.
- Home page is shorter: 8 sections instead of 12. Challenge selector and engagement models were already on `/services`; business environments moved there; the quality loop moved to `/how-we-work`.
- Phones: inquiry button within thumb reach, no margin line over the text, larger choices in Build your team, services comparison opens one service at a time, optional contact questions folded.
- Header labels no longer wrap to two lines between 1024 and 1280 px.
- Checked: 36 unit tests, 78 browser checks, axe 0 and no overflow on all 35 pages at 360 and 1440 px, layout shift 0.
- Security: line breaks and control characters in one-line form fields become spaces, so nobody can add fake lines to the notification email (tested). The hidden spam-trap field no longer stretches right-to-left job pages sideways. `minimatch` dev-tool advisory cleared (`npm audit`: 0).
- Still open: Vercel Firewall rate-limit rule (DEPLOYMENT.md §6); repository visibility (owner decision).

## Sales added as a sixth service (15 Dec 2026)
- New page `/services/sales`: lead research, outbound prospecting, inbound lead response, closing, account growth and market entry, in Arabic and English, for companies of any size and any product. Workflow (Playbook → Prospecting → Qualification → Close → Pipeline review), quality rules, use cases, engagement models and six FAQs. Share image generated automatically.
- Added everywhere services appear: header menu, mobile menu, footer, search (Ctrl K), services grid, comparison table, Operations Blueprint tab, Build your team, challenge selector (two sales problems), business environments (new: companies entering the region), contact form option, job team "Sales" (Arabic: المبيعات), hero rotating word "sales." and a "Leads" lane in the hero graphic.
- Copy moved from five to six services across home, services, contact, careers, footer, metadata, FAQ, docs, guide and LinkedIn copy.
- Comparison table now shows from 1280px; smaller screens get two-column cards.
- No prices, results or clients claimed. Pricing FAQ says it is set per proposal.
- Owner confirmed (15 Dec 2026): the team is ready to sell through WhatsApp Business and LinkedIn, and telesales stays on both the Call Center and Sales pages.

## Hero refresh (11 Dec 2026)
- Hero lead: "Seasoned Arabic and English specialists. Your operations, handed back sharper."
- Rotating word changes every 1.7 s.
- Flow graphic tells one story: work arrives uneven (scattered, tilted, some flagged), passes Review and Verify inside the JoDesx station, and leaves aligned and checked. A ruler underneath reads As received / Handled by JoDesx / As delivered. Reduced motion shows a still version.
- Why JoDesx rewritten: practitioner-led teams, a rising standard, native Arabic with professional English, evidence you can check; eight supporting reasons. Homepage list is now an editorial numbered list.
- Owner to confirm: the claim that team leads have hands-on experience in all five areas.

## Skills installed and run (11 Dec 2026)

Installed in `.claude/skills/` (MIT, reviewed before install): Hallmark, Impeccable (telemetry turned off), Ponytail (6 skills), Matt Pocock's skills (30; his `code-review` skipped to avoid clashing with the built-in one). Everything Claude Code was **not** installed (1,089 skills, ~1,400 scripts and auto-run hooks: too large to review). Results: Hallmark sloplint clean on key pages; Impeccable flagged gradient text (fixed: solid cyan) and the grid background (kept: brand); Ponytail removed an unused font package and added a test for the `/ksa` redirect rules; Matt Pocock's architecture pass merged duplicated request guards into `src/lib/http/request.ts`; security audit (repo `security-audit` skill, guidance mode): 0 npm vulnerabilities, headers intact, no secrets, upload limits hold, no confirmed findings.

## Security and quality audit (23 Dec 2026)

Tested locally against a production build (no live form submissions, so no real emails were sent): cross-site posts (403), wrong content type (415), oversized and chunked bodies (413), invalid JSON (400), script and HTML in fields (422, nothing reflected), prototype-pollution keys (stripped), honeypot, rate limit (6th request 429), path traversal in the job slug (422), HTML renamed to .pdf (rejected by signature check), 6 MB upload (413), and requests for `.env`, `.git`, source files and config (all 404; no source maps shipped). `npm audit --omit=dev`: 0. Fixed: Next.js 16.4.6 → 16.5.3 and minor updates, two dev-tool advisories (cross-spawn, minimatch; dev only), email subjects now strip line breaks and control characters (`cleanSubject`, tested), `/.well-known/security.txt` added (rewrite to `public/security.txt`, expires end of 2027), call center meta description trimmed to 146 characters, breadcrumb links get a 28 px tap area. All 18 pages at 1440 and 390 px: axe 0 violations, no horizontal overflow, no console errors, no broken internal links. Live check after deploy: all security headers present, `jodesx.com` → `www` (308), `security.txt` served, `.env`/`.git` 404, cross-site post 403; 15 rapid invalid posts from one connection were not rate-limited, so the in-memory limiter does not hold on Vercel. Open: Vercel Firewall rate-limit rule (the connector lacks permission; steps in DEPLOYMENT.md §6); DNS cleaned the same day with the owner's approval (Neo no longer used): removed the two Neo MX records, the `neo1._domainkey` DKIM and the `neo-verification` TXT; SPF is now `v=spf1 include:zohomail.com -all`; DMARC moved from `p=none` to `p=quarantine` (Zoho DKIM `zmail`, Resend DKIM `resend` stay).

**Two-tone wordmark (approved by the owner 23 Dec 2026):** "Jo" with a cyan → violet gradient (the J's colour to the unit's), "Desx" in the D's flat colour. `build-brand.mjs` emits `wordPathLead` / `wordPathRest` / `leadWidth`; `Logo` (gradient id from `useId`, since header and footer both render it), the OG image, brand SVG/PNG files and the PDFs were rebuilt. BRAND-GUIDELINES §2 updated.

## Saudi recorder onboarding kit (21 Dec 2026)

Candidates speak Urdu, so the kit is Arabic/English with Urdu. `docs/contracts/recorders/`: Recorder Agreement (English only, by owner decision 21 Dec 2026, explained orally to the recorder; Annex A recording rules; **draft for lawyer review**, open points in [brackets]: payment method and timing, head-strap cap, notice period, governing law, and whether expat workers on Saudi residency may do this side work), Workplace Permission form (Arabic | English, for Saudi business owners), and an Urdu WhatsApp rules card (PNG). Built with `node scripts/build-recorder-docs.cjs` (Google Fonts: Noto Naskh Arabic, Noto Nastaliq Urdu). Urdu WhatsApp messages: `docs/sales/SAUDI-RECORDERS-WHATSAPP-UR.md`. Interview screen-share page is a private claude.ai artifact (Urdu with Arabic subtitles, tap-to-answer screening questions, and a live Arabic ↔ Urdu voice interpreter that uses Claude for translation; works in Chrome on a computer). Job pages corrected: head strap bought by the recorder and refunded in full (partner reimburses JoDesx), clips 1–30 minutes, 10-hour minimum kept plus a 10-hours-a-week target. Flyers say the head strap is "on us", which still holds (it is refunded); no flyer change needed. Urdu is used only for recorder onboarding; JoDesx services stay Arabic and English.

## Site audit and modern touches (10 Dec 2026)

Audit of all 17 pages (desktop + mobile): axe 0, no mobile overflow, no console errors. Fixed: share image missing on 12 pages (site-wide card via `createMetadata`, `ownImage` for service pages with their own), 10 meta descriptions over 160 characters, and the unverified "running operation from the first week" claim. Hero visual is now `SignalFlow` (canvas: scattered particles pass the Review and Quality gates and leave as five lanes converging on "Reported"; pointer pushes particles; 60 fps, paused off-screen; reduced motion falls back to the static `SignalField`; canvas hidden until sized so CLS stays 0). Added: ⌘K / Ctrl+K command menu (`components/ux/CommandMenu.tsx`), pointer spotlight on cards (`.spotlight`), CSS scroll-driven reveals (`.reveal`, only where supported and never with reduced motion), live Amman time in the footer, and a web app manifest.

## Saudi video role update (9 Dec 2026)

Contributor rate set by the owner: **USD 5 (about SAR 19) per approved hour**. Job pages list every accepted trade category (driving excluded for safety), the first-person head-strap mount (provided by JoDesx; chest and neck mounts not accepted, confirmed by the partner 9 Dec 2026), the 10-hour minimum and the site-owner permission (all required by the data-partner SOW). Short links `/ksa` (on the flyers and QR codes) and `/sa` send Arabic-language browsers to the Arabic job page and everyone else to the English one (`next.config.ts` redirects with an `accept-language` condition). Flyers in `docs/sales/flyers/` (Arabic and English; `feed` 1080×1350 for Facebook/Instagram, `story` 1080×1920 for WhatsApp/status). The partner is not named anywhere public.

## Livelier homepage (26 Nov 2026)

Rotating last word in the hero headline (`KineticHeadline`), a scroll-linked "signal thread" in the left margin with a gate per section (`ScrollSignal`), and a "Build your team" tool (`TeamBuilder`) that sends its outline to the contact form (`service`, `team`, `lang`, `hours`, `where` URL values; only fixed labels are read). No prices or promises. axe: 0 violations; CLS 0; reduced motion respected.

## Video contributor role (23 Nov 2026)

Job `hands-on-work-video-contributor-saudi-arabia` (AI data video recording at commercial worksites in Saudi Arabia, contractor, paid per approved hour, CV optional). Job files now support optional `country` (two-letter code for Google job data, default JO) and `cv: no` (CV optional for that role). Published on the owner's instruction (23 Nov 2026), before the data-partner contract was signed. Arabic version `hands-on-work-video-contributor-saudi-arabia-ar` (RTL, language switch, auto-open for Arabic-language phones); the good-fit note is optional for this role (`motivation: no`). Only these job pages are bilingual; the rest of the site is English. The partner is not named on the site.

## Client contract (18 Nov 2026)

`docs/contracts/`: Master Services Agreement with a Statement of Work template and a Data Processing Addendum outline (**draft — lawyer review required, do not send or sign**). `LAWYER-BRIEF-AR.md` lists the questions for a Jordanian lawyer and the commercial decisions left to the owner in [brackets]. No prices in the contract; fees go in each SOW. Pricing model chosen by the owner: **monthly fee per full-time team member**. Quotation template `JoDesx-Quotation-TEMPLATE.pdf` (all prices in brackets) and internal market-rate research with sources in `PRICING-RESEARCH-AR.md` (not for the website). Built by `node scripts/build-security-docs.cjs` (now covers `docs/security/` and `docs/contracts/`).

## Unresolved dependencies

- First-hand competitor review (needs network access to the 13 domains).
- Optional later: client proof (case studies, testimonials, logos) **once real and approved** — the layout leaves room for a proof section without redesign.

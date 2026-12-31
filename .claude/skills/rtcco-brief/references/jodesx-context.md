# JoDesx — standing context for RTCCO briefs

Use the facts relevant to the task. If a fact here conflicts with the codebase or with `jodesx/docs/PROJECT-STATUS.md`, trust those and update this file.

## Business
- **JoDesx** (exact capitalisation) — a Jordan-based business operations and outsourcing company serving international businesses. An operations partner, not a staffing agency, freelance marketplace, software agency or AI company.
- **Six services:** Sales (lead generation, outbound prospecting, inbound qualification, closing, account growth — for companies of any size and any product; added 15 Dec 2026) · Call Center (inbound, outbound, technical support, telesales) · Customer Support · Content Moderation · Back-Office Operations · AI Data Operations
- **Languages:** Arabic and English across all services (confirmed by the owner 18 Nov 2026). Do not claim other languages. (human-in-the-loop; JoDesx does not build AI models).
- **Positioning:** “Operational support, intelligently connected.” Homepage headline: “Operations, structured around your business.”
- **Markets:** worldwide (confirmed by the owner 31 Dec 2026). Do not limit prospecting or copy to Jordan and the Gulf.
- **Who can buy:** Saudi companies cannot buy remote customer service for customers in the Kingdom from Jordan (ministry decision 112203); offer them AI data work or service outside the Kingdom. Banks, insurers, telecoms and hospitals in the UAE, Qatar and Bahrain need special approval, so they are not a first client.
- **Finding clients:** use the `find-clients` skill. In short: legal check first, then buyers who ask for a provider in public, a second buyer for work already proven, people the owner knows, deadlines, companies that phone every customer, bigger call centres, events and seasons. Hiring posts are one source of many. The first offer is always one person as a trial.
- **Model:** teams work **remotely or on-site at JoDesx offices in Jordan**, as the client prefers (confirmed by the owner 17 Nov 2026); employees or contracted specialists organised and supervised by JoDesx; scope in writing; documented procedures; quality review; reporting.
- **Time zone:** Jordan, UTC+3 — full overlap with Europe and the Gulf, start of the North American day.
- **Legal entity:** شركة قلب التقنية المعلوماتية لأنشطة مراكز الاتصال و خدمات الحاسوب و المعلومات /ذات مسؤولية محدودة — a limited liability company registered in Jordan; JoDesx is its trading name. Stored in `jodesx/src/content/site.ts` (`legal`). Show only the country (no city/address) unless the owner says otherwise. Privacy email: privacy@jodesx.com.
- **Unconfirmed (do not state as fact without the owner):** clients, results, prices, team size, certifications, language coverage, office address.

## Security commitments (v1.0, 18 Nov 2026 — see jodesx/docs/security/)
- Company-owned, encrypted, MDM-managed laptops only; no personal devices for client work.
- Screening: identity + non-conviction certificate before access; NDA + policy acknowledgement for everyone.
- MFA everywhere, Bitwarden password manager, least privilege, quarterly access reviews, same-day offboarding.
- Client notified within 24 hours of a confirmed incident affecting their data. No ISO 27001 / SOC 2 certification — never imply otherwise.

## Brand
- Colours: Midnight Navy `#0B1220`, Signal Cyan `#35D6E8`, Digital Violet `#786BFF`, Slate Blue `#172438`, Soft White `#F4F7FB`.
- Fonts: Instrument Sans, with IBM Plex Sans Arabic for Arabic. The live site is navy with cyan and violet accents (`jodesx/src/styles/tokens.css`). A petrol and yellow look was tried and never went live: do not use it.
- Voice: precise, calm, specific, sentence case, no hype. Details: `jodesx/docs/BRAND-GUIDELINES.md`, `jodesx/docs/CONTENT-STRATEGY.md`.

## Live setup
- Website: **https://www.jodesx.com** (jodesx.com redirects to www).
- Code: GitHub repo `abood2891996/Skill`, website in folder `jodesx/`, live branch `main`.
- Hosting: Vercel project `skill-dawz` (Root Directory `jodesx`); DNS managed in Vercel.
- Domain registrar: Spaceship — expires 16 Nov 2027, auto-renew on, transfer lock on.
- DMARC: `p=quarantine` since 23 Dec 2026 (SPF `include:zohomail.com -all`; Neo email records removed).
- Website languages: English at `/`, Arabic at `/ar` (Arabic text in `jodesx/src/content/ar/` and `jodesx/src/i18n/ui/ar.ts`; keep both languages in step). Job postings stay in their own language.
- Email: Zoho Mail inboxes on @jodesx.com; website forms delivered by Resend. Settings are Vercel environment variables (see `jodesx/docs/DEPLOYMENT.md`).
- Google Search Console verified; sitemap submitted.
- LinkedIn company page: https://www.linkedin.com/company/jodesx/ (linked in the footer and Organization `sameAs`). Copy: `jodesx/docs/LINKEDIN-COPY.md`.
- Owner is not a developer: explain steps simply, one action at a time.

## Where things live (website)
| Need | Location |
|---|---|
| Page copy | `jodesx/src/content/*.ts` (pages, services, why, careers, navigation, site) |
| Job postings | `jodesx/src/content/jobs/*.md` — copy `_TEMPLATE.md`; guide in `jodesx/docs/POSTING-JOBS.md` |
| Pages / routes | `jodesx/src/app/` |
| Components | `jodesx/src/components/` |
| Design tokens | `jodesx/src/styles/tokens.css` |
| Forms & email | `jodesx/src/lib/validation/`, `jodesx/src/lib/contact/delivery.ts`, `jodesx/src/app/api/` |
| Full guide | `jodesx/docs/JoDesx-Website-Guide.pdf` (source `jodesx/docs/guide/`, rebuild `node scripts/build-guide.cjs`) |
| Quality gate | `cd jodesx && npm run check` (+ `node qa/interactions.cjs` against a running build) |

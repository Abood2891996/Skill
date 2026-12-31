# Working on this repository

This repository holds the **JoDesx website** (`jodesx/`) and an unrelated Cloudflare `security-audit` skill (`skills/`).

## Always use the RTCCO system
The owner asked that every substantive task follows **RTCCO** (Role, Task, Context, Constraints, Output).
For any real piece of work — website changes, pages, job postings, copy, posts, emails, documents, plans —
use the `rtcco-brief` skill (`.claude/skills/rtcco-brief/`): build the brief, fill Context from
`.claude/skills/rtcco-brief/references/jodesx-context.md`, ask only for genuine gaps (max 3 questions),
show the 5-line brief, then do the work and check it against the brief.
Skip the brief only for quick questions and one-line fixes.

## Ask before using the optional skills
The owner decided (27 Dec 2026): whenever a request fits one of the skills below, first ask in one short
question whether to use it ("هذا الطلب يناسبه سكيل X، أستخدمه؟"), naming the skill(s) and what they add.
Ask once per request, bundled with any other question. Do not ask when the owner names the skill, already
answered for this request, or says to work without questions (then pick the fitting ones and say which).

| Request | Skill |
| --- | --- |
| Quote, proposal, scope of work | `proposal-builder` |
| Procedure, SOP, who does what | `process-doc` |
| Finding prospects when `find-clients` is not enough | `prospecting` |
| Reviewing a contract | `review-contract` |
| Answering a client's objection | `sales-objection-handling` |
| Negotiating price or terms | `negotiation-concession-planner` |
| Scoring a sales call | `sales-call-review` |
| Screening applicants | `hiring-screener` |
| Weekly or monthly report | `status-report` |
| Being found in ChatGPT / AI search | `ai-seo` |
| Website or visual design | `no-ai-design-slop`, `audit-ai-design-slop`, `ui-research`, `emil-design-eng`, `design-taste-frontend`, `hallmark`, `impeccable`, `frontend-design` |
| 3D on the website | `build-threejs-scroll-worlds`, `threejs-materials`, `threejs-lighting`, `threejs-shaders`, `threejs-postprocessing`, `threejs-performance` |

## Finding clients
For clients, leads, prospects or the weekly list, use the `find-clients` skill (`.claude/skills/find-clients/`)
without asking first: the owner asked for this method on 31 Dec 2026. JoDesx works worldwide.
This repository is public: never commit lists of companies, contacts, prices, partner names or partner rates.

## LinkedIn
For LinkedIn posts, comments, profile or content plans, use the `linkedin-marketing` skill
(`.claude/skills/linkedin-marketing/`, bundle of 12 sub-skills under `skills/`).
Publish only through Buffer (not Publora) and only after the owner approves the exact text.
Skip its engagement tricks (seeding comments on our own posts) and keep JoDesx voice bans.

## Owner
- Not a developer. Explain in plain language, one step at a time.
- Writes in Arabic or English — reply in the same language.

## Website rules
- Never invent clients, testimonials, statistics, certifications, prices or promises.
- Before anything reaches `main` (which deploys to https://www.jodesx.com): `cd jodesx && npm run check`.
- Documentation lives in `jodesx/docs/`; keep `PROJECT-STATUS.md` current and rebuild the guide PDF
  (`node jodesx/scripts/build-guide.cjs`) when something it describes changes.

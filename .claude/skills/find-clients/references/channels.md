# Where to look

Strongest first. Dates were checked in search results on 31 December 2026: check them again when they matter.

| Channel | Why it works | How to find it |
| --- | --- | --- |
| 1. Buyers asking for a provider now | The request is public. Nobody has to be convinced. | `site:upwork.com/freelance-jobs Arabic customer support agency`, `vendors required Arabic data collection`, `Arabic call center partner wanted`, Mostaql (skip Saudi stores for support). Read the date from the job number, below. |
| 2. Partner and vendor forms | They need suppliers all year, and one form can bring several projects. | `"become a partner" OR "vendor signup" call center`, `"data collection partner" egocentric OR speech Arabic`, BPO brokers, translation companies that need Arabic. |
| 3. A second buyer for work already proven | JoDesx already coordinates recordings of hands-on work. | AI data and robotics data companies, new projects in Jordan, their partner pages. New contributors only. Never name the current partner, share its footage or its rate. |
| 4. People the owner knows | In [one study of large B2B startups](https://www.lennysnewsletter.com/p/how-todays-fastest-growing-b2b-businesses), almost all of them used the founders' own network for the first customers. | Five personal messages a day, asking for an introduction and not for a sale. |
| 5. Government deadlines | Every customer of a provider needs help in the same weeks. | [UAE e-invoicing](https://www.hawksford.com/insights-and-guides/uae-e-invoicing): businesses under AED 50 million appoint a provider by 31 March 2027 and go live on 1 July 2027. [Oman](https://www.codestackom.com/blog/fawtara-deadlines-oman): 1 April and 1 October 2027. Look for accredited providers whose support closes in the evening or at weekends. |
| 6. Companies that phone every customer | The call is part of the product. | Cash-on-delivery platforms and fulfilment companies ("we confirm every order by phone"), survey agencies ("CATI" + Arabic). |
| 7. Bigger call centres | They refuse small clients and run short of Arabic speakers. | `call center` + city, with overflow, small campaigns or Levantine Arabic as the offer. |
| 8. A published promise of 24 hours | The promise and the office hours do not match. | Compare "24/7 support" with the hours on the contact page. Dubai holiday homes must give guests a number that works day and night ([Resolution 1 of 2020](https://dlp.dubai.gov.ae/en/Pages/HTMLViewer.aspx?file=UmVzb2x1dGlvbiBOby4gKDEpIG9mIDIwMjA%3D&year=2020)). |
| 9. Trade fairs in the Gulf, January to March | Exhibitors come home with hundreds of names and nobody to call them in Arabic. | Exhibitor lists and "visit us at" posts: WHX Dubai, Web Summit Qatar, STEP, Gulfood. Write two to three weeks before. Offer one person for four weeks after the show. |
| 10. Ramadan and the two Eids | Orders arrive at night. | Gift, flower, sweets, abaya and meal shops. Write six weeks before: Ramadan 2027 is expected around 8 February. |
| 11. Arabic AI assistants | The bot hands hard conversations to a person. | `Arabic voice AI` + human handoff, and their partner programmes. |
| 12. Agencies with many small clients | One yes opens several accounts. | Marketplace agencies (noon, Amazon), web and marketing agencies, medical travel companies. |
| 13. Official programmes and directories | Slow, free, and they keep working. | Jordan Source, int@j, Jordan–Netherlands Tech Connect, Clutch, The Manifest, software partner directories. |
| 14. Hiring posts | Worn out: everyone reads them, and the company wants an employee. | At most 3 a week, and only when the post accepts contractors or agencies, or is for a short season. |

Good signs that no job post shows: an Arabic store that answers only in English, reviews about slow replies, a new branch in an Arabic-speaking country, or support hours that end before the customer's evening.

## Date of an Upwork post

The number in the link holds the date. Drop `~02` and compute:

```python
from datetime import datetime, timezone
n = int("2132000000000000000")          # from ...~022132000000000000000
print(datetime.fromtimestamp(((n >> 22) + 1288834974657) / 1000, timezone.utc))  # 2026-12-13
```

Older than three weeks: probably filled. Say "not confirmed open" until the owner has opened the link.

The category pages (`/freelance-jobs/arabic/`, `/voice-over-arabic/`, `/translation-english-arabic/`, `/data-annotation/`) show new posts with their age, also when the post's own link does not appear in search. Give the owner the exact title to look for.

[One person may have only one Upwork account](https://support.upwork.com/hc/en-us/articles/39505058710163-Why-you-can-t-have-two-Upwork-accounts); the agency sits inside it. On Upwork, an agency needs the Agency Plus plan to submit new proposals, and the proposal must be sent from the agency profile, not from the personal one. The price must cover the platform fee (up to 15%). Proposals from an agency go through the website, not the phone app, with the agency profile switched on first.

Decide first who will do the work. If the owner does it personally, the personal account is enough and needs no subscription. If someone else does it, use the agency. On hourly contracts only the person who works can log the hours, so that person needs their own Upwork account and must be [a member of the agency](https://support.upwork.com/hc/en-us/articles/360009524274-How-to-manage-your-agency-proposals-and-offers) before the proposal goes out. Passing hourly work to someone outside an agency is [not allowed](https://support.upwork.com/hc/en-us/articles/25205969832083-Upwork-Trust-and-Safety), and nobody may work through another person's login.

Work starts only when the contract has started. On a fixed price, wait until the milestone says ["Funded"](https://support.upwork.com/hc/en-us/articles/211063748-How-Fixed-Price-Payment-Protection-works-for-freelancers-on-Upwork).

Never put an email address, a phone number or a link to our website in an Upwork proposal or profile. [Upwork forbids it before the contract starts](https://support.upwork.com/hc/en-us/articles/360051749534-How-to-keep-your-contact-information-safe-on-Upwork) and can close the account.

## Who else started like this

- SupportNinja: a simple site and Google Ads brought a cleaning company, and a bigger competitor passed on clients that were too small for it.
- Influx: answered support emails for friends' businesses first.
- eClerx: the first pitch was refused. A year later it did a small part of a large company's work, and the bank that had refused became a client.
- TaskUs: two years of small tasks, then growing startups, with part of the first large order paid in advance.

Common line: a small first piece of work, often from someone they knew or someone who was already looking.

Sources: [SupportNinja](https://www.starterstory.com/outsourcing-support-startups), [Influx](https://www.sitepoint.com/why-influx-is-the-solution-for-customer-support/), [eClerx](https://www.forbesindia.com/article/independence-day-special/how-outsourcing-company-eclerx-found-its-foothold/40891/1), [TaskUs](https://www.fastcompany.com/3035925/how-taskus-bootstrapped-its-way-from-2-to-1200-employees).

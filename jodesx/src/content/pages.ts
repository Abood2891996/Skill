import type { Faq, ServiceSlug, TextBlock } from "./types";

/* ------------------------------------------------------------------------
 * Home
 * --------------------------------------------------------------------- */
export const home = {
  hero: {
    title: "Operations, structured around your business.",
    /** The hero headline before its rotating last word. */
    titleLead: "Operations, structured around your",
    lead: "Seasoned Arabic and English specialists for companies worldwide. Your operations, handed back sharper.",
    primaryCta: "Start an inquiry",
    secondaryCta: "See how we work",
  },
  intro: {
    title: "Six areas of work. One way of running them.",
    body: "Each service is different in content and identical in discipline: scope agreed in writing, procedures documented, quality reviewed, results reported.",
  },
  closing: {
    title: "Let's make your next operation work better.",
    body: "Tell us what you need to run. The first conversation is about understanding your operation — not selling you a package.",
  },
};

/* ------------------------------------------------------------------------
 * Operational challenge selector
 * --------------------------------------------------------------------- */
export interface Challenge {
  id: string;
  label: string;
  service: ServiceSlug;
  diagnosis: string;
  firstStep: string;
}

export const challenges: Challenge[] = [
  {
    id: "review-backlog",
    label: "User content is waiting too long for review",
    service: "content-moderation",
    diagnosis:
      "A review backlog is usually a capacity problem and a consistency problem at once. Adding reviewers without shared guidelines moves the backlog without fixing it.",
    firstStep: "Map your queues and guidelines, then size a moderation team to the volume that actually arrives.",
  },
  {
    id: "inconsistent-decisions",
    label: "Policy decisions are inconsistent",
    service: "content-moderation",
    diagnosis:
      "When the same content gets different outcomes, the guideline is being read differently. Calibration and decision logging make the reading visible.",
    firstStep: "Review a sample of recent decisions against your policy to find where interpretations split.",
  },
  {
    id: "slow-responses",
    label: "Customers are waiting too long for answers",
    service: "customer-support",
    diagnosis:
      "Slow responses often come from tickets without a clear owner, or from questions that need an answer your knowledge base doesn't have.",
    firstStep: "Classify last month's tickets by type to see which can be resolved at first contact.",
  },
  {
    id: "team-on-tickets",
    label: "Our core team spends its day on support",
    service: "customer-support",
    diagnosis:
      "If product or operations staff are the default support team, most repeat questions can move to a trained first line with clear handover rules.",
    firstStep: "Define what a support team can answer alone and what must come back to you.",
  },
  {
    id: "missed-calls",
    label: "Calls are missed or wait too long in the queue",
    service: "call-center",
    diagnosis:
      "Missed calls usually come from peaks the current team cannot absorb, or from hours nobody covers. Mapping when calls actually arrive shows where capacity is needed.",
    firstStep: "Review call volumes by hour and day to size coverage for peaks and after-hours.",
  },
  {
    id: "outbound-capacity",
    label: "We need outbound calls we never get to",
    service: "call-center",
    diagnosis:
      "Follow-ups, confirmations and sales calls slip when the same team also answers inbound demand. A dedicated outbound team with clear scripts keeps them moving.",
    firstStep: "Define the call lists, scripts and targets for one contained outbound campaign.",
  },
  {
    id: "leads-cold",
    label: "Leads go cold before anyone follows up",
    service: "sales",
    diagnosis:
      "Interest fades within days. When leads wait in an inbox or a spreadsheet, the problem is usually ownership, not lead quality. A team whose only job is to respond and qualify changes that.",
    firstStep: "Agree what a qualified lead is, then route every new lead to one owner with a response standard.",
  },
  {
    id: "founder-selling",
    label: "Our founders are still doing all the selling",
    service: "sales",
    diagnosis:
      "Founder-led sales works until it caps growth. What the founder knows can be written into a playbook, and a team trained on it can carry the pipeline while the founder closes the biggest deals.",
    firstStep: "Turn the founder's best conversations into a written pitch, objection list and qualification criteria.",
  },
  {
    id: "admin-load",
    label: "Admin and data entry are crowding out real work",
    service: "back-office",
    diagnosis:
      "Repeatable tasks are the easiest to transfer — once they are written down. The procedure is the hand-over.",
    firstStep: "List recurring tasks with their frequency, then document the first one together.",
  },
  {
    id: "records-drift",
    label: "Our records are scattered and unreliable",
    service: "back-office",
    diagnosis: "Records drift when no one owns their structure. A defined format plus regular verification keeps them usable.",
    firstStep: "Agree the target structure, then clean and verify records in priority order.",
  },
  {
    id: "label-quality",
    label: "Our training data quality is uneven",
    service: "ai-data-operations",
    diagnosis:
      "Uneven labels usually trace back to ambiguous guidelines. Measuring agreement shows which instructions are being read differently.",
    firstStep: "Run a pilot batch with gold-standard items to set a measurable quality baseline.",
  },
  {
    id: "evaluation-volume",
    label: "We need human evaluation at volume",
    service: "ai-data-operations",
    diagnosis:
      "Evaluating model outputs needs a stable rubric and reviewers trained to apply it the same way, batch after batch.",
    firstStep: "Turn your evaluation criteria into a rubric with worked examples, then calibrate on a pilot.",
  },
];

/* ------------------------------------------------------------------------
 * Engagement lifecycle (home visualization + How We Work page)
 * --------------------------------------------------------------------- */
export const engagementFlow = [
  { id: "requirement", label: "Client requirement", body: "What needs to be done, at what volume, to what standard." },
  { id: "planning", label: "Operational planning", body: "Workflows, coverage hours, tools and escalation paths." },
  { id: "team", label: "Team structure", body: "Roles, team size, supervision and training plan." },
  { id: "execution", label: "Execution", body: "Daily operations inside your tools and procedures." },
  { id: "quality", label: "Quality review", body: "Sampling, calibration and feedback against agreed standards." },
  { id: "reporting", label: "Reporting", body: "Volumes, turnaround, quality findings and improvements." },
] as const;

export interface ProcessStep {
  number: string;
  title: string;
  summary: string;
  activities: string[];
  outcome: string;
}

export const processSteps: ProcessStep[] = [
  {
    number: "01",
    title: "Understand",
    summary: "We learn how your operation works today and what needs to change.",
    activities: [
      "Discussion of goals, volumes and current pain points",
      "Review of existing tools, guidelines and procedures",
      "Identification of what is ready to transfer and what isn't",
    ],
    outcome: "A shared understanding of the work and its constraints.",
  },
  {
    number: "02",
    title: "Define",
    summary: "Scope, responsibilities, workflows and expectations go in writing.",
    activities: [
      "Scope of work and service boundaries",
      "Decision rights and escalation paths",
      "Quality measures and reporting cadence",
    ],
    outcome: "A written operating agreement both sides can check against.",
  },
  {
    number: "03",
    title: "Build",
    summary: "We organize the operational structure the work requires.",
    activities: [
      "Team composition and supervision structure",
      "Training on your products, policies and tools",
      "Documented procedures for each task type",
    ],
    outcome: "A trained team with procedures ready to follow.",
  },
  {
    number: "04",
    title: "Integrate",
    summary: "Communication and reporting are connected to your team.",
    activities: [
      "Access to your tools, with permissions you control",
      "Named contacts and communication channels",
      "Reporting format and review meetings",
    ],
    outcome: "A team that works inside your environment, visibly.",
  },
  {
    number: "05",
    title: "Operate",
    summary: "The agreed responsibilities are carried out, day after day.",
    activities: [
      "Daily execution against documented procedures",
      "Escalation of anything outside scope",
      "Ongoing quality sampling",
    ],
    outcome: "Consistent execution you can measure.",
  },
  {
    number: "06",
    title: "Improve",
    summary: "Performance is reviewed and processes are refined.",
    activities: [
      "Regular review of quality findings and trends",
      "Procedure and guideline updates",
      "Adjustment of scope or capacity as needs change",
    ],
    outcome: "An operation that gets sharper over time, not just older.",
  },
];

/* ------------------------------------------------------------------------
 * Quality philosophy
 * --------------------------------------------------------------------- */
export const qualityPhilosophy = {
  title: "Quality is a process, not a promise.",
  body: "Every JoDesx engagement runs on the same quality loop. It doesn't depend on any one person having a good day.",
  loop: [
    { title: "Standard", body: "What good looks like is written down before work begins." },
    { title: "Sample", body: "Completed work is reviewed against that standard on a regular cadence." },
    { title: "Calibrate", body: "Disagreements and errors are discussed until the team reads the standard the same way." },
    { title: "Refine", body: "Procedures and guidelines are updated, and the change is recorded." },
  ],
};

/* ------------------------------------------------------------------------
 * Business environments
 * --------------------------------------------------------------------- */
export const environments: { title: string; body: string; services: ServiceSlug[] }[] = [
  {
    title: "Online platforms and communities",
    body: "Platforms that host user content and conversations.",
    services: ["content-moderation", "customer-support"],
  },
  {
    title: "E-commerce and marketplaces",
    body: "Businesses with orders, listings and customers to look after.",
    services: ["customer-support", "sales", "call-center", "back-office", "content-moderation"],
  },
  {
    title: "Software and SaaS companies",
    body: "Product teams that need support and operations to scale with users.",
    services: ["sales", "customer-support", "call-center", "back-office"],
  },
  {
    title: "AI and data teams",
    body: "Teams that need reliable human judgment in their data pipeline.",
    services: ["ai-data-operations"],
  },
  {
    title: "Service and operations businesses",
    body: "Companies whose customers call — and whose growth is limited by administrative load.",
    services: ["call-center", "sales", "back-office", "customer-support"],
  },
  {
    title: "Companies entering the region",
    body: "International businesses opening the Gulf and the Levant, and needing Arabic from day one.",
    services: ["sales", "customer-support", "call-center"],
  },
];

/* ------------------------------------------------------------------------
 * Engagement models
 * --------------------------------------------------------------------- */
export const engagementModels: (TextBlock & { fit: string })[] = [
  {
    title: "Dedicated team",
    body: "A consistent team assigned to your operation — working remotely or from our offices in Jordan, as you prefer — trained on your processes and reporting to your contacts.",
    fit: "Best for ongoing work with steady volume.",
  },
  {
    title: "Managed workflow",
    body: "JoDesx owns a defined workflow end to end and reports on agreed outputs and quality measures.",
    fit: "Best when you want outcomes, not people management.",
  },
  {
    title: "Flexible capacity",
    body: "Additional capacity for peaks, backlogs, after-hours coverage or a defined project.",
    fit: "Best for variable or time-bound needs.",
  },
];

/* ------------------------------------------------------------------------
 * General FAQ (home)
 * --------------------------------------------------------------------- */
export const generalFaqs: Faq[] = [
  {
    question: "What exactly does JoDesx do?",
    answer:
      "JoDesx organizes and runs operational teams — remote or on-site at our offices in Jordan — for six kinds of work: sales, call center, customer support, content moderation, back-office operations and AI data operations, in Arabic and English. We define the workflow with you, staff it, review quality and report on results.",
  },
  {
    question: "Is JoDesx a staffing or recruitment agency?",
    answer:
      "No. JoDesx takes responsibility for how the work is run — procedures, supervision, quality review and reporting — within the scope we agree.",
  },
  {
    question: "Where is the team based?",
    answer:
      "JoDesx is based in Jordan and works with companies worldwide. Teams work remotely or on-site at our offices in Jordan, whichever suits your operation. Jordan's time zone overlaps fully with European and Gulf business hours and with the start of the North American working day; coverage hours for your engagement are agreed during scoping.",
  },
  {
    question: "Which countries do you work with?",
    answer:
      "Companies anywhere in the world. We agree the scope, run the work and report on it remotely, in Arabic and English, and plan working hours around your time zone.",
  },
  {
    question: "Who works on our account?",
    answer:
      "Depending on the engagement, work is carried out by employees working remotely or from our offices in Jordan, or by contracted specialists — all organized and supervised by JoDesx. The team structure is described in the operating agreement, so you know how your work is staffed.",
  },
  {
    question: "How do we start?",
    answer:
      "With a conversation about your operation. If there's a fit, we define scope in writing and usually begin with a contained piece of work before expanding.",
  },
  {
    question: "How do you handle our data?",
    answer:
      "The team works inside your tools wherever possible, with access you grant and can revoke. Confidentiality and data-handling terms are agreed in writing before any access is given.",
  },
];

/* ------------------------------------------------------------------------
 * About
 * --------------------------------------------------------------------- */
export const about = {
  hero: {
    title: "A company built on the belief that operations should create clarity.",
    lead: "JoDesx is a business operations company based in Jordan. We help companies anywhere in the world extend their operational capacity through structured teams — remote or on-site in Jordan — human expertise and well-defined workflows.",
  },
  why: {
    title: "Why JoDesx exists",
    paragraphs: [
      "Growing companies reach a point where operational work — reviewing content, answering customers, processing data — starts to compete with the work that moves the business forward. Handing that work to a partner works best when the partner takes full ownership of how it runs.",
      "JoDesx was set up to provide that ownership. We treat every engagement as an operation to be designed: what the work is, how it flows, who decides what, how quality is checked and how results are reported. The people matter enormously — and they do their best work inside a structure that makes good judgment repeatable.",
    ],
  },
  philosophy: [
    {
      title: "Clarity before capacity",
      body: "Adding people to an unclear process multiplies the confusion. We define the work first.",
    },
    {
      title: "People do the judgment work",
      body: "Moderation, support and data review depend on human reading of context. Our job is to give people the training, guidelines and support to do it well.",
    },
    {
      title: "Process is the safety net",
      body: "Documented procedures, quality sampling and escalation paths protect outcomes on the days when something unexpected happens.",
    },
    {
      title: "Say what is true",
      body: "We tell clients what we can staff, what we can't, and where a process isn't ready to transfer yet.",
    },
  ] satisfies TextBlock[],
  jordan: {
    title: "Based in Jordan, working worldwide",
    paragraphs: [
      "JoDesx is based in Jordan and works with companies in any part of the world. Jordan sits at UTC+3, which overlaps with the working day across Europe and the Gulf and with the start of the working day in North America.",
      "We see that position as practical, not decorative: it shapes coverage planning and how we communicate with clients across time zones.",
    ],
  },
};

/* ------------------------------------------------------------------------
 * Services overview — comparison
 * --------------------------------------------------------------------- */
export const comparisonRows: { label: string; values: Record<ServiceSlug, string> }[] = [
  {
    label: "What you hand over",
    values: {
      "content-moderation": "Review queues, reports and your content policy",
      "customer-support": "Inbound conversations and your support policies",
      "call-center": "Inbound lines, outbound lists and your call scripts",
      sales: "Your offer, target customers and sales targets",
      "back-office": "Recurring administrative and data tasks",
      "ai-data-operations": "Datasets, a labeling schema and guidelines",
    },
  },
  {
    label: "What comes back",
    values: {
      "content-moderation": "Consistent, logged decisions and escalations",
      "customer-support": "Resolved tickets and insight into recurring issues",
      "call-center": "Answered calls, completed outreach and call outcome reports",
      sales: "Qualified meetings, a working pipeline and closed deals",
      "back-office": "Verified records, delivered on schedule",
      "ai-data-operations": "Validated, structured data with a quality summary",
    },
  },
  {
    label: "Decisions that stay with you",
    values: {
      "content-moderation": "Policy, edge cases and appeals",
      "customer-support": "Refund limits, exceptions and technical faults",
      "call-center": "Script approval, offers, refunds and escalated complaints",
      sales: "Pricing, discounts, contract terms and key accounts",
      "back-office": "Approvals and anything outside procedure",
      "ai-data-operations": "Guideline definitions and acceptance thresholds",
    },
  },
  {
    label: "A typical first step",
    values: {
      "content-moderation": "Review a sample of decisions against your policy",
      "customer-support": "Classify recent tickets by type and complexity",
      "call-center": "Map call types, volumes and peak hours together",
      sales: "Agree the ideal customer, the pitch and what counts as qualified",
      "back-office": "Document one recurring process together",
      "ai-data-operations": "Run a calibrated pilot batch",
    },
  },
];

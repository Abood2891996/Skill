/**
 * "Why JoDesx" — the reasons a business should choose JoDesx.
 * Every reason is a mechanism (something we actually do) paired with the
 * benefit the client feels. No unverifiable superlatives, no invented proof.
 */

export interface Reason {
  id: string;
  title: string;
  body: string;
  /** The tangible outcome for the client. */
  outcome: string;
}

export const whyHero = {
  title: "We take the work as it is and make it run better.",
  lead: "Experienced specialists design, staff and run each operation with you, and show you the evidence at every step.",
};

/** The four reasons that lead on the homepage. */
export const coreReasons: Reason[] = [
  {
    id: "practitioners",
    title: "Run by people who have done the work",
    body: "Every team is led by practitioners who have worked sales floors, call centers, support queues, moderation policy, back-office processing and data projects themselves. They spot problems early because they have solved them before.",
    outcome: "Sound judgment from the first day.",
  },
  {
    id: "standard",
    title: "A standard that rises over time",
    body: "We write down what good looks like, measure the team against it every week and tighten it as we learn your business. When an error appears, we fix its cause in the process so it does not come back.",
    outcome: "Quality that keeps improving, by design.",
  },
  {
    id: "language",
    title: "Native Arabic. Professional English.",
    body: "Our people speak Arabic natively, understand the region's dialects and culture, and work in professional English. Your customers are answered by people who understand what they mean, as well as what they say.",
    outcome: "Every customer served in their own language.",
  },
  {
    id: "evidence",
    title: "You see what we see",
    body: "Sampled reviews, error logs and the reports we agree on arrive on schedule. Any part of the work can be opened and checked by your team at any time.",
    outcome: "Confidence you can verify yourself.",
  },
];

/** Further reasons, shown on the Why JoDesx page. */
export const moreReasons: Reason[] = [
  {
    id: "written",
    title: "Agreed in writing before day one",
    body: "Scope, responsibilities, decision rights, escalation paths and quality measures are written and signed off before the first task. Everyone knows what is expected and who decides.",
    outcome: "Clear expectations from the start.",
  },
  {
    id: "pilot",
    title: "Start small, see the results, then grow",
    body: "Begin with one queue, one process or one pilot batch. You review real output and real quality data before committing to more.",
    outcome: "A safe start backed by evidence.",
  },
  {
    id: "trained",
    title: "Trained on your rules before your customers",
    body: "Each person learns your product, policies and tools through structured onboarding, then works under supervision before taking full volume.",
    outcome: "A faster path to full quality.",
  },
  {
    id: "control",
    title: "Your systems, your data",
    body: "Our teams work inside your tools with access you grant and can revoke at any time. Records and history stay with you.",
    outcome: "Full control stays on your side.",
  },
  {
    id: "timezone",
    title: "Work moves while you sleep",
    body: "From Jordan (UTC+3), our day overlaps fully with Europe and the Gulf. For North American teams, work progresses overnight and is ready when your day begins.",
    outcome: "Longer coverage and faster turnaround.",
  },
  {
    id: "access",
    title: "A direct line to the person in charge",
    body: "You get a named lead who knows your operation in detail and answers with full context.",
    outcome: "Issues raised early and closed quickly.",
  },
  {
    id: "honest",
    title: "A straight answer on fit",
    body: "If a process is not ready to hand over, or a language is one we cannot staff well, we tell you before you sign. We commit only to what we can deliver.",
    outcome: "Expectations that match reality.",
  },
  {
    id: "flexible",
    title: "Scale up for the peak, down after it",
    body: "Grow the team for a launch, a backlog or a seasonal rush, and scale back when volume settles, within the flexibility agreed in your engagement.",
    outcome: "The capacity you need, when you need it.",
  },
];

export interface Inclusion {
  label: string;
  detail: string;
}

/** What every JoDesx engagement includes (shown on the Why JoDesx page). */
export const inclusions: Inclusion[] = [
  { label: "Workflow design", detail: "Designed with you and documented before work begins." },
  { label: "Recruiting and training", detail: "Handled by JoDesx, including onboarding on your tools, products and policies." },
  { label: "Supervision", detail: "Day-to-day supervision by JoDesx; you review outcomes." },
  { label: "Quality measurement", detail: "Sampling, calibration and error tracking built into every engagement." },
  { label: "Reporting", detail: "Volumes, turnaround and quality findings, on a schedule agreed with you." },
  { label: "Working model", detail: "Remote or on-site at our offices in Jordan, as your operation requires." },
  { label: "Scaling", detail: "Capacity adjusted within the flexibility agreed in your engagement." },
  { label: "Documentation", detail: "Written procedures for every task — and yours to keep." },
];

/** Plain-language commitments. */
export const commitments: string[] = [
  "We put scope in writing before work begins.",
  "We only commit to what we can staff properly.",
  "You will hear about problems from us first.",
  "Your data stays in your systems wherever possible.",
  "The documentation we create belongs to you.",
  "Reporting arrives on the schedule we agreed.",
];

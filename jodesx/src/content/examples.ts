import type { ServiceSlug } from "./types";

/**
 * One worked example per service: what arrives, what the team does with it and what the
 * reviewer checks. Invented to show how the work is done, and labelled as such on the page.
 * No real client, customer or result is described.
 */
export interface WorkedExample {
  slug: ServiceSlug;
  /** Short tab label. */
  tab: string;
  received: ExampleText;
  handled: ExampleText;
  /** Reviewer's note. Text between [[ and ]] is marked with the highlighter. */
  review: string;
}

export interface ExampleText {
  label: string;
  text: string;
  /** Language of the text when it differs from the page. */
  lang?: "ar" | "en";
  /** Meaning in the page language, for text in another language. */
  gloss?: string;
}

export const examples: WorkedExample[] = [
  {
    slug: "customer-support",
    tab: "Support",
    received: {
      label: "Customer writes",
      lang: "ar",
      text: "طلبت قبل أسبوع ولسا ما وصلني إشي. وين الطلب؟",
      gloss: "I ordered a week ago and nothing has arrived. Where is my order?",
    },
    handled: {
      label: "We reply",
      lang: "ar",
      text: "أهلًا ريم، نعتذر عن التأخير. الطلب عند شركة التوصيل، وتوقّف لأن رقم الشقة غير مكتوب في العنوان. أرسلي لنا الرقم ونحدّثه مباشرة.",
      gloss: "Hi Reem, sorry for the delay. The courier has your order. It stopped because the address has no flat number. Send it to us and we'll update it right away.",
    },
    review: "[[Found the cause before replying]], and gave one clear next step. The checkout form never asks for a flat number, so we told the client.",
  },
  {
    slug: "call-center",
    tab: "Calls",
    received: { label: "Caller says", text: "I need to move my appointment, and I can only come after five." },
    handled: { label: "Agent does", text: "Checks the name and booking, offers the two free slots after five, books Tuesday at 17:30 and adds a reminder for Monday." },
    review: "[[Read the new time back to the caller.]] The old slot was released for someone else.",
  },
  {
    slug: "sales",
    tab: "Sales",
    received: { label: "Lead asks", text: "Do your invoices work in Arabic? We are 40 people in two branches." },
    handled: { label: "Rep does", text: "Calls back, asks how they invoice today and who signs off, and books a demo with both branch managers." },
    review: "[[Did not promise the Arabic layout.]] The question went to the client's product team before the demo.",
  },
  {
    slug: "content-moderation",
    tab: "Moderation",
    received: { label: "Reported comment", text: "Selling my old phone, almost new. Message me on 07X XXX XXXX." },
    handled: { label: "Moderator decides", text: "Hidden. Rule 4.2: no phone numbers in public comments. The writer is told why, and how to post it again." },
    review: "[[Rule number recorded with the decision.]] The same number appeared in two other posts, so the case went to the trust and safety team.",
  },
  {
    slug: "back-office",
    tab: "Back office",
    received: { label: "Supplier invoice", text: "Total due: 1,240.00. The purchase order says 1,204.00." },
    handled: { label: "Operator does", text: "Enters every field except the total, and sends both documents to the client's accounts contact with one question." },
    review: "[[Asked instead of guessing.]] The entry stays open until the answer arrives.",
  },
  {
    slug: "ai-data-operations",
    tab: "AI data",
    received: {
      label: "Sentence to label",
      lang: "ar",
      text: "خدمة ولا أروع، استنيت ساعتين بس!",
      gloss: "“Couldn't ask for better service, I only waited two hours!”",
    },
    handled: { label: "Annotator labels", text: "Sentiment: negative. Tone: sarcastic. Dialect: Levantine." },
    review: "[[Read the tone, not just the words.]] The guideline has no rule for sarcasm, so we asked the client's team to add one.",
  },
];

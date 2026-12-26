import { Suspense } from "react";
import { ContactForm } from "@/components/forms/ContactForm";
import { Breadcrumbs } from "@/components/ui/Breadcrumbs";
import { JsonLd } from "@/components/ui/JsonLd";
import { lhref, type Locale } from "@/content/i18n";
import { site } from "@/content/site";
import { ui } from "@/content/ui";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const CONTACT_META = {
  en: {
    title: "Contact — Start an Inquiry",
    description:
      "Tell JoDesx about the work you want handled: sales, call center, support, moderation, back-office or AI data. A person reads every inquiry.",
  },
  ar: {
    title: "تواصل معنا — ابدأ طلبك",
    description:
      "أخبر JoDesx عن العمل الذي تريد إسناده: المبيعات، أو مركز الاتصال، أو دعم العملاء، أو الإشراف على المحتوى، أو العمليات المكتبية، أو بيانات الذكاء الاصطناعي. يقرأ كل طلب شخصٌ من فريقنا.",
  },
};

const T = {
  en: {
    title: "Tell us about the operation you want to run.",
    lead: "Share what you know now. Rough numbers are fine — the first conversation is where the details get worked out.",
    formLabel: "Inquiry form",
    next: "What happens next",
    step: "Step",
    nextSteps: [
      { title: "We read your inquiry", body: "A person reviews what you've shared and notes the questions that shape scope." },
      { title: "A first conversation", body: "We talk through the work, volumes, tools and what success looks like for you." },
      { title: "A written outline", body: "If there's a fit, you receive a proposed structure: scope, team, workflow and reporting." },
    ],
    noObligation: "No obligation.",
    noObligationBody: "An inquiry is the start of a conversation, not a commitment.",
    private: "Your details stay private.",
    privateBody: "They are used only to respond to you — see our",
    privacy: "privacy policy",
    preferEmail: "Prefer email? Write to",
  },
  ar: {
    title: "أخبرنا عن العمليات التي تريد تشغيلها.",
    lead: "شاركنا ما تعرفه الآن، والأرقام التقريبية تكفي، فالمحادثة الأولى هي التي نحدد فيها التفاصيل.",
    formLabel: "نموذج الطلب",
    next: "ماذا يحدث بعد ذلك",
    step: "الخطوة",
    nextSteps: [
      { title: "نقرأ طلبك", body: "يراجع أحد أفراد فريقنا ما شاركته ويسجّل الأسئلة التي تحدد النطاق." },
      { title: "محادثة أولى", body: "نناقش العمل والأحجام والأدوات وما يعنيه النجاح بالنسبة إليك." },
      { title: "تصوّر مكتوب", body: "إذا وجدنا توافقًا، يصلك هيكل مقترح يشمل النطاق والفريق وسير العمل والتقارير." },
    ],
    noObligation: "دون أي التزام.",
    noObligationBody: "الطلب بداية محادثة، وليس تعهدًا.",
    private: "بياناتك تبقى خاصة.",
    privateBody: "نستخدمها فقط للرد عليك. اطّلع على",
    privacy: "سياسة الخصوصية",
    preferEmail: "تفضّل البريد الإلكتروني؟ راسلنا على",
  },
};

export function ContactView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const x = T[locale];
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.contact, path: L("/contact") },
  ];
  return (
    <>
      <div className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+3.5rem)] pb-14">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative">
          <Breadcrumbs items={crumbs} />
          <h1 className="type-display-xl mt-10 max-w-4xl">{x.title}</h1>
          <p className="type-lead mt-6 max-w-2xl">{x.lead}</p>
        </div>
      </div>

      <section className="surface-light section-pad !pt-14 sm:!pt-20" aria-label={x.formLabel}>
        <div className="container-site grid gap-14 lg:grid-cols-[1fr_1.5fr] lg:gap-20">
          <aside className="order-2 lg:order-1">
            <div className="lg:sticky lg:top-28">
              <h2 className="type-title">{x.next}</h2>
              <ol className="mt-6 grid gap-0 border-s border-line-strong">
                {x.nextSteps.map((s, i) => (
                  <li key={s.title} className="relative pb-8 ps-7 last:pb-0">
                    <span aria-hidden="true" className="absolute -start-[5px] top-1.5 size-[9px] bg-navy-900" />
                    <h3 className="font-semibold">
                      <span className="sr-only">{x.step} {i + 1}: </span>
                      {s.title}
                    </h3>
                    <p className="mt-1 text-fg-muted">{s.body}</p>
                  </li>
                ))}
              </ol>

              <div className="mt-12 grid gap-4 border-t border-line pt-8 text-fg-muted">
                <p>
                  <span className="font-semibold text-fg">{x.noObligation}</span> {x.noObligationBody}
                </p>
                <p>
                  <span className="font-semibold text-fg">{x.private}</span> {x.privateBody}{" "}
                  <a href={L("/privacy")} className="underline underline-offset-4">
                    {x.privacy}
                  </a>
                  .
                </p>
                {site.contactEmail && (
                  <p>
                    {x.preferEmail}{" "}
                    <a dir="ltr" className="font-medium text-fg underline underline-offset-4" href={`mailto:${site.contactEmail}`}>
                      {site.contactEmail}
                    </a>
                    .
                  </p>
                )}
              </div>
            </div>
          </aside>

          <div className="order-1 rounded-[var(--radius-xl)] border border-line bg-paper p-6 shadow-[0_30px_60px_-40px_rgb(11_18_32/0.35)] sm:p-10 lg:order-2">
            <Suspense fallback={<div className="min-h-[60rem]" aria-busy="true" />}>
              <ContactForm contactEmail={site.contactEmail} />
            </Suspense>
          </div>
        </div>
      </section>

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}

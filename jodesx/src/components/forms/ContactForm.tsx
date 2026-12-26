"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { AlertCircle, Check, Copy, LoaderCircle } from "lucide-react";
import { lhref, type Locale } from "@/content/i18n";
import { getContent } from "@/content/localized";
import { ui } from "@/content/ui";
import { useLocale } from "@/hooks/useLocale";
import { teamBrief } from "@/lib/team-builder";
import {
  contactMethodOptions,
  contactSchema,
  fieldErrors,
  isPersonalEmail,
  serviceOptions,
  teamSizeOptions,
  timelineOptions,
  type ContactField,
  type ContactInput,
} from "@/lib/validation/contact";
import { cn } from "@/lib/utils/cn";
import { Field, Select, TextArea, TextInput } from "./fields";

const AR_OPTIONS: Record<string, string> = {
  "content-moderation": "الإشراف على المحتوى",
  "customer-support": "دعم العملاء",
  "call-center": "مركز الاتصال",
  sales: "المبيعات",
  "back-office": "العمليات المكتبية",
  "ai-data-operations": "عمليات بيانات الذكاء الاصطناعي",
  "not-sure": "لم أحدد بعد، ساعدوني في الاختيار",
  exploring: "أستكشف الخيارات",
  "within-1-month": "خلال شهر",
  "1-3-months": "خلال شهر إلى 3 أشهر",
  "3-plus-months": "بعد أكثر من 3 أشهر",
  email: "البريد الإلكتروني",
  "video-call": "مكالمة فيديو",
  phone: "الهاتف",
};
const AR_TEAM_SIZE: Record<string, string> = {
  "not-sure": "لم أحدد بعد",
  "1-5": "من 1 إلى 5 أشخاص",
  "6-15": "من 6 إلى 15 شخصًا",
  "16-50": "من 16 إلى 50 شخصًا",
  "50-plus": "أكثر من 50 شخصًا",
};

/** Arabic error text per field; the checks themselves stay in the shared schema. */
const AR_ERRORS: Partial<Record<ContactField, string>> = {
  name: "اكتب اسمك (حرفان على الأقل).",
  email: "اكتب بريدًا إلكترونيًا صحيحًا، مثل name@company.com.",
  company: "اكتب اسم شركتك (حرفان على الأقل).",
  service: "اختر الخدمة التي تهمّك.",
  requirements: "اكتب وصفًا مختصرًا لما تحتاجه (20 حرفًا على الأقل، و4000 حرف كحد أقصى).",
  contactMethod: "اختر طريقة التواصل التي تفضّلها.",
  phone: "اكتب رقم الهاتف مع رمز الدولة، مثل ‎+962 7 9123 4567.",
  consent: "يُرجى تأكيد موافقتك على سياسة الخصوصية.",
};

const T = {
  en: {
    received: "Inquiry received.",
    thanks: (name: string) => `Thank you, ${name}. Your inquiry has been delivered to the JoDesx team`,
    withRef: "with reference",
    next1: "We read it and note any questions about scope.",
    next2: (method: string) => `We contact you by ${method.toLowerCase()} to arrange a first conversation.`,
    next3: "If there is a fit, we follow up with a written outline of scope and structure.",
    readHow: "Read how engagements run",
    personal: "A company address helps us understand who we're speaking with — but this one works too.",
    requiredNote: ["Fields marked", "required", "are required."],
    aboutYou: "About you",
    fullName: "Full name",
    company: "Company",
    workEmail: "Work email",
    aboutWork: "About the work",
    service: "Service of interest",
    chooseService: "Choose a service",
    need: "What do you need help with?",
    needHint: "The work involved, rough volumes, tools you use, and anything that makes it tricky.",
    teamSize: "Estimated team size",
    ifKnown: "Select if known",
    start: "Preferred start",
    reach: "How should we reach you?",
    phone: "Phone number",
    phoneHint: "Include the country code.",
    agree: "I agree that JoDesx may use these details to respond to my inquiry, as described in the",
    privacy: "privacy policy",
    optional: "(optional)",
    notConnected: "Online inquiries are not connected yet.",
    failed: "Something went wrong while sending. Please try again.",
    offline: "We couldn't reach the server. Check your connection and try again.",
    byEmail: "Please send your inquiry by email to",
    keptBelow: "Your details are kept in the form below.",
    keptCopy: "Your details are kept in the form. Copy them below so nothing is lost.",
    copied: "Copied",
    copy: "Copy my inquiry",
    sending: "Sending inquiry…",
    send: "Send inquiry",
    onlyUse: "We only use these details to respond to you.",
    challenge: (label: string) => `Main challenge: ${label}.\n\n`,
  },
  ar: {
    received: "تم استلام طلبك.",
    thanks: (name: string) => `شكرًا ${name}. وصل طلبك إلى فريق JoDesx`,
    withRef: "برقم مرجعي",
    next1: "نقرأ طلبك ونسجّل أي أسئلة تتعلق بالنطاق.",
    next2: (method: string) => `نتواصل معك عبر ${method} لترتيب محادثة أولى.`,
    next3: "إذا وجدنا توافقًا، نرسل إليك تصورًا مكتوبًا للنطاق والهيكل.",
    readHow: "اطّلع على طريقة سير التعاقد",
    personal: "يساعدنا بريد الشركة على معرفة الجهة التي نتحدث معها، لكن هذا البريد مقبول أيضًا.",
    requiredNote: ["الحقول المميّزة بعلامة", "مطلوبة", "حقول إلزامية."],
    aboutYou: "معلوماتك",
    fullName: "الاسم الكامل",
    company: "الشركة",
    workEmail: "البريد الإلكتروني للعمل",
    aboutWork: "عن العمل",
    service: "الخدمة المطلوبة",
    chooseService: "اختر خدمة",
    need: "ما الذي تحتاج المساعدة فيه؟",
    needHint: "طبيعة العمل، والأحجام التقريبية، والأدوات التي تستخدمها، وأي صعوبات خاصة به.",
    teamSize: "حجم الفريق المتوقع",
    ifKnown: "اختر إن كنت تعرف",
    start: "موعد البدء المفضّل",
    reach: "كيف تفضّل أن نتواصل معك؟",
    phone: "رقم الهاتف",
    phoneHint: "أضف رمز الدولة.",
    agree: "أوافق على أن تستخدم JoDesx هذه البيانات للرد على طلبي، وفق ما توضحه",
    privacy: "سياسة الخصوصية",
    optional: "(اختياري)",
    notConnected: "استقبال الطلبات عبر الموقع غير مفعّل بعد.",
    failed: "حدث خطأ أثناء الإرسال. يُرجى المحاولة مرة أخرى.",
    offline: "تعذّر الوصول إلى الخادم. تحقّق من اتصالك وحاول مرة أخرى.",
    byEmail: "يُرجى إرسال طلبك بالبريد الإلكتروني إلى",
    keptBelow: "بياناتك محفوظة في النموذج أدناه.",
    keptCopy: "بياناتك محفوظة في النموذج. انسخها أدناه حتى لا يضيع شيء.",
    copied: "تم النسخ",
    copy: "انسخ طلبي",
    sending: "جارٍ إرسال الطلب…",
    send: "أرسل الطلب",
    onlyUse: "نستخدم هذه البيانات للرد عليك فقط.",
    challenge: (label: string) => `التحدي الرئيسي: ${label}.\n\n`,
  },
};

function arTeamBrief(params: { get(name: string): string | null }): string {
  const t = ui("ar").team;
  const parts = [t.langOptions[params.get("lang") ?? ""], t.hourOptions[params.get("hours") ?? ""], t.whereOptions[params.get("where") ?? ""]].filter(Boolean);
  return parts.length ? `الفريق الذي أفكر فيه: ${parts.join(" · ")}.\n\n` : "";
}

type Status =
  | { kind: "idle" }
  | { kind: "submitting" }
  | { kind: "success"; reference: string | null }
  | { kind: "not_configured"; message: string }
  | { kind: "error"; message: string };

type Values = {
  name: string;
  email: string;
  company: string;
  service: string;
  requirements: string;
  teamSize: string;
  timeline: string;
  contactMethod: string;
  phone: string;
  consent: boolean;
  website: string;
};

const EMPTY: Values = {
  name: "",
  email: "",
  company: "",
  service: "",
  requirements: "",
  teamSize: "",
  timeline: "",
  contactMethod: "email",
  phone: "",
  consent: false,
  website: "",
};

function toInput(v: Values, startedAt: number): ContactInput {
  return {
    name: v.name,
    email: v.email,
    company: v.company,
    service: v.service as ContactInput["service"],
    requirements: v.requirements,
    teamSize: (v.teamSize || undefined) as ContactInput["teamSize"],
    timeline: (v.timeline || undefined) as ContactInput["timeline"],
    contactMethod: v.contactMethod as ContactInput["contactMethod"],
    phone: v.phone || undefined,
    consent: v.consent as true,
    website: v.website || undefined,
    startedAt,
  };
}

export function ContactForm({ contactEmail }: { contactEmail: string }) {
  const params = useSearchParams();
  const locale: Locale = useLocale();
  const x = T[locale];
  const ar = locale === "ar";
  const opt = (o: { value: string; label: string }) => (ar ? (AR_OPTIONS[o.value] ?? o.label) : o.label);
  const sizeOpt = (o: { value: string; label: string }) => (ar ? (AR_TEAM_SIZE[o.value] ?? o.label) : o.label);
  const localize = (found: Partial<Record<ContactField, string>>) =>
    ar ? (Object.fromEntries(Object.keys(found).map((k) => [k, AR_ERRORS[k as ContactField] ?? found[k as ContactField]])) as Partial<Record<ContactField, string>>) : found;
  const [values, setValues] = useState<Values>(() => {
    const service = params.get("service") ?? "";
    const challenge = getContent(locale).challenges.find((c) => c.id === params.get("challenge"));
    return {
      ...EMPTY,
      service: serviceOptions.some((o) => o.value === service) ? service : "",
      teamSize: teamSizeOptions.some((o) => o.value === params.get("team")) ? (params.get("team") as string) : EMPTY.teamSize,
      requirements: (challenge ? T[locale].challenge(challenge.label) : "") + (locale === "ar" ? arTeamBrief(params) : teamBrief(params)),
    };
  });
  const [errors, setErrors] = useState<Partial<Record<ContactField, string>>>({});
  const [touched, setTouched] = useState<Partial<Record<ContactField, boolean>>>({});
  const [status, setStatus] = useState<Status>({ kind: "idle" });
  const [copied, setCopied] = useState(false);
  const [startedAt] = useState(() => Date.now());
  const resultRef = useRef<HTMLDivElement>(null);
  const formRef = useRef<HTMLFormElement>(null);

  useEffect(() => {
    if (status.kind === "success" || status.kind === "not_configured" || status.kind === "error") {
      resultRef.current?.focus();
    }
  }, [status.kind]);

  const validate = (v: Values) => {
    const parsed = contactSchema.safeParse(toInput(v, startedAt));
    return parsed.success ? {} : localize(fieldErrors(parsed.error));
  };

  const update = <K extends keyof Values>(key: K, value: Values[K]) => {
    const next = { ...values, [key]: value };
    setValues(next);
    if (touched[key as ContactField]) setErrors(validate(next));
  };

  const blur = (key: ContactField) => {
    setTouched((t) => ({ ...t, [key]: true }));
    setErrors(validate(values));
  };

  const errorFor = (key: ContactField) => (touched[key] ? errors[key] : undefined);

  async function onSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (status.kind === "submitting") return;

    const found = validate(values);
    const allTouched = Object.fromEntries(Object.keys(EMPTY).map((k) => [k, true])) as Record<ContactField, boolean>;
    setTouched(allTouched);
    setErrors(found);
    if (Object.keys(found).length > 0) {
      const first = Object.keys(found)[0];
      formRef.current?.querySelector<HTMLElement>(`[name="${first}"]`)?.focus();
      return;
    }

    setStatus({ kind: "submitting" });
    try {
      const res = await fetch("/api/contact", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(toInput(values, startedAt)),
      });
      const data = (await res.json().catch(() => ({}))) as {
        ok?: boolean;
        code?: string;
        message?: string;
        reference?: string | null;
        fields?: Partial<Record<ContactField, string>>;
      };

      if (res.ok && data.ok) {
        setStatus({ kind: "success", reference: data.reference ?? null });
        return;
      }
      if (data.code === "validation" && data.fields) {
        setErrors(localize(data.fields));
        setStatus({ kind: "idle" });
        return;
      }
      if (data.code === "not_configured") {
        setStatus({ kind: "not_configured", message: ar ? x.notConnected : (data.message ?? x.notConnected) });
        return;
      }
      setStatus({ kind: "error", message: ar ? x.failed : (data.message ?? x.failed) });
    } catch {
      setStatus({ kind: "error", message: x.offline });
    }
  }

  const summaryText = () => {
    const label = (opts: readonly { value: string; label: string }[], v: string) => opts.find((o) => o.value === v)?.label ?? "—";
    return [
      `Name: ${values.name}`,
      `Email: ${values.email}`,
      `Company: ${values.company}`,
      `Service: ${label(serviceOptions, values.service)}`,
      `Team size: ${label(teamSizeOptions, values.teamSize)}`,
      `Timeline: ${label(timelineOptions, values.timeline)}`,
      `Preferred contact: ${label(contactMethodOptions, values.contactMethod)}${values.phone ? ` (${values.phone})` : ""}`,
      "",
      values.requirements,
    ].join("\n");
  };

  async function copySummary() {
    try {
      await navigator.clipboard.writeText(summaryText());
      setCopied(true);
      window.setTimeout(() => setCopied(false), 2500);
    } catch {
      setCopied(false);
    }
  }

  if (status.kind === "success") {
    return (
      <div ref={resultRef} tabIndex={-1} className="blueprint-detail rounded-[var(--radius-lg)] border border-line bg-surface-raised p-8 outline-none sm:p-10" role="status">
        <span className="grid size-12 place-items-center rounded-full bg-navy-900 text-cyan-400">
          <Check size={22} aria-hidden="true" />
        </span>
        <h2 className="type-display-md mt-6">{x.received}</h2>
        <p className="mt-4 text-fg-muted">
          {x.thanks(values.name.split(" ")[0] ?? "")}
          {status.reference ? (
            <>
              {" "}
              {x.withRef} <strong className="text-fg">{status.reference}</strong>
            </>
          ) : null}
          .
        </p>
        <ol className="mt-8 grid gap-4 border-t border-line pt-6">
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">1.</span>
            <span className="text-fg-muted">{x.next1}</span>
          </li>
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">2.</span>
            <span className="text-fg-muted">{x.next2(opt(contactMethodOptions.find((o) => o.value === values.contactMethod) ?? contactMethodOptions[0]))}</span>
          </li>
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">3.</span>
            <span className="text-fg-muted">{x.next3}</span>
          </li>
        </ol>
        <Link href={lhref(locale, "/how-we-work")} className="link-signal mt-8">
          {x.readHow}
        </Link>
      </div>
    );
  }

  const submitting = status.kind === "submitting";
  const personalEmailHint =
    values.email.includes("@") && isPersonalEmail(values.email) && !errorFor("email")
      ? x.personal
      : undefined;

  return (
    <form ref={formRef} onSubmit={onSubmit} noValidate className="contact-form grid gap-10" aria-describedby="form-required-note">
      <p id="form-required-note" className="text-sm text-fg-subtle">
        {x.requiredNote[0]} <span aria-hidden="true">*</span>
        <span className="sr-only">{x.requiredNote[1]}</span> {x.requiredNote[2]}
      </p>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{x.aboutYou}</legend>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field id="name" label={x.fullName} required error={errorFor("name")}>
            {(a) => (
              <TextInput {...a} name="name" autoComplete="name" value={values.name} onChange={(e) => update("name", e.target.value)} onBlur={() => blur("name")} />
            )}
          </Field>
          <Field id="company" label={x.company} required error={errorFor("company")}>
            {(a) => (
              <TextInput
                {...a}
                name="company"
                autoComplete="organization"
                value={values.company}
                onChange={(e) => update("company", e.target.value)}
                onBlur={() => blur("company")}
              />
            )}
          </Field>
        </div>
        <Field id="email" label={x.workEmail} required error={errorFor("email")} hint={personalEmailHint}>
          {(a) => (
            <TextInput
              {...a}
              name="email"
              type="email"
              inputMode="email"
              autoComplete="email"
              spellCheck={false}
              dir="ltr"
              value={values.email}
              onChange={(e) => update("email", e.target.value)}
              onBlur={() => blur("email")}
            />
          )}
        </Field>
      </fieldset>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{x.aboutWork}</legend>
        <Field id="service" label={x.service} required error={errorFor("service")}>
          {(a) => (
            <Select {...a} name="service" value={values.service} onChange={(e) => update("service", e.target.value)} onBlur={() => blur("service")}>
              <option value="" disabled>
                {x.chooseService}
              </option>
              {serviceOptions.map((o) => (
                <option key={o.value} value={o.value}>
                  {opt(o)}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <Field
          id="requirements"
          label={x.need}
          required
          error={errorFor("requirements")}
          hint={x.needHint}
          counter={`${values.requirements.trim().length} / 4000`}
        >
          {(a) => (
            <TextArea
              {...a}
              name="requirements"
              rows={6}
              maxLength={4000}
              value={values.requirements}
              onChange={(e) => update("requirements", e.target.value)}
              onBlur={() => blur("requirements")}
            />
          )}
        </Field>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field id="teamSize" label={x.teamSize} optional optionalText={x.optional}>
            {(a) => (
              <Select {...a} name="teamSize" value={values.teamSize} onChange={(e) => update("teamSize", e.target.value)}>
                <option value="">{x.ifKnown}</option>
                {teamSizeOptions.map((o) => (
                  <option key={o.value} value={o.value}>
                    {sizeOpt(o)}
                  </option>
                ))}
              </Select>
            )}
          </Field>
          <Field id="timeline" label={x.start} optional optionalText={x.optional}>
            {(a) => (
              <Select {...a} name="timeline" value={values.timeline} onChange={(e) => update("timeline", e.target.value)}>
                <option value="">{x.ifKnown}</option>
                {timelineOptions.map((o) => (
                  <option key={o.value} value={o.value}>
                    {opt(o)}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        </div>
      </fieldset>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{x.reach}</legend>
        <div className="grid grid-cols-3 gap-2">
          {contactMethodOptions.map((o) => {
            const checked = values.contactMethod === o.value;
            return (
              <label
                key={o.value}
                className={cn(
                  "flex cursor-pointer items-center justify-center rounded-[var(--radius-md)] border px-3 py-3 text-center text-[0.95rem] font-medium transition-colors has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-[var(--focus)]",
                  checked ? "border-navy-900 bg-navy-900 text-soft-white" : "border-line-strong bg-paper hover:border-fg-subtle",
                )}
              >
                <input
                  type="radio"
                  name="contactMethod"
                  value={o.value}
                  checked={checked}
                  onChange={() => update("contactMethod", o.value)}
                  className="sr-only"
                />
                {opt(o)}
              </label>
            );
          })}
        </div>
        {values.contactMethod === "phone" && (
          <Field id="phone" label={x.phone} required error={errorFor("phone")} hint={x.phoneHint}>
            {(a) => (
              <TextInput
                {...a}
                name="phone"
                type="tel"
                autoComplete="tel"
                dir="ltr"
                value={values.phone}
                onChange={(e) => update("phone", e.target.value)}
                onBlur={() => blur("phone")}
              />
            )}
          </Field>
        )}
      </fieldset>

      {/* Honeypot — hidden from people and assistive tech; bots tend to fill it. */}
      <div aria-hidden="true" className="absolute start-[-10000px] top-auto h-px w-px overflow-hidden">
        <label htmlFor="website">Website</label>
        <input id="website" name="website" type="text" tabIndex={-1} autoComplete="off" value={values.website} onChange={(e) => update("website", e.target.value)} />
      </div>

      <div className="grid gap-2">
        <label className="flex cursor-pointer items-start gap-3">
          <input
            type="checkbox"
            name="consent"
            checked={values.consent}
            onChange={(e) => update("consent", e.target.checked)}
            onBlur={() => blur("consent")}
            aria-invalid={Boolean(errorFor("consent"))}
            aria-describedby={errorFor("consent") ? "consent-error" : undefined}
            className="mt-1 size-[18px] flex-none accent-[var(--violet-600)]"
          />
          <span className="text-fg-muted">
            {x.agree}{" "}
            <Link href={lhref(locale, "/privacy")} className="font-medium text-fg underline underline-offset-4">
              {x.privacy}
            </Link>
            . <span aria-hidden="true">*</span>
          </span>
        </label>
        {errorFor("consent") && (
          <p id="consent-error" className="field-error ms-[30px]">
            <AlertCircle size={15} aria-hidden="true" />
            {errorFor("consent")}
          </p>
        )}
      </div>

      {(status.kind === "error" || status.kind === "not_configured") && (
        <div ref={resultRef} tabIndex={-1} role="alert" className="rounded-[var(--radius-md)] border border-[color:var(--danger)] bg-[color-mix(in_oklab,var(--danger)_7%,transparent)] p-5 outline-none">
          <p className="flex items-start gap-2 font-semibold">
            <AlertCircle size={18} className="mt-0.5 flex-none text-[color:var(--danger)]" aria-hidden="true" />
            {status.message}
          </p>
          {status.kind === "not_configured" && (
            <div className="mt-3 grid gap-3 ps-[26px] text-fg-muted">
              <p>
                {contactEmail ? (
                  <>
                    {x.byEmail}{" "}
                    <a className="font-medium text-fg underline underline-offset-4" href={`mailto:${contactEmail}?subject=${encodeURIComponent(`Inquiry from ${values.company}`)}&body=${encodeURIComponent(summaryText())}`}>
                      {contactEmail}
                    </a>
                    . {x.keptBelow}
                  </>
                ) : (
                  <>{x.keptCopy}</>
                )}
              </p>
              <button type="button" onClick={copySummary} className="btn btn-secondary btn-sm w-fit">
                {copied ? <Check size={16} aria-hidden="true" /> : <Copy size={16} aria-hidden="true" />}
                {copied ? x.copied : x.copy}
              </button>
            </div>
          )}
        </div>
      )}

      <div className="flex flex-wrap items-center gap-5">
        <button type="submit" className="btn btn-primary min-w-48" disabled={submitting} aria-disabled={submitting}>
          {submitting ? (
            <>
              <LoaderCircle size={18} className="animate-spin" aria-hidden="true" />
              {x.sending}
            </>
          ) : (
            x.send
          )}
        </button>
        <p className="text-sm text-fg-subtle">{x.onlyUse}</p>
      </div>
    </form>
  );
}

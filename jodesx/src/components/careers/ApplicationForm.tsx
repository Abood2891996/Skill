"use client";

import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import { useEffect, useRef, useState, type DragEvent, type FormEvent } from "react";
import { AlertCircle, Check, FileText, LoaderCircle, Upload, X } from "lucide-react";
import { Field, Select, TextArea, TextInput } from "@/components/forms/fields";
import {
  applicationFieldErrors,
  applicationSchema,
  applicationSchemaOptionalMessage,
  availabilityOptions,
  checkCvBasics,
  CV_ACCEPT,
  type ApplicationField,
  type ApplicationInput,
} from "@/lib/validation/application";

type Status =
  | { kind: "idle" }
  | { kind: "submitting" }
  | { kind: "success"; reference: string | null }
  | { kind: "error"; message: string; notConfigured?: boolean };

const EMPTY = {
  fullName: "",
  email: "",
  phone: "",
  location: "",
  country: "",
  profileUrl: "",
  languages: "",
  availability: "",
  message: "",
  consent: false,
  website: "",
};
type Values = typeof EMPTY;

const STRINGS = {
  en: {
    applyingFor: "Applying for",
    requiredNote: ["Fields marked", "are required."],
    requiredSr: "required",
    details: "Your details",
    fullName: "Full name",
    email: "Email",
    phone: "Phone",
    phoneHint: "Include the country code.",
    location: "City and country",
    locationPlaceholder: "e.g. Amman, Jordan",
    city: "City",
    country: "Country where you would record",
    chooseCountry: "Choose a country",
    countryError: "Choose the country where you would record.",
    cityError: "Enter your city.",
    experience: "Your experience",
    cv: "CV",
    optional: "(optional)",
    drop: "Drop your CV here or click to choose a file",
    cvHint: "PDF, DOC or DOCX · up to 4 MB",
    remove: "Remove file",
    languages: "Languages you speak",
    languagesHint: "Include your level, e.g. English (fluent), Arabic (native).",
    start: "When could you start?",
    choose: "Choose one",
    availability: {} as Record<string, string>,
    profile: "LinkedIn or portfolio link",
    message: "Why are you a good fit?",
    messageHint: "A few sentences about relevant experience, strengths, or why this work interests you.",
    consent: ["I agree that JoDesx may use my details and CV to assess my application, as described in the", "privacy policy"],
    send: "Send application",
    sending: "Sending application…",
    usedFor: "Your details are used only for recruitment.",
    received: "Application received.",
    thanks: (name: string) => `Thank you, ${name}. Your application for`,
    sentTo: "has been sent to the JoDesx team",
    withRef: "with reference",
    readNote: "A person will read it. If your profile matches the role, we\u2019ll contact you about the next step.",
    otherRoles: "See other open roles",
    genericError: "Something went wrong while sending. Please try again.",
    offline: "We couldn't reach the server. Check your connection and try again.",
    emailInstead: ["Please email your CV to", "instead. Your details are kept in the form."],
    keptInForm: "Your details are kept in the form, so you can try again later.",
    fieldErrors: {} as Partial<Record<ApplicationField, string>>,
  },
  ar: {
    applyingFor: "التقديم على",
    requiredNote: ["الحقول المعلّمة بـ", "مطلوبة."],
    requiredSr: "مطلوب",
    details: "بياناتك",
    fullName: "الاسم الكامل",
    email: "البريد الإلكتروني",
    phone: "رقم الهاتف",
    phoneHint: "مع مفتاح الدولة، مثل ‎+966",
    location: "المدينة والدولة",
    locationPlaceholder: "مثال: الرياض، السعودية",
    city: "المدينة",
    country: "الدولة التي ستصوّر فيها",
    chooseCountry: "اختر الدولة",
    countryError: "اختر الدولة التي ستصوّر فيها.",
    cityError: "اكتب مدينتك.",
    experience: "خبرتك",
    cv: "السيرة الذاتية",
    optional: "(اختياري)",
    drop: "اسحب سيرتك الذاتية هنا أو اضغط لاختيار ملف",
    cvHint: "PDF أو DOC أو DOCX · حتى 4 ميغابايت",
    remove: "إزالة الملف",
    languages: "اللغات التي تتحدّثها",
    languagesHint: "مثال: العربية (اللغة الأم).",
    start: "متى تستطيع البدء؟",
    choose: "اختر",
    availability: { immediately: "فورًا", "2-weeks": "خلال أسبوعين", "1-month": "خلال شهر", later: "بعد أكثر من شهر" } as Record<string, string>,
    profile: "رابط حسابك على LinkedIn أو نماذج من أعمالك",
    message: "لماذا تناسبك هذه الوظيفة؟",
    messageHint: "بضع جمل عن خبرتك ونقاط قوّتك، وما يجذبك إلى هذا العمل.",
    consent: ["أوافق على أن تستخدم JoDesx بياناتي وسيرتي الذاتية لتقييم طلبي، وفق ما توضّحه", "سياسة الخصوصية"],
    send: "إرسال الطلب",
    sending: "جارٍ إرسال الطلب…",
    usedFor: "لا نستخدم بياناتك إلا لأغراض التوظيف.",
    received: "وصلنا طلبك.",
    thanks: (name: string) => `شكرًا يا ${name}، وصل طلبك للتقديم على وظيفة`,
    sentTo: "إلى فريق JoDesx",
    withRef: "برقم مرجعي",
    readNote: "سيقرأ طلبك أحد أفراد فريقنا، وإذا كان ملفك مناسبًا سنتواصل معك بشأن الخطوة التالية.",
    otherRoles: "الوظائف المتاحة الأخرى",
    genericError: "حدث خطأ أثناء الإرسال. حاول مرة أخرى.",
    offline: "تعذّر الاتصال. تأكد من الإنترنت وحاول مرة أخرى.",
    emailInstead: ["أرسل بياناتك إلى", "بدلًا من ذلك. بياناتك محفوظة في النموذج."],
    keptInForm: "بياناتك محفوظة في النموذج، فتستطيع المحاولة لاحقًا.",
    fieldErrors: {
      fullName: "اكتب اسمك الكامل.",
      email: "اكتب بريدًا إلكترونيًا صحيحًا، مثل name@example.com.",
      phone: "اكتب رقم الهاتف مع مفتاح الدولة، مثل ‎+966 50 123 4567.",
      location: "اكتب مدينتك ودولتك.",
      languages: "اكتب اللغات التي تتحدّثها.",
      availability: "اختر متى تستطيع البدء.",
      profileUrl: "اكتب رابطًا كاملًا يبدأ بـ https://",
      message: "اكتب نبذة لا تقل عن 50 حرفًا.",
      consent: "يجب الموافقة على سياسة الخصوصية.",
      cv: "أرفق السيرة الذاتية بصيغة PDF أو Word، بحجم 4 ميغابايت أو أقل.",
    } as Partial<Record<ApplicationField, string>>,
  },
};

function formatSize(bytes: number) {
  return bytes < 1024 * 1024 ? `${Math.max(1, Math.round(bytes / 1024))} KB` : `${(bytes / 1024 / 1024).toFixed(1)} MB`;
}

interface ApplicationFormProps {
  /** Job slug, or "general" for an open application. */
  job: string;
  roleTitle: string;
  contactEmail: string;
  /** When false, the CV is optional. */
  cvRequired?: boolean;
  /** Hands-on roles that ask for no CV or profile link at all. */
  hideCv?: boolean;
  /** Roles open in a fixed list of countries: shows a country list. */
  countries?: { code: string; name: string }[];
  /** When false, "Why are you a good fit?" is optional. */
  messageRequired?: boolean;
  /** Interface language. */
  locale?: "en" | "ar";
  /** Per-role wording for the "Why are you a good fit?" field (job front matter). */
  messageLabel?: string;
  messageHint?: string;
}

export function ApplicationForm({ job, roleTitle, contactEmail, cvRequired = true, hideCv = false, countries, messageRequired = true, locale = "en", messageLabel, messageHint }: ApplicationFormProps) {
  const base = STRINGS[locale];
  // Hands-on roles without a CV (cv: no) ask about the applicant's work rather than their experience.
  const handsOnAr = locale === "ar" && !cvRequired;
  const t = {
    ...base,
    ...(handsOnAr
      ? { experience: "عملك", consent: ["أوافق على أن تستخدم JoDesx بياناتي لتقييم طلبي، كما هو موضّح في", "سياسة الخصوصية"] }
      : {}),
    ...(hideCv && locale === "en"
      ? { experience: "Your work", consent: ["I agree that JoDesx may use my details to assess my application, as described in the", "privacy policy"] }
      : {}),
    message: messageLabel ?? base.message,
    messageHint: messageHint ?? base.messageHint,
    fieldErrors: {
      ...base.fieldErrors,
      // An optional note may be left empty; say so in the message.
      ...(locale === "ar" && !messageRequired ? { message: "اكتب نبذة قصيرة (50 حرفًا على الأقل) أو اتركها فارغة." } : {}),
    },
  };
  const localize = (found: Partial<Record<ApplicationField, string>>) => {
    if (locale === "en") return found;
    const out: Partial<Record<ApplicationField, string>> = {};
    for (const k of Object.keys(found) as ApplicationField[]) out[k] = t.fieldErrors[k] ?? found[k];
    return out;
  };
  const [values, setValues] = useState<Values>(EMPTY);
  const [cv, setCv] = useState<File | null>(null);
  const [dragging, setDragging] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<ApplicationField, string>>>({});
  const [touched, setTouched] = useState<Partial<Record<ApplicationField, boolean>>>({});
  const [status, setStatus] = useState<Status>({ kind: "idle" });
  const [startedAt] = useState(() => Date.now());
  const formRef = useRef<HTMLFormElement>(null);
  const resultRef = useRef<HTMLDivElement>(null);
  const fileRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (status.kind === "success" || status.kind === "error") resultRef.current?.focus();
  }, [status.kind]);

  const toInput = (v: Values): ApplicationInput => ({
    job,
    fullName: v.fullName,
    email: v.email,
    phone: v.phone,
    location: v.location,
    country: countries ? v.country || undefined : undefined,
    profileUrl: v.profileUrl || undefined,
    languages: v.languages,
    availability: v.availability,
    message: v.message,
    consent: v.consent as true,
    startedAt,
  });

  const validate = (v: Values, file: File | null) => {
    const parsed = (messageRequired ? applicationSchema : applicationSchemaOptionalMessage).safeParse(toInput(v));
    const found = parsed.success ? {} : applicationFieldErrors(parsed.error);
    const cvError = !cvRequired && !file ? null : checkCvBasics(file);
    if (cvError) found.cv = cvError;
    const out = localize(found);
    if (countries) {
      if (!v.country) out.country = t.countryError;
      if (out.location) out.location = t.cityError;
    }
    return out;
  };

  const update = <K extends keyof Values>(key: K, value: Values[K]) => {
    const next = { ...values, [key]: value };
    setValues(next);
    if (touched[key as ApplicationField]) setErrors(validate(next, cv));
  };

  const blur = (key: ApplicationField) => {
    setTouched((t) => ({ ...t, [key]: true }));
    setErrors(validate(values, cv));
  };

  const chooseFile = (file: File | null) => {
    setCv(file);
    setTouched((t) => ({ ...t, cv: true }));
    setErrors(validate(values, file));
  };

  const errorFor = (key: ApplicationField) => (touched[key] ? errors[key] : undefined);

  const onDrop = (e: DragEvent<HTMLDivElement>) => {
    e.preventDefault();
    setDragging(false);
    const file = e.dataTransfer.files?.[0];
    if (file) chooseFile(file);
  };

  async function onSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (status.kind === "submitting") return;

    const found = validate(values, cv);
    setTouched(Object.fromEntries([...Object.keys(EMPTY), "cv"].map((k) => [k, true])));
    setErrors(found);
    if (Object.keys(found).length > 0) {
      // Focus the first problem in the order the fields appear on the page.
      const fields = Array.from(formRef.current?.elements ?? []) as HTMLInputElement[];
      fields.find((el) => el.name in found)?.focus();
      return;
    }

    const body = new FormData();
    const input = toInput(values);
    for (const [k, v] of Object.entries(input)) if (v !== undefined) body.append(k, String(v));
    body.append("website", values.website);
    if (cv) body.append("cv", cv);

    setStatus({ kind: "submitting" });
    try {
      const res = await fetch("/api/careers/apply", { method: "POST", body });
      const data = (await res.json().catch(() => ({}))) as {
        ok?: boolean;
        code?: string;
        message?: string;
        reference?: string | null;
        fields?: Partial<Record<ApplicationField, string>>;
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
      setStatus({
        kind: "error",
        message: locale === "en" ? (data.message ?? t.genericError) : t.genericError,
        notConfigured: data.code === "not_configured",
      });
    } catch {
      setStatus({ kind: "error", message: t.offline });
    }
  }

  if (status.kind === "success") {
    return (
      <div ref={resultRef} tabIndex={-1} role="status" className="blueprint-detail rounded-[var(--radius-lg)] border border-line bg-surface-raised p-8 outline-none sm:p-10">
        <span className="grid size-12 place-items-center rounded-full bg-navy-900 text-cyan-400">
          <Check size={22} aria-hidden="true" />
        </span>
        <h3 className="type-display-md mt-6">{t.received}</h3>
        <p className="mt-4 text-fg-muted">
          {t.thanks(values.fullName.split(" ")[0] ?? "")} <strong className="text-fg">{roleTitle}</strong> {t.sentTo}
          {status.reference ? <> {t.withRef} <strong className="text-fg" dir="ltr">{status.reference}</strong></> : null}.
        </p>
        <p className="mt-3 text-fg-muted">{t.readNote}</p>
        <Link href="/careers#roles" className="link-signal mt-8">
          {t.otherRoles}
        </Link>
      </div>
    );
  }

  const submitting = status.kind === "submitting";
  const cvError = errorFor("cv");

  return (
    <form ref={formRef} onSubmit={onSubmit} noValidate className="grid gap-10">
      <p className="text-sm text-fg-subtle">
        {t.applyingFor} <strong className="text-fg">{roleTitle}</strong>. {t.requiredNote[0]} <span aria-hidden="true">*</span>
        <span className="sr-only">{t.requiredSr}</span> {t.requiredNote[1]}
      </p>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{t.details}</legend>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field id="fullName" label={t.fullName} required error={errorFor("fullName")}>
            {(a) => <TextInput {...a} name="fullName" autoComplete="name" value={values.fullName} onChange={(e) => update("fullName", e.target.value)} onBlur={() => blur("fullName")} />}
          </Field>
          <Field id="email" label={t.email} required error={errorFor("email")}>
            {(a) => (
              <TextInput {...a} dir="ltr" name="email" type="email" inputMode="email" autoComplete="email" spellCheck={false} value={values.email} onChange={(e) => update("email", e.target.value)} onBlur={() => blur("email")} />
            )}
          </Field>
          <Field id="phone" label={t.phone} required error={errorFor("phone")} hint={t.phoneHint}>
            {(a) => <TextInput {...a} dir="ltr" name="phone" type="tel" autoComplete="tel" value={values.phone} onChange={(e) => update("phone", e.target.value)} onBlur={() => blur("phone")} />}
          </Field>
          {countries ? (
            <Field id="country" label={t.country} required error={errorFor("country")}>
              {(a) => (
                <Select {...a} name="country" value={values.country} onChange={(e) => update("country", e.target.value)} onBlur={() => blur("country")}>
                  <option value="" disabled>
                    {t.chooseCountry}
                  </option>
                  {countries.map((c) => (
                    <option key={c.code} value={c.code}>
                      {c.name}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
          ) : null}
          <Field id="location" label={countries ? t.city : t.location} required error={errorFor("location")}>
            {(a) => (
              <TextInput {...a} name="location" autoComplete="address-level2" placeholder={countries ? undefined : t.locationPlaceholder} value={values.location} onChange={(e) => update("location", e.target.value)} onBlur={() => blur("location")} />
            )}
          </Field>
        </div>
      </fieldset>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{t.experience}</legend>

        {hideCv ? null : (
        <div className="grid gap-2">
          <span className="font-medium" id="cv-label">
            {t.cv} {cvRequired ? <span aria-hidden="true">*</span> : <span className="font-normal text-fg-subtle">{t.optional}</span>}
          </span>
          <div
            className="dropzone relative rounded-[var(--radius-md)] bg-paper p-5"
            data-dragging={dragging}
            data-invalid={Boolean(cvError)}
            onDragOver={(e) => {
              e.preventDefault();
              setDragging(true);
            }}
            onDragLeave={() => setDragging(false)}
            onDrop={onDrop}
          >
            <input
              ref={fileRef}
              id="cv"
              name="cv"
              type="file"
              accept={CV_ACCEPT}
              aria-labelledby="cv-label"
              aria-describedby={cvError ? "cv-error cv-hint" : "cv-hint"}
              aria-invalid={Boolean(cvError)}
              className="absolute inset-0 cursor-pointer opacity-0"
              onChange={(e) => chooseFile(e.target.files?.[0] ?? null)}
            />
            {cv ? (
              <div className="flex items-center gap-4">
                <span className="grid size-11 flex-none place-items-center rounded-[var(--radius-md)] bg-navy-900 text-cyan-400">
                  <FileText size={20} aria-hidden="true" />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-semibold">{cv.name}</span>
                  <span className="block text-sm text-fg-subtle">{formatSize(cv.size)}</span>
                  <span id="cv-hint" className="sr-only">
                    PDF, DOC or DOCX, up to 4 MB
                  </span>
                </span>
                <button
                  type="button"
                  className="relative z-10 grid size-9 place-items-center rounded-full border border-line-strong text-fg-muted hover:text-fg"
                  aria-label={t.remove}
                  onClick={() => {
                    chooseFile(null);
                    if (fileRef.current) fileRef.current.value = "";
                  }}
                >
                  <X size={16} aria-hidden="true" />
                </button>
              </div>
            ) : (
              <div className="pointer-events-none flex items-center gap-4">
                <span className="grid size-11 flex-none place-items-center rounded-[var(--radius-md)] border border-line-strong text-fg-muted">
                  <Upload size={20} aria-hidden="true" />
                </span>
                <span>
                  <span className="block font-semibold">{t.drop}</span>
                  <span id="cv-hint" className="block text-sm text-fg-subtle">
                    {t.cvHint}
                  </span>
                </span>
              </div>
            )}
          </div>
          {cvError && (
            <p id="cv-error" className="field-error">
              <AlertCircle size={15} aria-hidden="true" />
              {cvError}
            </p>
          )}
        </div>
        )}

        <div className="grid gap-5 sm:grid-cols-2">
          <Field id="languages" label={t.languages} required error={errorFor("languages")} hint={t.languagesHint}>
            {(a) => <TextInput {...a} name="languages" value={values.languages} onChange={(e) => update("languages", e.target.value)} onBlur={() => blur("languages")} />}
          </Field>
          <Field id="availability" label={t.start} required error={errorFor("availability")}>
            {(a) => (
              <Select {...a} name="availability" value={values.availability} onChange={(e) => update("availability", e.target.value)} onBlur={() => blur("availability")}>
                <option value="" disabled>
                  {t.choose}
                </option>
                {availabilityOptions.map((o) => (
                  <option key={o.value} value={o.value}>
                    {t.availability[o.value] ?? o.label}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        </div>

        {hideCv ? null : (
        <Field id="profileUrl" label={t.profile} optional optionalText={t.optional} error={errorFor("profileUrl")}>
          {(a) => (
            <TextInput {...a} dir="ltr" name="profileUrl" type="url" inputMode="url" placeholder="https://" value={values.profileUrl} onChange={(e) => update("profileUrl", e.target.value)} onBlur={() => blur("profileUrl")} />
          )}
        </Field>
        )}

        <Field
          id="message"
          label={t.message}
          required={messageRequired}
          optional={!messageRequired}
          optionalText={t.optional}
          error={errorFor("message")}
          hint={t.messageHint}
          counter={`${values.message.trim().length} / 3000`}
        >
          {(a) => <TextArea {...a} name="message" rows={6} maxLength={3000} value={values.message} onChange={(e) => update("message", e.target.value)} onBlur={() => blur("message")} />}
        </Field>
      </fieldset>

      <div aria-hidden="true" className="absolute start-[-10000px] top-auto h-px w-px overflow-hidden">
        <label htmlFor="app-website">Website</label>
        <input id="app-website" name="website" type="text" tabIndex={-1} autoComplete="off" value={values.website} onChange={(e) => update("website", e.target.value)} />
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
            {t.consent[0]}{" "}
            <Link href="/privacy#candidates" className="font-medium text-fg underline underline-offset-4">
              {t.consent[1]}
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

      {status.kind === "error" && (
        <div ref={resultRef} tabIndex={-1} role="alert" className="rounded-[var(--radius-md)] border border-[color:var(--danger)] bg-[color-mix(in_oklab,var(--danger)_7%,transparent)] p-5 outline-none">
          <p className="flex items-start gap-2 font-semibold">
            <AlertCircle size={18} className="mt-0.5 flex-none text-[color:var(--danger)]" aria-hidden="true" />
            {status.message}
          </p>
          {status.notConfigured && (
            <p className="mt-2 ps-[26px] text-fg-muted">
              {contactEmail ? (
                <>
                  {t.emailInstead[0]}{" "}
                  <a className="font-medium text-fg underline underline-offset-4" href={`mailto:${contactEmail}?subject=${encodeURIComponent(`Application: ${roleTitle}`)}`}>
                    {contactEmail}
                  </a>{" "}
                  {t.emailInstead[1]}
                </>
              ) : (
                <>{t.keptInForm}</>
              )}
            </p>
          )}
        </div>
      )}

      <div className="flex flex-wrap items-center gap-5">
        <button type="submit" className="btn btn-primary min-w-52" disabled={submitting} aria-disabled={submitting}>
          {submitting ? (
            <>
              <LoaderCircle size={18} className="animate-spin" aria-hidden="true" />
              {t.sending}
            </>
          ) : (
            t.send
          )}
        </button>
        <p className="text-sm text-fg-subtle">{t.usedFor}</p>
      </div>
    </form>
  );
}

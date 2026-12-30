"use client";

import { useSearchParams } from "next/navigation";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { AlertCircle, Check, Copy, LoaderCircle } from "lucide-react";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import type { Challenge } from "@/content/pages";
import { fmt } from "@/i18n/config";
import { useLocale, useUi } from "@/i18n/LocaleProvider";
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

export function ContactForm({ contactEmail, challenges }: { contactEmail: string; challenges: Challenge[] }) {
  const params = useSearchParams();
  const locale = useLocale();
  const ui = useUi();
  const t = ui.contact;
  /** Option labels in the page language (values stay the same in every language). */
  const optionLabel = (map: Record<string, string>, o: { value: string; label: string }) => map[o.value] ?? o.label;
  /** Replaces the validator's English messages with this language's, field by field. */
  const localize = (found: Partial<Record<ContactField, string>>) => {
    if (!t.fieldErrors) return found;
    const out: Partial<Record<ContactField, string>> = {};
    for (const k of Object.keys(found) as ContactField[]) out[k] = t.fieldErrors[k] ?? found[k];
    return out;
  };
  const [values, setValues] = useState<Values>(() => {
    const service = params.get("service") ?? "";
    const challenge = challenges.find((c) => c.id === params.get("challenge"));
    return {
      ...EMPTY,
      service: serviceOptions.some((o) => o.value === service) ? service : "",
      teamSize: teamSizeOptions.some((o) => o.value === params.get("team")) ? (params.get("team") as string) : EMPTY.teamSize,
      requirements: (challenge ? `${fmt(t.mainChallenge, { label: challenge.label })}\n\n` : "") + teamBrief(params, ui.team.options, ui.team.briefPrefix),
    };
  });
  const [errors, setErrors] = useState<Partial<Record<ContactField, string>>>({});
  const [touched, setTouched] = useState<Partial<Record<ContactField, boolean>>>({});
  const [status, setStatus] = useState<Status>({ kind: "idle" });
  const [copied, setCopied] = useState(false);
  const [startedAt] = useState(() => Date.now());
  /** The optional questions start open only when "Build your team" already answered one. */
  const [moreOpen] = useState(values.teamSize !== EMPTY.teamSize);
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
        setStatus({ kind: "not_configured", message: locale === "en" ? (data.message ?? t.notConnected) : t.notConnected });
        return;
      }
      setStatus({ kind: "error", message: locale === "en" ? (data.message ?? t.genericError) : t.genericError });
    } catch {
      setStatus({ kind: "error", message: t.offline });
    }
  }

  const summaryText = () => {
    const label = (map: Record<string, string>, v: string) => map[v] ?? "—";
    const s = t.summary;
    const o = t.options;
    return [
      `${s.name}: ${values.name}`,
      `${s.email}: ${values.email}`,
      `${s.company}: ${values.company}`,
      `${s.service}: ${label(o.services, values.service)}`,
      `${s.teamSize}: ${label(o.teamSizes, values.teamSize)}`,
      `${s.timeline}: ${label(o.timelines, values.timeline)}`,
      `${s.contact}: ${label(o.methods, values.contactMethod)}${values.phone ? ` (${values.phone})` : ""}`,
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
        <h2 className="type-display-md mt-6">{t.received}</h2>
        <p className="mt-4 text-fg-muted">
          {fmt(t.thanks, { name: values.name.split(" ")[0] ?? "" })}
          {status.reference ? (
            <>
              {" "}
              {t.withRef}{" "}
              <strong className="text-fg" dir="ltr">
                {status.reference}
              </strong>
            </>
          ) : null}
          .
        </p>
        <ol className="mt-8 grid gap-4 border-t border-line pt-6">
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">1.</span>
            <span className="text-fg-muted">{t.next[0]}</span>
          </li>
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">2.</span>
            <span className="text-fg-muted">
              {fmt(t.next[1]!, {
                method: locale === "en" ? (t.options.methods[values.contactMethod] ?? "").toLowerCase() : (t.options.methods[values.contactMethod] ?? ""),
              })}
            </span>
          </li>
          <li className="flex gap-3">
            <span className="font-semibold text-accent-text">3.</span>
            <span className="text-fg-muted">{t.next[2]}</span>
          </li>
        </ol>
        <Link href="/how-we-work" className="link-signal mt-8">
          {t.readHow}
        </Link>
      </div>
    );
  }

  const submitting = status.kind === "submitting";
  const personalEmailHint =
    values.email.includes("@") && isPersonalEmail(values.email) && !errorFor("email")
      ? t.personalEmail
      : undefined;

  return (
    <form ref={formRef} onSubmit={onSubmit} noValidate className="contact-form grid gap-10" aria-describedby="form-required-note">
      <p id="form-required-note" className="text-sm text-fg-subtle">
        {t.requiredNote[0]} <span aria-hidden="true">*</span>
        <span className="sr-only">{t.requiredSr}</span> {t.requiredNote[1]}
      </p>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{t.aboutYou}</legend>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field id="name" label={t.fullName} required error={errorFor("name")}>
            {(a) => (
              <TextInput {...a} name="name" autoComplete="name" value={values.name} onChange={(e) => update("name", e.target.value)} onBlur={() => blur("name")} />
            )}
          </Field>
          <Field id="company" label={t.company} required error={errorFor("company")}>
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
        <Field id="email" label={t.email} required error={errorFor("email")} hint={personalEmailHint}>
          {(a) => (
            <TextInput
              {...a}
              name="email"
              dir="ltr"
              type="email"
              inputMode="email"
              autoComplete="email"
              spellCheck={false}
              value={values.email}
              onChange={(e) => update("email", e.target.value)}
              onBlur={() => blur("email")}
            />
          )}
        </Field>
      </fieldset>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{t.aboutWork}</legend>
        <Field id="service" label={t.service} required error={errorFor("service")}>
          {(a) => (
            <Select {...a} name="service" value={values.service} onChange={(e) => update("service", e.target.value)} onBlur={() => blur("service")}>
              <option value="" disabled>
                {t.chooseService}
              </option>
              {serviceOptions.map((o) => (
                <option key={o.value} value={o.value}>
                  {optionLabel(t.options.services, o)}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <Field
          id="requirements"
          label={t.requirements}
          required
          error={errorFor("requirements")}
          hint={t.requirementsHint}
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
        <details className="form-more" open={moreOpen}>
          <summary>{t.moreDetails}</summary>
          <div className="mt-4 grid gap-5 sm:grid-cols-2">
            <Field id="teamSize" label={t.teamSize} optional optionalText={t.optional}>
              {(a) => (
                <Select {...a} name="teamSize" value={values.teamSize} onChange={(e) => update("teamSize", e.target.value)}>
                  <option value="">{t.selectIfKnown}</option>
                  {teamSizeOptions.map((o) => (
                    <option key={o.value} value={o.value}>
                      {optionLabel(t.options.teamSizes, o)}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
            <Field id="timeline" label={t.timeline} optional optionalText={t.optional}>
              {(a) => (
                <Select {...a} name="timeline" value={values.timeline} onChange={(e) => update("timeline", e.target.value)}>
                  <option value="">{t.selectIfKnown}</option>
                  {timelineOptions.map((o) => (
                    <option key={o.value} value={o.value}>
                      {optionLabel(t.options.timelines, o)}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
          </div>
        </details>
      </fieldset>

      <fieldset className="grid gap-5">
        <legend className="type-title mb-5">{t.reach}</legend>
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
                {optionLabel(t.options.methods, o)}
              </label>
            );
          })}
        </div>
        {values.contactMethod === "phone" && (
          <Field id="phone" label={t.phone} required error={errorFor("phone")} hint={t.phoneHint}>
            {(a) => (
              <TextInput
                {...a}
                name="phone"
                dir="ltr"
                type="tel"
                autoComplete="tel"
                value={values.phone}
                onChange={(e) => update("phone", e.target.value)}
                onBlur={() => blur("phone")}
              />
            )}
          </Field>
        )}
      </fieldset>

      {/* Honeypot — hidden from people and assistive tech; bots tend to fill it. */}
      <div aria-hidden="true" className="sr-only">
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
            {t.consent[0]}{" "}
            <Link href="/privacy" className="font-medium text-fg underline underline-offset-4">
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
                    {t.emailInstead[0]}{" "}
                    <a className="font-medium text-fg underline underline-offset-4" href={`mailto:${contactEmail}?subject=${encodeURIComponent(fmt(t.mailSubject, { company: values.company }))}&body=${encodeURIComponent(summaryText())}`}>
                      {contactEmail}
                    </a>
                    {t.emailInstead[1]}
                  </>
                ) : (
                  <>{t.keptInForm}</>
                )}
              </p>
              <button type="button" onClick={copySummary} className="btn btn-secondary btn-sm w-fit">
                {copied ? <Check size={16} aria-hidden="true" /> : <Copy size={16} aria-hidden="true" />}
                {copied ? t.copied : t.copy}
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
              {t.sending}
            </>
          ) : (
            t.send
          )}
        </button>
        <p className="text-sm text-fg-subtle">{t.usedOnly}</p>
      </div>
    </form>
  );
}

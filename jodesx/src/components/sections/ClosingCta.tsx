import { ButtonLink } from "@/components/ui/ButtonLink";
import { getUi, type Locale } from "@/i18n";

interface ClosingCtaProps {
  title: string;
  body: string;
  primary?: { label: string; href: string };
  secondary?: { label: string; href: string };
  locale?: Locale;
}

/** The final conversion block: one confident statement and a clear next step. */
export function ClosingCta({ title, body, primary, secondary, locale = "en" }: ClosingCtaProps) {
  primary ??= { label: getUi(locale).common.startInquiry, href: "/contact" };
  return (
    <section aria-labelledby="closing-title" className="closing surface-light">
      <div className="container-site grid items-end gap-x-10 gap-y-8 py-16 sm:py-20 lg:grid-cols-[1.6fr_1fr]">
        <div>
          <h2 id="closing-title" className="type-display-lg max-w-2xl">
            {title}
          </h2>
          <p className="mt-4 max-w-xl text-[1.125rem]">{body}</p>
        </div>
        <div className="flex flex-wrap gap-3 lg:justify-end">
          <ButtonLink href={primary.href}>{primary.label}</ButtonLink>
          {secondary && (
            <ButtonLink href={secondary.href} variant="secondary">
              {secondary.label}
            </ButtonLink>
          )}
        </div>
      </div>
    </section>
  );
}

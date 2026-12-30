import { LogoSymbol } from "@/components/brand/Logo";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { getContent } from "@/content/bundle";
import type { Locale } from "@/i18n";

export function NotFoundView({ locale }: { locale: Locale }) {
  const p = getContent(locale).copy.notFound;
  return (
    <section className="surface-dark relative grid min-h-[80vh] place-items-center overflow-hidden pt-[var(--header-h)]">
      <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
      <div className="container-site relative max-w-2xl text-center">
        <LogoSymbol size={56} className="mx-auto" />
        <h1 className="type-display-lg mt-8">{p.title}</h1>
        <p className="type-lead mx-auto mt-5 max-w-lg">{p.lead}</p>
        <div className="mt-9 flex flex-wrap justify-center gap-3">
          <ButtonLink href="/">{p.home}</ButtonLink>
          <ButtonLink href="/services" variant="secondary">
            {p.services}
          </ButtonLink>
        </div>
      </div>
    </section>
  );
}

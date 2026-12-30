import { ArrowRight } from "lucide-react";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import type { Service } from "@/content/types";
import { fmt, getUi, type Locale } from "@/i18n";
import { cn } from "@/lib/utils/cn";
import { ServiceGlyph } from "./ServiceGlyph";

/**
 * The services as one connected surface: hairline-divided panels rather than detached
 * cards. On phones each service is one short row. `compact` (home page) leaves out the
 * summary and the capability list, which the services page shows from tablet width up.
 */
export function ServiceGrid({ services, locale = "en", compact = false }: { services: Service[]; locale?: Locale; compact?: boolean }) {
  const ui = getUi(locale);
  return (
    <ul className={cn("grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line sm:grid-cols-2", compact && "lg:grid-cols-3")}>
      {services.map((s) => (
        <li key={s.slug} className="bg-surface-raised">
          <Link href={s.href} className={cn("service-panel group relative flex h-full items-center gap-4 p-5 sm:flex-col sm:items-stretch sm:gap-0", compact ? "sm:p-8" : "sm:p-9")}>
            <span aria-hidden="true" className="service-panel-line" />
            <ServiceGlyph slug={s.slug} size={44} className="flex-none" />
            <div className="min-w-0 flex-1 sm:mt-7">
              <h3 className="type-title sm:text-[1.4rem]">{s.name}</h3>
              <p className="mt-0.5 leading-relaxed text-fg-muted sm:mt-2">{s.tagline}</p>
              {!compact && (
                <>
                  <p className="mt-3 hidden max-w-md text-fg-muted sm:block">{s.summary}</p>
                  <ul className="mt-6 hidden flex-wrap gap-2 sm:flex" aria-label={fmt(ui.serviceGrid.includes, { name: s.name })}>
                    {s.capabilities.slice(0, 3).map((c) => (
                      <li key={c.title} className="rounded-[var(--radius-sm)] border border-line px-2.5 py-1 text-sm text-fg-muted">
                        {c.title}
                      </li>
                    ))}
                  </ul>
                </>
              )}
            </div>
            <ArrowRight size={20} aria-hidden="true" className="service-panel-arrow flex-none text-fg-subtle sm:absolute sm:end-8 sm:top-8 rtl:-scale-x-100" />
          </Link>
        </li>
      ))}
    </ul>
  );
}

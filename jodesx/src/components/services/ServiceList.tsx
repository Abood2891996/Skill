import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import type { Service } from "@/content/types";

/** The services as a plain index: name, what it means for you, and what it covers. Each row is one link. */
export function ServiceList({ services }: { services: Service[] }) {
  return (
    <ul className="border-t border-line-strong">
      {services.map((s) => (
        <li key={s.slug} className="border-b border-line">
          <Link href={s.href} className="service-row grid gap-x-10 gap-y-2 py-7 lg:-mx-6 lg:grid-cols-[1fr_1.35fr] lg:px-6 lg:py-8">
            <h3 className="service-row-name type-display-md">{s.name}</h3>
            <span>
              <span className="block text-[1.125rem] font-medium">{s.tagline}</span>
              <span className="mt-1.5 block max-w-[62ch] text-fg-muted">{s.summary}</span>
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

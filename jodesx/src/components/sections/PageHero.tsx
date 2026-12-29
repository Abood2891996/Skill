import type { ReactNode } from "react";
import { Breadcrumbs, type Crumb } from "@/components/ui/Breadcrumbs";
import { cn } from "@/lib/utils/cn";

interface PageHeroProps {
  title: string;
  lead: string;
  crumbs?: Crumb[];
  crumbLabel?: string;
  aside?: ReactNode;
  children?: ReactNode;
  className?: string;
}

/** Petrol introductory band for inner pages, with breadcrumb and optional visual. */
export function PageHero({ title, lead, crumbs, crumbLabel, aside, children, className }: PageHeroProps) {
  return (
    <section className={cn("surface-dark pt-[calc(var(--header-h)+2.5rem)] pb-16 sm:pb-20", className)}>
      <div className="container-site relative">
        {crumbs && <Breadcrumbs items={crumbs} label={crumbLabel} />}
        <div className={cn("mt-10 grid gap-12", Boolean(aside) && "lg:grid-cols-[1.25fr_1fr] lg:items-end")}>
          <div>
            <h1 className="type-display-xl max-w-4xl">{title}</h1>
            <p className="type-lead mt-7 max-w-2xl">{lead}</p>
            {children && <div className="mt-9 flex flex-wrap gap-3">{children}</div>}
          </div>
          {aside && <div className="relative">{aside}</div>}
        </div>
      </div>
    </section>
  );
}

import type { BlueprintService } from "@/components/interactive/OperationsBlueprint";
import type { SiteContent } from "@/content/bundle";
import { localizePath, type Locale } from "@/i18n/config";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

/** The small slice of each service that interactive (client) components need. */
export const serviceLinks = (c: SiteContent) => c.services.map(({ slug, name, href }) => ({ slug, name, href }));

export const blueprintServices = (c: SiteContent): BlueprintService[] =>
  c.services.map(({ slug, name, href, workflowIntro, workflow }) => ({ slug, name, href, workflowIntro, workflow }));

/** Breadcrumb structured data with each URL in the page's language. */
export const crumbsJsonLd = (locale: Locale, crumbs: { name: string; path: string }[]) =>
  breadcrumbJsonLd(crumbs.map((c) => ({ ...c, path: localizePath(locale, c.path) })));

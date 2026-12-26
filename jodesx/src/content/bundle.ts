import type { Locale } from "@/i18n/config";
import * as careers from "./careers";
import { copy } from "./copy";
import { examples } from "./examples";
import { footerNav, primaryNav } from "./navigation";
import * as pages from "./pages";
import { services } from "./services";
import type { Service, ServiceSlug } from "./types";
import * as why from "./why";
import { arContent } from "./ar";

/** Everything a page needs to render in one language. The Arabic bundle (./ar) has the same shape. */
export const enContent = {
  copy,
  examples,
  services,
  nav: { primary: primaryNav, footer: footerNav },
  home: pages.home,
  challenges: pages.challenges,
  engagementFlow: pages.engagementFlow as readonly { id: string; label: string; body: string }[],
  processSteps: pages.processSteps,
  qualityPhilosophy: pages.qualityPhilosophy,
  environments: pages.environments,
  engagementModels: pages.engagementModels,
  generalFaqs: pages.generalFaqs,
  about: pages.about,
  comparisonRows: pages.comparisonRows,
  whyHero: why.whyHero,
  coreReasons: why.coreReasons,
  moreReasons: why.moreReasons,
  inclusions: why.inclusions,
  commitments: why.commitments,
  careersHero: careers.careersHero,
  reasonsToJoin: careers.reasonsToJoin,
  whatWeLookFor: careers.whatWeLookFor,
  hiringSteps: careers.hiringSteps,
  careersFaqs: careers.careersFaqs,
};

export type SiteContent = typeof enContent;

export function getContent(locale: Locale): SiteContent {
  return locale === "ar" ? arContent : enContent;
}

export function findService(content: SiteContent, slug: ServiceSlug): Service {
  const service = content.services.find((s) => s.slug === slug);
  if (!service) throw new Error(`Unknown service: ${slug}`);
  return service;
}

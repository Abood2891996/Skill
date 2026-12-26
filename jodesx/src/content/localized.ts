import type { Locale } from "./i18n";
import type { Service, ServiceSlug } from "./types";
import { services } from "./services";
import { servicesAr } from "./ar/services";
import {
  about,
  challenges,
  comparisonRows,
  engagementFlow,
  engagementModels,
  environments,
  generalFaqs,
  home,
  processSteps,
  qualityPhilosophy,
} from "./pages";
import {
  aboutAr,
  challengesAr,
  comparisonRowsAr,
  engagementFlowAr,
  engagementModelsAr,
  environmentsAr,
  generalFaqsAr,
  homeAr,
  processStepsAr,
  qualityPhilosophyAr,
} from "./ar/pages";
import { commitments, coreReasons, inclusions, moreReasons, whyHero } from "./why";
import { commitmentsAr, coreReasonsAr, inclusionsAr, moreReasonsAr, whyHeroAr } from "./ar/why";
import { careersFaqs, careersHero, hiringSteps, reasonsToJoin, whatWeLookFor } from "./careers";
import { careersFaqsAr, careersHeroAr, hiringStepsAr, reasonsToJoinAr, whatWeLookForAr } from "./ar/careers";

/** All services in a language, in the same order. */
export function getServices(locale: Locale): Service[] {
  return locale === "ar" ? servicesAr : services;
}

export function getServiceIn(locale: Locale, slug: ServiceSlug): Service {
  const s = getServices(locale).find((x) => x.slug === slug);
  if (!s) throw new Error(`Unknown service: ${slug}`);
  return s;
}

const EN = {
  home,
  challenges,
  engagementFlow,
  processSteps,
  qualityPhilosophy,
  environments,
  engagementModels,
  generalFaqs,
  about,
  comparisonRows,
  whyHero,
  coreReasons,
  moreReasons,
  inclusions,
  commitments,
  careersHero,
  reasonsToJoin,
  whatWeLookFor,
  hiringSteps,
  careersFaqs,
};

const AR: typeof EN = {
  home: homeAr,
  challenges: challengesAr,
  engagementFlow: engagementFlowAr as unknown as typeof engagementFlow,
  processSteps: processStepsAr,
  qualityPhilosophy: qualityPhilosophyAr,
  environments: environmentsAr,
  engagementModels: engagementModelsAr,
  generalFaqs: generalFaqsAr,
  about: aboutAr,
  comparisonRows: comparisonRowsAr,
  whyHero: whyHeroAr,
  coreReasons: coreReasonsAr,
  moreReasons: moreReasonsAr,
  inclusions: inclusionsAr,
  commitments: commitmentsAr,
  careersHero: careersHeroAr,
  reasonsToJoin: reasonsToJoinAr,
  whatWeLookFor: whatWeLookForAr,
  hiringSteps: hiringStepsAr,
  careersFaqs: careersFaqsAr,
};

/** Page content for a language. */
export function getContent(locale: Locale): typeof EN {
  return locale === "ar" ? AR : EN;
}

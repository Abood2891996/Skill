import type { SiteContent } from "../bundle";
import type { NavLink } from "../navigation";
import * as careers from "./careers";
import { copy } from "./copy";
import { examples } from "./examples";
import * as pages from "./pages";
import { services } from "./services";
import * as why from "./why";

const serviceLinks: NavLink[] = services.map((s) => ({ label: s.name, href: s.href }));

/** محتوى الموقع العربي كاملًا، بالشكل نفسه الذي تتّخذه النسخة الإنجليزية (تتحقّق منه TypeScript). */
export const arContent: SiteContent = {
  copy,
  examples,
  services,
  nav: {
    primary: [
      { label: "لماذا JoDesx", href: "/why-jodesx" },
      { label: "كيف نعمل", href: "/how-we-work" },
      { label: "من نحن", href: "/about" },
      { label: "الوظائف", href: "/careers" },
      { label: "تواصل معنا", href: "/contact" },
    ],
    footer: [
      { title: "الخدمات", links: [{ label: "جميع الخدمات", href: "/services" }, ...serviceLinks] },
      {
        title: "الشركة",
        links: [
          { label: "لماذا JoDesx", href: "/why-jodesx" },
          { label: "كيف نعمل", href: "/how-we-work" },
          { label: "عن JoDesx", href: "/about" },
          { label: "الوظائف", href: "/careers" },
          { label: "أرسل استفسارك", href: "/contact" },
        ],
      },
      {
        title: "معلومات قانونية",
        links: [
          { label: "سياسة الخصوصية", href: "/privacy" },
          { label: "شروط الاستخدام", href: "/terms" },
        ],
      },
    ],
  },
  home: pages.home,
  challenges: pages.challenges,
  engagementFlow: pages.engagementFlow,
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

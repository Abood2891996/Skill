"use client";

import { ButtonLink } from "@/components/ui/ButtonLink";
import { LogoSymbol } from "@/components/brand/Logo";
import { lhref } from "@/content/i18n";
import { useLocale } from "@/hooks/useLocale";

const T = {
  en: {
    title: "This page isn\u2019t part of the workflow.",
    lead: "The address may have changed or never existed. These routes will get you back on track.",
    home: "Go to the homepage",
    services: "View services",
  },
  ar: {
    title: "هذه الصفحة ليست ضمن سير العمل.",
    lead: "ربما تغيّر العنوان أو لم يكن موجودًا أصلًا. هذه الروابط تعيدك إلى المسار الصحيح.",
    home: "الصفحة الرئيسية",
    services: "عرض الخدمات",
  },
};

export default function NotFound() {
  const locale = useLocale();
  const x = T[locale];
  return (
    <section className="surface-dark relative grid min-h-[80vh] place-items-center overflow-hidden pt-[var(--header-h)]">
      <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
      <div className="container-site relative max-w-2xl text-center">
        <LogoSymbol size={56} className="mx-auto" />
        <h1 className="type-display-lg mt-8">{x.title}</h1>
        <p className="type-lead mx-auto mt-5 max-w-lg">{x.lead}</p>
        <div className="mt-9 flex flex-wrap justify-center gap-3">
          <ButtonLink href={lhref(locale, "/")}>{x.home}</ButtonLink>
          <ButtonLink href={lhref(locale, "/services")} variant="secondary">
            {x.services}
          </ButtonLink>
        </div>
      </div>
    </section>
  );
}

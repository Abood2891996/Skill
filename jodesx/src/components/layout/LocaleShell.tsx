"use client";

import { useEffect, type ReactNode } from "react";
import { dirOf } from "@/content/i18n";
import { useLocale } from "@/hooks/useLocale";

/**
 * Wraps every page in its language: Arabic pages (under /ar) read right to
 * left with the Arabic typeface, and get the Arabic footer.
 */
export function LocaleShell({ children, footers }: { children: ReactNode; footers: { en: ReactNode; ar: ReactNode } }) {
  const locale = useLocale();
  useEffect(() => {
    document.documentElement.lang = locale;
  }, [locale]);
  return (
    <div lang={locale} dir={dirOf(locale)} className={locale === "ar" ? "lang-ar" : undefined}>
      {children}
      {footers[locale]}
    </div>
  );
}

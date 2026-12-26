"use client";

import { usePathname } from "next/navigation";
import { localeOf, type Locale } from "@/content/i18n";

/** The current page's language, read from its path. */
export function useLocale(): Locale {
  return localeOf(usePathname());
}

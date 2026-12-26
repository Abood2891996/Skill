"use client";

import { usePathname } from "next/navigation";
import { counterpartPath } from "@/i18n/config";
import { useUi } from "@/i18n/LocaleProvider";
import { cn } from "@/lib/utils/cn";

const KEY = "jodesx-lang";

/**
 * Switches between the English and Arabic version of the current page.
 * A plain link (not client navigation): each language has its own root layout.
 * The choice is remembered, so the Arabic job page does not redirect English readers.
 */
export function LanguageToggle({ className }: { className?: string }) {
  const pathname = usePathname() || "/";
  const { header } = useUi();
  const target = header.switchLang as "en" | "ar";
  return (
    <a
      href={counterpartPath(pathname, target)}
      hrefLang={target}
      lang={target}
      aria-label={header.switchAria}
      onClick={() => {
        try {
          localStorage.setItem(KEY, target);
        } catch {
          /* storage unavailable: the link still works */
        }
      }}
      className={cn("lang-toggle", className)}
    >
      {header.switchLabel}
    </a>
  );
}

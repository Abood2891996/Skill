import type { Locale } from "./config";
import { ar } from "./ui/ar";
import { en, type Ui } from "./ui/en";

export * from "./config";
export type { Ui };

const dictionaries: Record<Locale, Ui> = { en, ar };

/** Interface strings for a locale (server components). Client components use useUi(). */
export function getUi(locale: Locale): Ui {
  return dictionaries[locale];
}

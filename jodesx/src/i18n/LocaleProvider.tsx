"use client";

import { createContext, useContext, type ReactNode } from "react";
import type { Locale } from "./config";
import type { Ui } from "./ui/en";

const LocaleContext = createContext<{ locale: Locale; ui: Ui } | null>(null);

/** Makes the page language and its interface strings available to client components. */
export function LocaleProvider({ locale, ui, children }: { locale: Locale; ui: Ui; children: ReactNode }) {
  return <LocaleContext.Provider value={{ locale, ui }}>{children}</LocaleContext.Provider>;
}

function useLocaleContext() {
  const ctx = useContext(LocaleContext);
  if (!ctx) throw new Error("LocaleProvider is missing above this component.");
  return ctx;
}

export const useLocale = (): Locale => useLocaleContext().locale;
export const useUi = (): Ui => useLocaleContext().ui;

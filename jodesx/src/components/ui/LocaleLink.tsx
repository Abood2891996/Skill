"use client";

import Link from "next/link";
import type { ComponentProps } from "react";
import { localizePath } from "@/i18n/config";
import { useLocale } from "@/i18n/LocaleProvider";

type LocaleLinkProps = Omit<ComponentProps<typeof Link>, "href"> & { href: string };

/**
 * next/link that keeps the visitor in their language: on the Arabic site "/services"
 * becomes "/ar/services". External links, anchors and English-only pages are left as they are.
 */
export function LocaleLink({ href, ...props }: LocaleLinkProps) {
  const locale = useLocale();
  return <Link href={localizePath(locale, href)} {...props} />;
}

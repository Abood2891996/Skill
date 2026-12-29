"use client";

import { useEffect, useRef } from "react";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import { useUi } from "@/i18n/LocaleProvider";
import type { HeaderNav } from "./SiteHeader";

interface MobileMenuProps {
  open: boolean;
  onClose: () => void;
  pathname: string;
  nav: HeaderNav;
}

/**
 * Full-height mobile navigation. Traps focus while open, closes on Escape,
 * locks page scroll, and returns focus to the toggle on close.
 */
export function MobileMenu({ open, onClose, pathname, nav }: MobileMenuProps) {
  const { common, header } = useUi();
  const { primary: primaryNav, services } = nav;
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) return;
    const toggle = document.querySelector<HTMLButtonElement>('[aria-controls="mobile-menu"]');
    const root = ref.current;
    const focusables = () =>
      Array.from(root?.querySelectorAll<HTMLElement>("a[href], button:not([disabled])") ?? []);

    const prevOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    focusables()[0]?.focus();

    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        onClose();
        return;
      }
      if (e.key !== "Tab") return;
      // Cycle focus between the menu and its toggle button.
      const items = toggle ? [toggle, ...focusables()] : focusables();
      const first = items[0];
      const last = items[items.length - 1];
      if (!first || !last) return;
      if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey && document.activeElement === last) {
        e.preventDefault();
        first.focus();
      }
    };
    document.addEventListener("keydown", onKey);

    return () => {
      document.body.style.overflow = prevOverflow;
      document.removeEventListener("keydown", onKey);
      toggle?.focus();
    };
  }, [open, onClose]);

  return (
    <div
      id="mobile-menu"
      ref={ref}
      hidden={!open}
      className="mobile-menu surface-light surface-paper fixed inset-x-0 bottom-0 top-[var(--header-h)] z-40 overflow-y-auto lg:hidden"
    >
      <nav aria-label={header.mobileNav} className="container-site flex min-h-full flex-col py-8">
        <p className="mb-2 text-sm text-fg-muted">{common.services}</p>
        <ul className="grid">
          {services.map((s) => (
            <li key={s.slug}>
              <Link
                href={s.href}
                aria-current={pathname === s.href ? "page" : undefined}
                className="flex min-h-12 items-center text-[1.1rem] font-semibold aria-[current=page]:text-accent-text"
              >
                {s.name}
              </Link>
            </li>
          ))}
          <li>
            <Link href="/services" className="link-signal mt-2 text-sm">
              {header.compareAll}
            </Link>
          </li>
        </ul>

        <ul className="mt-6 grid border-t border-line pt-4">
          {primaryNav.map((item) => (
            <li key={item.href}>
              <Link
                href={item.href}
                aria-current={pathname === item.href ? "page" : undefined}
                className="flex min-h-12 items-center text-[1.1rem] font-semibold aria-[current=page]:text-accent-text"
              >
                {item.label}
              </Link>
            </li>
          ))}
        </ul>

        <div className="mt-auto pt-10">
          <Link href="/contact" className="btn btn-primary w-full">
            {common.startInquiry}
          </Link>
        </div>
      </nav>
    </div>
  );
}

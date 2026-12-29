"use client";

import { CommandMenuButton } from "@/components/ux/CommandMenu";
import { usePathname } from "next/navigation";
import { useCallback, useEffect, useId, useRef, useState, type PointerEvent } from "react";
import { ChevronDown, Menu, X } from "lucide-react";
import { Logo } from "@/components/brand/Logo";
import type { NavLink } from "@/content/navigation";
import type { ServiceSlug } from "@/content/types";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import { parsePath } from "@/i18n/config";
import { useUi } from "@/i18n/LocaleProvider";
import { LanguageToggle } from "./LanguageToggle";
import { useDismiss } from "@/hooks/useDismiss";
import { cn } from "@/lib/utils/cn";
import { MobileMenu } from "./MobileMenu";

/** What the header needs from the page content, kept small so it can be passed to the client. */
export interface HeaderNav {
  primary: NavLink[];
  services: { slug: ServiceSlug; name: string; href: string; summary: string }[];
}

function isActive(pathname: string, href: string) {
  return href === "/" ? pathname === "/" : pathname === href || pathname.startsWith(`${href}/`);
}

export function SiteHeader({ nav }: { nav: HeaderNav }) {
  const { common, header } = useUi();
  const fullPath = usePathname() || "/";
  /** Locale-free path, so "/ar/services" is matched against "/services". */
  const pathname = parsePath(fullPath).path;
  const { primary: primaryNav, services } = nav;
  const [hidden, setHidden] = useState(false);
  const [servicesOpen, setServicesOpen] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [prevPath, setPrevPath] = useState(fullPath);
  const servicesRef = useRef<HTMLDivElement>(null);
  const servicesButtonRef = useRef<HTMLButtonElement>(null);
  const hoverTimer = useRef<number | undefined>(undefined);
  /** Time the panel was last opened by mouse hover; a click shortly after must not close it. */
  const hoverOpenedAt = useRef(0);
  const panelId = useId();

  // Close menus on navigation (state adjustment during render, per React guidance).
  if (prevPath !== fullPath) {
    setPrevPath(fullPath);
    setServicesOpen(false);
    setMobileOpen(false);
  }

  // Hide on scroll down, on scroll up.
  useEffect(() => {
    let lastY = window.scrollY;
    let frame = 0;
    const onScroll = () => {
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(() => {
        const y = window.scrollY;
        // Small deltas (inertia, rounding) leave the current state unchanged.
        if (y <= 480 || y < lastY - 4) setHidden(false);
        else if (y > lastY + 4) setHidden(true);
        lastY = y;
      });
    };
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => {
      cancelAnimationFrame(frame);
      window.removeEventListener("scroll", onScroll);
    };
  }, []);

  const closeServices = useCallback((reason: "escape" | "outside") => {
    setServicesOpen(false);
    if (reason === "escape") servicesButtonRef.current?.focus();
  }, []);
  useDismiss(servicesRef, servicesOpen, closeServices);

  // Pointer-hover opening for mouse users; touch and keyboard use the button.
  const onPointerEnter = (e: PointerEvent) => {
    if (e.pointerType !== "mouse") return;
    window.clearTimeout(hoverTimer.current);
    if (!servicesOpen) hoverOpenedAt.current = Date.now();
    setServicesOpen(true);
  };
  const onPointerLeave = (e: PointerEvent) => {
    if (e.pointerType !== "mouse") return;
    hoverTimer.current = window.setTimeout(() => setServicesOpen(false), 180);
  };

  const closeMobile = useCallback(() => setMobileOpen(false), [setMobileOpen]);
  const servicesActive = isActive(pathname, "/services");

  return (
    <>
    <header
      className={cn(
        "site-header surface-light surface-paper fixed inset-x-0 top-0 z-50 transition-transform duration-300 ease-signal",
        hidden && !servicesOpen && !mobileOpen ? "-translate-y-full" : "translate-y-0",
      )}
      onFocusCapture={() => setHidden(false)}
    >
      <a href="#main" className="sr-only-focusable btn btn-primary btn-sm absolute start-4 top-3 z-10">
        {common.skipToContent}
      </a>
      <div className="container-site flex h-[var(--header-h)] items-center justify-between gap-6">
        <Link href="/" className="-m-2 rounded-md p-2" aria-label={common.homeAria}>
          <Logo tone="light" height={26} decorative />
        </Link>

        <nav aria-label={header.mainNav} className="hidden items-center gap-1 lg:flex">
          <div ref={servicesRef} className="relative" onPointerEnter={onPointerEnter} onPointerLeave={onPointerLeave}>
            <button
              ref={servicesButtonRef}
              type="button"
              className={cn("nav-link", servicesActive && "is-active")}
              aria-expanded={servicesOpen}
              aria-controls={panelId}
              onClick={() => {
                // Mouse users who hovered open the panel expect their click to keep it open.
                if (servicesOpen && Date.now() - hoverOpenedAt.current < 800) {
                  hoverOpenedAt.current = 0;
                  return;
                }
                setServicesOpen((o) => !o);
              }}
            >
              {common.services}
              <ChevronDown
                size={16}
                aria-hidden="true"
                className={cn("transition-transform duration-200", servicesOpen && "rotate-180")}
              />
            </button>

            <div
              id={panelId}
              hidden={!servicesOpen}
              className="services-panel absolute -start-4 top-full w-[min(44rem,calc(100vw-2rem))] pt-3"
            >
              <div className="rounded-[var(--radius-lg)] border border-line bg-paper p-3 shadow-[0_24px_48px_-24px_rgb(6_38_44/0.35)]">
                <ul className="grid grid-cols-2">
                  {services.map((s) => (
                    <li key={s.slug}>
                      <Link
                        href={s.href}
                        aria-current={pathname === s.href ? "page" : undefined}
                        className="block h-full rounded-[var(--radius-md)] p-4 transition-colors duration-150 hover:bg-soft-white aria-[current=page]:bg-soft-white"
                      >
                        <span className="block font-semibold text-fg">{s.name}</span>
                        <span className="mt-1 block text-sm leading-snug text-fg-muted">{s.summary}</span>
                      </Link>
                    </li>
                  ))}
                </ul>
                <div className="mt-2 flex flex-wrap items-center justify-between gap-3 border-t border-line px-4 pb-2 pt-4 text-sm">
                  <span className="text-fg-muted">{header.notSure}</span>
                  <Link href="/services" className="link-signal text-sm">
                    {header.compareAll}
                  </Link>
                </div>
              </div>
            </div>
          </div>

          {primaryNav.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              className={cn("nav-link", isActive(pathname, item.href) && "is-active")}
              aria-current={isActive(pathname, item.href) ? "page" : undefined}
            >
              {item.label}
            </Link>
          ))}
        </nav>

        <div className="flex items-center gap-1 sm:gap-2">
          <LanguageToggle />
          <CommandMenuButton />
          <Link href="/contact" className="btn btn-primary btn-sm ms-2 hidden sm:inline-flex">
            {common.startInquiry}
          </Link>
          <button
            type="button"
            className="grid size-11 place-items-center rounded-[var(--radius-md)] text-fg lg:hidden"
            aria-expanded={mobileOpen}
            aria-controls="mobile-menu"
            aria-label={mobileOpen ? header.closeMenu : header.openMenu}
            onClick={() => setMobileOpen((o) => !o)}
          >
            {mobileOpen ? <X size={20} aria-hidden="true" /> : <Menu size={20} aria-hidden="true" />}
          </button>
        </div>
      </div>

    </header>
    {/* Rendered outside <header>: the header's translate would otherwise become the
        containing block for this fixed-position panel. */}
    <MobileMenu open={mobileOpen} onClose={closeMobile} pathname={pathname} nav={nav} />
    </>
  );
}

"use client";

import { useRouter } from "next/navigation";
import { useCallback, useEffect, useId, useMemo, useRef, useState } from "react";
import { ArrowRight, Search } from "lucide-react";
import { generalFaqs } from "@/content/pages";
import { services } from "@/content/services";
import { site } from "@/content/site";

interface Item {
  group: string;
  label: string;
  hint?: string;
  href: string;
  keywords?: string;
}

const ITEMS: Item[] = [
  { group: "Actions", label: "Start an inquiry", hint: "Tell us about the work", href: "/contact", keywords: "contact quote proposal price email" },
  { group: "Actions", label: "Build your team", hint: "Shape a team outline", href: "/#build-your-team", keywords: "team size configure" },
  { group: "Actions", label: "See open roles", hint: "Careers at JoDesx", href: "/careers#roles", keywords: "jobs hiring work apply" },
  ...services.map((s) => ({ group: "Services", label: s.name, hint: s.tagline, href: s.href, keywords: s.summary })),
  { group: "Pages", label: "All services", href: "/services" },
  { group: "Pages", label: "Why JoDesx", href: "/why-jodesx" },
  { group: "Pages", label: "How we work", href: "/how-we-work", keywords: "process steps" },
  { group: "Pages", label: "About", href: "/about", keywords: "company jordan" },
  { group: "Pages", label: "Careers", href: "/careers" },
  { group: "Pages", label: "Privacy policy", href: "/privacy" },
  { group: "Pages", label: "Terms of use", href: "/terms" },
  ...generalFaqs.map((f) => ({ group: "Questions", label: f.question, href: "/#faq", keywords: f.answer })),
];

/** Quick navigation, opened with ⌘K / Ctrl+K or the header search button. */
export function CommandMenu() {
  const router = useRouter();
  const dialogRef = useRef<HTMLDialogElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const [query, setQuery] = useState("");
  const [active, setActive] = useState(0);
  const listId = useId();

  const results = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return ITEMS.filter((i) => i.group !== "Questions");
    const words = q.split(/\s+/);
    return ITEMS.filter((i) => {
      const hay = `${i.label} ${i.hint ?? ""} ${i.keywords ?? ""}`.toLowerCase();
      return words.every((w) => hay.includes(w));
    }).slice(0, 12);
  }, [query]);

  const open = useCallback(() => {
    const d = dialogRef.current;
    if (!d || d.open) return;
    setQuery("");
    setActive(0);
    d.showModal();
    requestAnimationFrame(() => inputRef.current?.focus());
  }, []);
  const close = useCallback(() => dialogRef.current?.close(), []);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        if (dialogRef.current?.open) close();
        else open();
      }
    };
    const onOpen = () => open();
    window.addEventListener("keydown", onKey);
    window.addEventListener("jodesx:command-menu", onOpen);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("jodesx:command-menu", onOpen);
    };
  }, [open, close]);

  const go = (item: Item | undefined) => {
    if (!item) return;
    close();
    router.push(item.href);
  };

  const onInputKey = (e: React.KeyboardEvent) => {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      setActive((a) => Math.min(a + 1, results.length - 1));
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      setActive((a) => Math.max(a - 1, 0));
    } else if (e.key === "Enter") {
      e.preventDefault();
      go(results[active]);
    }
  };

  useEffect(() => {
    document.getElementById(`${listId}-${active}`)?.scrollIntoView({ block: "nearest" });
  }, [active, listId]);

  let lastGroup = "";
  return (
    <dialog
      ref={dialogRef}
      className="command-menu"
      aria-label="Search JoDesx"
      onClick={(e) => {
        if (e.target === dialogRef.current) close();
      }}
    >
      <div className="command-menu__panel surface-dark">
        <div className="flex items-center gap-3 border-b border-line px-5">
          <Search size={18} aria-hidden="true" className="flex-none text-fg-subtle" />
          <input
            ref={inputRef}
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setActive(0);
            }}
            onKeyDown={onInputKey}
            placeholder="Search services, pages and questions…"
            className="h-14 w-full bg-transparent text-base text-fg outline-none placeholder:text-fg-subtle"
            role="combobox"
            aria-expanded="true"
            aria-controls={listId}
            aria-activedescendant={results.length ? `${listId}-${active}` : undefined}
            aria-autocomplete="list"
          />
          <kbd className="command-menu__kbd">Esc</kbd>
        </div>
        <ul id={listId} role="listbox" aria-label="Results" className="max-h-[60vh] overflow-y-auto p-2">
          {results.length === 0 ? (
            <li className="px-4 py-8 text-center text-sm text-fg-muted" role="option" aria-selected="false" aria-disabled="true">
              No results. Try “support”, “Arabic” or “jobs”, or email {site.contactEmail || "us"}.
            </li>
          ) : (
            results.map((item, i) => {
              const header = item.group !== lastGroup ? item.group : null;
              lastGroup = item.group;
              return (
                <li key={`${item.group}-${item.label}`} role="presentation">
                  {header ? <p className="px-3 pt-3 pb-1 text-xs font-semibold uppercase tracking-wider text-fg-subtle">{header}</p> : null}
                  <div
                    id={`${listId}-${i}`}
                    role="option"
                    aria-selected={i === active}
                    className="command-menu__item"
                    onMouseMove={() => setActive(i)}
                    onClick={() => go(item)}
                  >
                    <span className="min-w-0">
                      <span className="block truncate font-medium text-fg">{item.label}</span>
                      {item.hint ? <span className="block truncate text-sm text-fg-subtle">{item.hint}</span> : null}
                    </span>
                    <ArrowRight size={16} aria-hidden="true" className="flex-none text-fg-subtle" />
                  </div>
                </li>
              );
            })
          )}
        </ul>
        <p className="flex items-center gap-4 border-t border-line px-5 py-3 text-xs text-fg-subtle">
          <span><kbd className="command-menu__kbd">↑</kbd> <kbd className="command-menu__kbd">↓</kbd> to move</span>
          <span><kbd className="command-menu__kbd">Enter</kbd> to open</span>
        </p>
      </div>
    </dialog>
  );
}

/** Header button that opens the command menu. */
export function CommandMenuButton() {
  const [mac, setMac] = useState(true);
  useEffect(() => {
    const t = window.setTimeout(() => setMac(/Mac|iPhone|iPad/i.test(navigator.platform || navigator.userAgent)), 0);
    return () => window.clearTimeout(t);
  }, []);
  return (
    <button
      type="button"
      onClick={() => window.dispatchEvent(new Event("jodesx:command-menu"))}
      className="command-menu__trigger hidden md:inline-flex"
      aria-keyshortcuts="Control+K Meta+K"
    >
      <Search size={16} aria-hidden="true" />
      <span>Search</span>
      <kbd aria-hidden="true" className="command-menu__kbd">{mac ? "⌘K" : "Ctrl K"}</kbd>
    </button>
  );
}

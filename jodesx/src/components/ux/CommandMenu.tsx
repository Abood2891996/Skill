"use client";

import { useRouter } from "next/navigation";
import { useCallback, useEffect, useId, useMemo, useRef, useState } from "react";
import { ArrowRight, Search } from "lucide-react";
import { site } from "@/content/site";
import type { Faq } from "@/content/types";
import { fmt, localizePath } from "@/i18n/config";
import { useLocale, useUi } from "@/i18n/LocaleProvider";

interface Item {
  group: string;
  label: string;
  hint?: string;
  href: string;
  keywords?: string;
}

/** What the search needs from the page content (passed from the layout). */
export interface CommandData {
  services: { name: string; tagline: string; summary: string; href: string }[];
  faqs: Faq[];
}

/** Quick navigation, opened with ⌘K / Ctrl+K or the header search button. */
export function CommandMenu({ data }: { data: CommandData }) {
  const router = useRouter();
  const locale = useLocale();
  const { command } = useUi();
  const QUESTIONS = command.groups.questions;
  const ITEMS: Item[] = useMemo(
    () => [
      ...command.actions.map((a) => ({ group: command.groups.actions, ...a })),
      ...data.services.map((s) => ({ group: command.groups.services, label: s.name, hint: s.tagline, href: s.href, keywords: s.summary })),
      ...command.pages.map((p) => ({ group: command.groups.pages, ...p })),
      ...data.faqs.map((f) => ({ group: QUESTIONS, label: f.question, href: "/#faq", keywords: f.answer })),
    ],
    [command, data, QUESTIONS],
  );
  const dialogRef = useRef<HTMLDialogElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const [query, setQuery] = useState("");
  const [active, setActive] = useState(0);
  const listId = useId();

  const results = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return ITEMS.filter((i) => i.group !== QUESTIONS);
    const words = q.split(/\s+/);
    return ITEMS.filter((i) => {
      const hay = `${i.label} ${i.hint ?? ""} ${i.keywords ?? ""}`.toLowerCase();
      return words.every((w) => hay.includes(w));
    }).slice(0, 12);
  }, [query, ITEMS, QUESTIONS]);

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

  const go = useCallback(
    (item: Item | undefined) => {
      if (!item) return;
      dialogRef.current?.close();
      router.push(localizePath(locale, item.href));
    },
    [router, locale],
  );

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
      aria-label={command.dialog}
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
            placeholder={command.placeholder}
            className="h-14 w-full bg-transparent text-base text-fg outline-none placeholder:text-fg-subtle"
            role="combobox"
            aria-expanded="true"
            aria-controls={listId}
            aria-activedescendant={results.length ? `${listId}-${active}` : undefined}
            aria-autocomplete="list"
          />
          <kbd className="command-menu__kbd">Esc</kbd>
        </div>
        <ul id={listId} role="listbox" aria-label={command.results} className="max-h-[60vh] overflow-y-auto p-2">
          {results.length === 0 ? (
            <li className="px-4 py-8 text-center text-sm text-fg-muted" role="option" aria-selected="false" aria-disabled="true">
              {fmt(command.noResults, { email: site.contactEmail })}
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
                    // Event handler only; the dialog ref is read on click, never during render.
                    // eslint-disable-next-line react-hooks/refs
                    onClick={() => go(item)}
                  >
                    <span className="min-w-0">
                      <span className="block truncate font-medium text-fg">{item.label}</span>
                      {item.hint ? <span className="block truncate text-sm text-fg-subtle">{item.hint}</span> : null}
                    </span>
                    <ArrowRight size={16} aria-hidden="true" className="flex-none text-fg-subtle rtl:-scale-x-100" />
                  </div>
                </li>
              );
            })
          )}
        </ul>
        <p className="flex items-center gap-4 border-t border-line px-5 py-3 text-xs text-fg-subtle">
          <span><kbd className="command-menu__kbd">↑</kbd> <kbd className="command-menu__kbd">↓</kbd> {command.move}</span>
          <span><kbd className="command-menu__kbd">Enter</kbd> {command.open}</span>
        </p>
      </div>
    </dialog>
  );
}

/** Header button that opens the command menu. */
export function CommandMenuButton() {
  const { header } = useUi();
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
      <span>{header.search}</span>
      <kbd aria-hidden="true" className="command-menu__kbd">{mac ? "⌘K" : "Ctrl K"}</kbd>
    </button>
  );
}

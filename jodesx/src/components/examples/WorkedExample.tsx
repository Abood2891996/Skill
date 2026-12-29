"use client";

import { useId, useRef, useState, type KeyboardEvent } from "react";
import type { ExampleText, WorkedExample as Example } from "@/content/examples";
import { useLocale, useUi } from "@/i18n/LocaleProvider";
import { cn } from "@/lib/utils/cn";

/**
 * The site's signature: one piece of work, from what arrives to what the reviewer marks.
 * Every panel is in the page at once (only one is shown), so nothing depends on motion.
 */
export function WorkedExample({ examples, initial, className }: { examples: Example[]; initial?: Example["slug"]; className?: string }) {
  const { example: t } = useUi();
  const rtl = useLocale() === "ar";
  const uid = useId();
  const [active, setActive] = useState(() => Math.max(0, examples.findIndex((e) => e.slug === initial)));
  const tabs = useRef<Array<HTMLButtonElement | null>>([]);
  const single = examples.length === 1;

  const onKey = (e: KeyboardEvent, i: number) => {
    const last = examples.length - 1;
    const forward = rtl ? "ArrowLeft" : "ArrowRight";
    const back = rtl ? "ArrowRight" : "ArrowLeft";
    const next = e.key === forward ? (i === last ? 0 : i + 1) : e.key === back ? (i === 0 ? last : i - 1) : e.key === "Home" ? 0 : e.key === "End" ? last : null;
    if (next === null) return;
    e.preventDefault();
    setActive(next);
    tabs.current[next]?.focus();
  };

  return (
    <div className={cn("example surface-light surface-paper", className)}>
      {!single && (
        <div role="tablist" aria-label={t.choose} className="example-tabs">
          {examples.map((e, i) => (
            <button
              key={e.slug}
              ref={(el) => {
                tabs.current[i] = el;
              }}
              type="button"
              role="tab"
              id={`${uid}-t${i}`}
              aria-selected={i === active}
              aria-controls={`${uid}-p${i}`}
              tabIndex={i === active ? 0 : -1}
              onClick={() => setActive(i)}
              onKeyDown={(ev) => onKey(ev, i)}
              className="example-tab"
            >
              {e.tab}
            </button>
          ))}
        </div>
      )}
      <div className="example-panels">
        {examples.map((e, i) => (
          <div
            key={e.slug}
            id={`${uid}-p${i}`}
            role={single ? undefined : "tabpanel"}
            aria-labelledby={single ? undefined : `${uid}-t${i}`}
            data-active={i === active}
            inert={i !== active}
            className="example-panel"
          >
            <Row part={e.received} quoted />
            <Row part={e.handled} />
            <div className="example-row">
              <p className="example-label">{t.reviewer}</p>
              <p className="font-medium">
                <Marked text={e.review} />
              </p>
            </div>
          </div>
        ))}
      </div>
      <p className="example-foot">{t.disclaimer}</p>
    </div>
  );
}

function Row({ part, quoted = false }: { part: ExampleText; quoted?: boolean }) {
  return (
    <div className="example-row">
      <p className="example-label">{part.label}</p>
      <div>
        <p
          lang={part.lang}
          dir={part.lang ? (part.lang === "ar" ? "rtl" : "ltr") : undefined}
          className={cn(quoted && "text-[1.2rem] leading-snug", part.lang === "ar" && "example-ar")}
        >
          {part.text}
        </p>
        {part.gloss && <p className="mt-1.5 text-sm text-fg-muted">{part.gloss}</p>}
      </div>
    </div>
  );
}

/** Turns "[[marked]] rest" into highlighted text. */
export function Marked({ text }: { text: string }) {
  return text.split(/\[\[(.+?)\]\]/).map((part, i) => (i % 2 ? <mark key={i}>{part}</mark> : part));
}

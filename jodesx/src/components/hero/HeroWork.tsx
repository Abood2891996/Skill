"use client";

import { Check, Pause, Play } from "lucide-react";
import { useEffect, useId, useRef, useState, type KeyboardEvent, type ReactNode } from "react";
import type { ExampleText, WorkedExample } from "@/content/examples";
import type { ServiceSlug } from "@/content/types";
import { useLocale, useUi } from "@/i18n/LocaleProvider";
import { cn } from "@/lib/utils/cn";

/**
 * The home hero. One piece of work per service, from what arrives to what the reviewer
 * marks, and a headline whose last word names the service on show.
 *
 * The examples advance on their own until the visitor picks one, presses pause, or asks
 * for reduced motion. The bar under the active tab is the timer: when it fills, the next
 * example is shown, so pausing the bar (hover, focus, off-screen) pauses everything.
 * All panels are in the page at once, so nothing depends on motion or scripting.
 */
export function HeroWork({
  id,
  lead,
  words,
  examples,
  children,
}: {
  id: string;
  lead: string;
  words: { all: string; bySlug: Record<ServiceSlug, string> };
  examples: WorkedExample[];
  children: ReactNode;
}) {
  const { example: t, blueprint } = useUi();
  const rtl = useLocale() === "ar";
  const uid = useId();
  const [active, setActive] = useState(0);
  /** False until the example changes for the first time: the headline then opens with the general word. */
  const [moved, setMoved] = useState(false);
  const [auto, setAuto] = useState(false);
  const [visible, setVisible] = useState(true);
  const root = useRef<HTMLDivElement>(null);
  const tabs = useRef<Array<HTMLButtonElement | null>>([]);

  useEffect(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const start = requestAnimationFrame(() => setAuto(true));
    const io = new IntersectionObserver(([e]) => setVisible(e?.isIntersecting ?? true), { threshold: 0.35 });
    if (root.current) io.observe(root.current);
    return () => {
      cancelAnimationFrame(start);
      io.disconnect();
    };
  }, []);

  const show = (i: number) => {
    setActive(i);
    setMoved(true);
  };
  const pick = (i: number) => {
    show(i);
    setAuto(false);
  };
  const onKey = (e: KeyboardEvent, i: number) => {
    const last = examples.length - 1;
    const forward = rtl ? "ArrowLeft" : "ArrowRight";
    const back = rtl ? "ArrowRight" : "ArrowLeft";
    const next = e.key === forward ? (i === last ? 0 : i + 1) : e.key === back ? (i === 0 ? last : i - 1) : e.key === "Home" ? 0 : e.key === "End" ? last : null;
    if (next === null) return;
    e.preventDefault();
    pick(next);
    tabs.current[next]?.focus();
  };

  const word = moved ? words.bySlug[examples[active]!.slug] : words.all;

  return (
    <div className="container-site relative grid items-center gap-10 lg:grid-cols-[1fr_1.08fr] lg:gap-14">
      <div>
        <h1 id={id} className="type-display-xl max-w-[13ch]">
          <span className="sr-only">
            {lead} {words.all}
          </span>
          <span aria-hidden="true">
            {lead}{" "}
            <span className="kinetic-word">
              {[words.all, ...examples.map((e) => words.bySlug[e.slug])].map((w) => (
                <span key={w} className="kinetic-word__item" data-state={w === word ? "in" : "idle"}>
                  {w}
                </span>
              ))}
            </span>
          </span>
        </h1>
        {children}
      </div>

      <div ref={root} className="hero-work surface-light surface-paper" data-auto={auto} data-running={auto && visible}>
        <div role="tablist" aria-label={t.choose} className="hero-work__tabs">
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
              onClick={() => pick(i)}
              onKeyDown={(ev) => onKey(ev, i)}
              className="hero-work__tab"
            >
              {e.tab}
              {i === active && (
                <span
                  key={`${active}-${auto}`}
                  aria-hidden="true"
                  className="hero-work__timer"
                  onAnimationEnd={() => auto && show((active + 1) % examples.length)}
                />
              )}
            </button>
          ))}
        </div>

        <div className="hero-work__panels">
          {examples.map((e, i) => (
            <div key={e.slug} id={`${uid}-p${i}`} role="tabpanel" aria-labelledby={`${uid}-t${i}`} data-active={i === active} inert={i !== active} className="hero-work__panel">
              <Step part={e.received} kind="in" />
              <Step part={e.handled} kind="out" />
              <div className="hero-work__step" data-kind="check">
                <span aria-hidden="true" className="hero-work__node">
                  <Check size={13} strokeWidth={3} />
                </span>
                <p className="hero-work__label">{t.reviewer}</p>
                <p>
                  <Marked text={e.review} />
                </p>
              </div>
            </div>
          ))}
        </div>

        <div className="hero-work__foot">
          <p>{t.disclaimer}</p>
          <button type="button" className="hero-work__pause" onClick={() => setAuto((a) => !a)} aria-label={auto ? blueprint.pause : blueprint.play}>
            {auto ? <Pause size={16} aria-hidden="true" /> : <Play size={16} aria-hidden="true" />}
          </button>
        </div>
      </div>
    </div>
  );
}

function Step({ part, kind }: { part: ExampleText; kind: "in" | "out" }) {
  return (
    <div className="hero-work__step" data-kind={kind}>
      <span aria-hidden="true" className="hero-work__node" />
      <p className="hero-work__label">{part.label}</p>
      <div className="hero-work__bubble">
        <p lang={part.lang} dir={part.lang ? (part.lang === "ar" ? "rtl" : "ltr") : undefined} className={cn(part.lang === "ar" && "hero-work__ar")}>
          {part.text}
        </p>
        {part.gloss && <p className="hero-work__gloss">{part.gloss}</p>}
      </div>
    </div>
  );
}

/** Turns "[[marked]] rest" into highlighted text. */
function Marked({ text }: { text: string }) {
  return text.split(/\[\[(.+?)\]\]/).map((part, i) => (i % 2 ? <mark key={i}>{part}</mark> : part));
}

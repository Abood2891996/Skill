"use client";

import { useEffect, useState } from "react";

const format = () =>
  new Intl.DateTimeFormat("en-GB", { hour: "2-digit", minute: "2-digit", timeZone: "Asia/Amman" }).format(new Date());

/** Live local time at JoDesx in Amman (client-only, so no hydration mismatch). */
export function AmmanTime() {
  const [time, setTime] = useState<string | null>(null);
  useEffect(() => {
    const first = window.setTimeout(() => setTime(format()), 0);
    const id = window.setInterval(() => setTime(format()), 30_000);
    return () => {
      window.clearTimeout(first);
      window.clearInterval(id);
    };
  }, []);
  if (!time) return null;
  return (
    <p className="flex items-center gap-2 text-sm text-fg-subtle">
      <span aria-hidden="true" className="live-dot" />
      <span>
        Local time in Amman: <time className="tabular-nums text-fg-muted">{time}</time> (UTC+3)
      </span>
    </p>
  );
}

"use client";

import { useEffect, useState } from "react";
import { useUi } from "@/i18n/LocaleProvider";

const format = () =>
  new Intl.DateTimeFormat("en-GB", { hour: "2-digit", minute: "2-digit", timeZone: "Asia/Amman" }).format(new Date());

/** Live local time at JoDesx in Amman (client-only, so no hydration mismatch). */
export function AmmanTime() {
  const { footer } = useUi();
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
        {footer.localTime}{" "}
        <time className="tabular-nums text-fg-muted" dir="ltr">
          {time}
        </time>{" "}
        <span dir="ltr">(UTC+3)</span>
      </span>
    </p>
  );
}

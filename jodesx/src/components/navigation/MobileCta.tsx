"use client";

import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import { useUi } from "@/i18n/LocaleProvider";

/** Pages with their own form or a different purpose do not get the bar. */
const QUIET = /\/(contact|careers|privacy|terms)(\/|$)/;

/**
 * Phones only: keeps the inquiry button within thumb reach once the hero has scrolled
 * away, and steps aside at the closing call to action and the footer.
 */
export function MobileCta() {
  const { common } = useUi();
  const quiet = QUIET.test(usePathname());
  const [shown, setShown] = useState(false);

  useEffect(() => {
    if (quiet) return;
    const end = document.querySelector("[data-closing]") ?? document.querySelector("footer");
    let frame = 0;
    const update = () => {
      frame = 0;
      const beforeEnd = end ? end.getBoundingClientRect().top > window.innerHeight - 40 : true;
      setShown(window.scrollY > window.innerHeight * 0.9 && beforeEnd);
    };
    const onScroll = () => {
      frame ||= requestAnimationFrame(update);
    };
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    return () => {
      cancelAnimationFrame(frame);
      window.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
    };
  }, [quiet]);

  if (quiet) return null;
  return (
    <div className="mobile-cta surface-dark sm:hidden" data-shown={shown} inert={!shown}>
      <Link href="/contact" className="btn btn-primary w-full">
        {common.startInquiry}
      </Link>
    </div>
  );
}

import localFont from "next/font/local";

/**
 * Arabic typeface for the Arabic site and Arabic job postings: IBM Plex Sans Arabic (OFL), Arabic subset only.
 * Kept apart from the Latin font so English pages never preload these files.
 */
export const plexArabic = localFont({
  src: [
    { path: "../app/fonts/IBMPlexSansArabic-400.woff2", weight: "400", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-500.woff2", weight: "500", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-600.woff2", weight: "600", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-700.woff2", weight: "700", style: "normal" },
  ],
  variable: "--font-arabic",
  display: "swap",
});

/** Same files without preloading, for Arabic job postings that sit on English-language routes. */
export const plexArabicLazy = localFont({
  src: [
    { path: "../app/fonts/IBMPlexSansArabic-400.woff2", weight: "400", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-500.woff2", weight: "500", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-600.woff2", weight: "600", style: "normal" },
    { path: "../app/fonts/IBMPlexSansArabic-700.woff2", weight: "700", style: "normal" },
  ],
  variable: "--font-arabic",
  display: "swap",
  preload: false,
});

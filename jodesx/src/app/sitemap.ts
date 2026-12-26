import type { MetadataRoute } from "next";
import { services } from "@/content/services";
import { absoluteUrl } from "@/content/site";
import { localizePath } from "@/i18n/config";
import { getCounterpart, getOpenJobs } from "@/lib/careers/jobs";

export default function sitemap(): MetadataRoute.Sitemap {
  const now = new Date();
  /** Pages that exist in English and Arabic (/ar/...). */
  const bilingual: { path: string; priority: number }[] = [
    { path: "/", priority: 1 },
    { path: "/services", priority: 0.9 },
    ...services.map((s) => ({ path: s.href, priority: 0.9 })),
    { path: "/why-jodesx", priority: 0.8 },
    { path: "/how-we-work", priority: 0.7 },
    { path: "/careers", priority: 0.7 },
    { path: "/careers/apply", priority: 0.4 },
    { path: "/about", priority: 0.6 },
    { path: "/contact", priority: 0.8 },
    { path: "/privacy", priority: 0.2 },
    { path: "/terms", priority: 0.2 },
  ];
  /** Job postings keep their own language and URL. */
  const jobs = getOpenJobs().flatMap((j) => {
    const translation = getCounterpart(j);
    return [{ path: `/careers/${j.slug}`, priority: 0.6 }, ...(translation ? [{ path: `/careers/${translation.slug}`, priority: 0.5 }] : [])];
  });

  const entry = (path: string, priority: number, languages?: Record<string, string>): MetadataRoute.Sitemap[number] => ({
    url: absoluteUrl(path),
    lastModified: now,
    changeFrequency: "monthly",
    priority,
    ...(languages ? { alternates: { languages } } : {}),
  });

  return [
    ...bilingual.flatMap((r) => {
      const languages = { en: absoluteUrl(r.path), ar: absoluteUrl(localizePath("ar", r.path)) };
      return [entry(r.path, r.priority, languages), entry(localizePath("ar", r.path), r.priority, languages)];
    }),
    ...jobs.map((j) => entry(j.path, j.priority)),
  ];
}

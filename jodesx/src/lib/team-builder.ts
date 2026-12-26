/**
 * Options for the "Build your team" tool. Shared by the tool (homepage) and the
 * contact form, which turns the chosen values back into labels. Only these fixed
 * values are ever read from the URL. Labels live in the UI dictionaries
 * (src/i18n/ui/*.ts → team.options) so each language words them its own way.
 */
export const teamLanguageValues = ["ar-en", "ar", "en"] as const;
export const teamHourValues = ["business", "extended", "discuss"] as const;
export const teamWhereValues = ["remote", "onsite"] as const;
export const teamSizes = [
  { value: "1-5", units: 4 },
  { value: "6-15", units: 10 },
  { value: "16-50", units: 24 },
  { value: "50-plus", units: 36 },
] as const;

type Labels = { languages: Record<string, string>; hours: Record<string, string>; where: Record<string, string> };

/** A one-line summary for the contact form, built only from known option labels. */
export function teamBrief(params: { get(name: string): string | null }, labels: Labels, prefix: string): string {
  const pick = (map: Record<string, string>, v: string | null) => (v && Object.hasOwn(map, v) ? map[v] : undefined);
  const parts = [pick(labels.languages, params.get("lang")), pick(labels.hours, params.get("hours")), pick(labels.where, params.get("where"))].filter(Boolean);
  return parts.length ? `${prefix}${parts.join(" · ")}.\n\n` : "";
}

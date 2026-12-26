import { OG_SIZE, renderOgImage } from "@/lib/seo/og-image";

export const alt = "JoDesx — We run your daily operations.";
export const size = OG_SIZE;
export const contentType = "image/png";

export default function Image() {
  return renderOgImage({ title: "We run your daily operations.", eyebrow: "Arabic and English teams, based in Jordan" });
}

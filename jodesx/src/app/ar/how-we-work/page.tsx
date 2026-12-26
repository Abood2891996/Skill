import { createMetadata } from "@/lib/seo/metadata";
import { HOW_META, HowView } from "@/views/HowView";

export const metadata = createMetadata({ ...HOW_META.ar, path: "/ar/how-we-work", locale: "ar" });

export default function Page() {
  return <HowView locale="ar" />;
}

import { createMetadata } from "@/lib/seo/metadata";
import { WHY_META, WhyView } from "@/views/WhyView";

export const metadata = createMetadata({ ...WHY_META.ar, path: "/ar/why-jodesx", locale: "ar" });

export default function Page() {
  return <WhyView locale="ar" />;
}

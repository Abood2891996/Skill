import { createMetadata } from "@/lib/seo/metadata";
import { CAREERS_META, CareersView } from "@/views/CareersView";

export const metadata = createMetadata({ ...CAREERS_META.ar, path: "/ar/careers", locale: "ar" });

export default function Page() {
  return <CareersView locale="ar" />;
}

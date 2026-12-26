import { createMetadata } from "@/lib/seo/metadata";
import { APPLY_META, ApplyView } from "@/views/ApplyView";

export const metadata = createMetadata({ ...APPLY_META.ar, path: "/ar/careers/apply", locale: "ar" });

export default function Page() {
  return <ApplyView locale="ar" />;
}

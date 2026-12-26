import { createMetadata } from "@/lib/seo/metadata";
import { PRIVACY_META, PrivacyView } from "@/views/PrivacyView";

export const metadata = createMetadata({ ...PRIVACY_META.ar, path: "/ar/privacy", locale: "ar" });

export default function Page() {
  return <PrivacyView locale="ar" />;
}

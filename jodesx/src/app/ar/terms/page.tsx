import { createMetadata } from "@/lib/seo/metadata";
import { TERMS_META, TermsView } from "@/views/TermsView";

export const metadata = createMetadata({ ...TERMS_META.ar, path: "/ar/terms", locale: "ar" });

export default function Page() {
  return <TermsView locale="ar" />;
}

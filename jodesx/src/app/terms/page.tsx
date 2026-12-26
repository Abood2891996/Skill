import { createMetadata } from "@/lib/seo/metadata";
import { TERMS_META, TermsView } from "@/views/TermsView";

export const metadata = createMetadata({ ...TERMS_META.en, path: "/terms" });

export default function TermsPage() {
  return <TermsView locale="en" />;
}

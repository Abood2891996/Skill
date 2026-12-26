import { createMetadata } from "@/lib/seo/metadata";
import { CONTACT_META, ContactView } from "@/views/ContactView";

export const metadata = createMetadata({ ...CONTACT_META.ar, path: "/ar/contact", locale: "ar" });

export default function Page() {
  return <ContactView locale="ar" />;
}

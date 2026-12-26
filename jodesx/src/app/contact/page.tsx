import { createMetadata } from "@/lib/seo/metadata";
import { CONTACT_META, ContactView } from "@/views/ContactView";

export const metadata = createMetadata({ ...CONTACT_META.en, path: "/contact" });

export default function ContactPage() {
  return <ContactView locale="en" />;
}

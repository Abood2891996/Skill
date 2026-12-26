import { createMetadata } from "@/lib/seo/metadata";
import { SERVICES_META, ServicesView } from "@/views/ServicesView";

export const metadata = createMetadata({ ...SERVICES_META.en, path: "/services" });

export default function ServicesPage() {
  return <ServicesView locale="en" />;
}

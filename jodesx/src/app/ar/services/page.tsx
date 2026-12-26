import { createMetadata } from "@/lib/seo/metadata";
import { SERVICES_META, ServicesView } from "@/views/ServicesView";

export const metadata = createMetadata({ ...SERVICES_META.ar, path: "/ar/services", locale: "ar" });

export default function Page() {
  return <ServicesView locale="ar" />;
}

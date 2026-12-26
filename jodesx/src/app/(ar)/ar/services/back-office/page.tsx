import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { findService, getContent } from "@/content/bundle";
import { serviceMetadata } from "@/views/meta";

export const metadata = serviceMetadata("ar", "back-office");

export default function Page() {
  return <ServicePageTemplate service={findService(getContent("ar"), "back-office")} locale="ar" />;
}

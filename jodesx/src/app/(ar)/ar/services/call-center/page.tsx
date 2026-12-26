import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { findService, getContent } from "@/content/bundle";
import { serviceMetadata } from "@/views/meta";

export const metadata = serviceMetadata("ar", "call-center");

export default function Page() {
  return <ServicePageTemplate service={findService(getContent("ar"), "call-center")} locale="ar" />;
}

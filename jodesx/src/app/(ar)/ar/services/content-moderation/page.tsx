import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { findService, getContent } from "@/content/bundle";
import { serviceMetadata } from "@/views/meta";

export const metadata = serviceMetadata("ar", "content-moderation");

export default function Page() {
  return <ServicePageTemplate service={findService(getContent("ar"), "content-moderation")} locale="ar" />;
}

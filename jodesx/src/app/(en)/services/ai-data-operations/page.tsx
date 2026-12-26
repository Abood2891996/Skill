import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { findService, getContent } from "@/content/bundle";
import { serviceMetadata } from "@/views/meta";

export const metadata = serviceMetadata("en", "ai-data-operations");

export default function Page() {
  return <ServicePageTemplate service={findService(getContent("en"), "ai-data-operations")} locale="en" />;
}

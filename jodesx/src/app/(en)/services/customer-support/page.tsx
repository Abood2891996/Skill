import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { findService, getContent } from "@/content/bundle";
import { serviceMetadata } from "@/views/meta";

export const metadata = serviceMetadata("en", "customer-support");

export default function Page() {
  return <ServicePageTemplate service={findService(getContent("en"), "customer-support")} locale="en" />;
}

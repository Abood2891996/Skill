import { ServicesView } from "@/views/ServicesView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "services");

export default function Page() {
  return <ServicesView locale="ar" />;
}

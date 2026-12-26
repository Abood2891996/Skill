import { ContactView } from "@/views/ContactView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "contact");

export default function Page() {
  return <ContactView locale="ar" />;
}

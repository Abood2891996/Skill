import { ContactView } from "@/views/ContactView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("en", "contact");

export default function Page() {
  return <ContactView locale="en" />;
}

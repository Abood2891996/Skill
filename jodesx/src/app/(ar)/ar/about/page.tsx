import { AboutView } from "@/views/AboutView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "about");

export default function Page() {
  return <AboutView locale="ar" />;
}

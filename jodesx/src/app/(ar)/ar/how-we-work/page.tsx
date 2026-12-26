import { HowView } from "@/views/HowView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "how");

export default function Page() {
  return <HowView locale="ar" />;
}

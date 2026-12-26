import { HowView } from "@/views/HowView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("en", "how");

export default function Page() {
  return <HowView locale="en" />;
}

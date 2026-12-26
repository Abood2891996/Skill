import { WhyView } from "@/views/WhyView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("en", "why");

export default function Page() {
  return <WhyView locale="en" />;
}

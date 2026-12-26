import { WhyView } from "@/views/WhyView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "why");

export default function Page() {
  return <WhyView locale="ar" />;
}

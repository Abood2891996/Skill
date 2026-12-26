import { CareersView } from "@/views/CareersView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "careers");

export default function Page() {
  return <CareersView locale="ar" />;
}

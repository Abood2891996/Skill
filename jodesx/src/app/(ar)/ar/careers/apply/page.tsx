import { ApplyView } from "@/views/ApplyView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("ar", "apply");

export default function Page() {
  return <ApplyView locale="ar" />;
}

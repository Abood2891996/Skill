import { ApplyView } from "@/views/ApplyView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("en", "apply");

export default function Page() {
  return <ApplyView locale="en" />;
}

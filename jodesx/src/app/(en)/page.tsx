import { HomeView } from "@/views/HomeView";
import { pageMetadata } from "@/views/meta";

export const metadata = pageMetadata("en", "home");

export default function HomePage() {
  return <HomeView locale="en" />;
}

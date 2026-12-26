import { createMetadata } from "@/lib/seo/metadata";
import { HomeView } from "@/views/HomeView";

export const metadata = createMetadata({
  title: "JoDesx — Sales, call center and operations teams in Jordan",
  description:
    "Jordan-based outsourcing company running sales, call center, customer support, moderation, back-office and AI data teams in Arabic and English.",
  path: "/",
  absoluteTitle: true,
});

export default function HomePage() {
  return <HomeView locale="en" />;
}

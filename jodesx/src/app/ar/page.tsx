import { createMetadata } from "@/lib/seo/metadata";
import { HomeView } from "@/views/HomeView";

export const metadata = createMetadata({
  title: "JoDesx — فرق مبيعات ومركز اتصال وعمليات من الأردن",
  description:
    "شركة إسناد خارجي في الأردن تدير فرق المبيعات ومركز الاتصال ودعم العملاء والإشراف على المحتوى والعمليات المكتبية وبيانات الذكاء الاصطناعي، بالعربية والإنجليزية.",
  path: "/ar",
  absoluteTitle: true,
  locale: "ar",
});

export default function ArabicHomePage() {
  return <HomeView locale="ar" />;
}

import { notFound } from "next/navigation";
import { ServicePageTemplate } from "@/components/services/ServicePageTemplate";
import { getServices } from "@/content/localized";
import { absoluteUrl } from "@/content/site";
import { createMetadata } from "@/lib/seo/metadata";

type Props = { params: Promise<{ slug: string }> };

export const dynamicParams = false;

export function generateStaticParams() {
  return getServices("ar").map((s) => ({ slug: s.slug }));
}

const find = (slug: string) => getServices("ar").find((s) => s.slug === slug);

export async function generateMetadata({ params }: Props) {
  const service = find((await params).slug);
  if (!service) return {};
  return createMetadata({
    title: service.meta.title,
    description: service.meta.description,
    path: `/ar${service.href}`,
    locale: "ar",
    // The share card is the English service card; it carries the service name and the logo.
    image: absoluteUrl(`${service.href}/opengraph-image`),
  });
}

export default async function ArabicServicePage({ params }: Props) {
  const service = find((await params).slug);
  if (!service) notFound();
  return <ServicePageTemplate service={service} locale="ar" />;
}

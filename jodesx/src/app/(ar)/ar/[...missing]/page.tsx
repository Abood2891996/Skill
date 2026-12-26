import { notFound } from "next/navigation";

/** Unknown Arabic addresses render the Arabic 404 page. */
export default function Missing() {
  notFound();
}

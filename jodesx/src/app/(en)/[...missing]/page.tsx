import { notFound } from "next/navigation";

/** Unknown English addresses render this language's 404 page (each language has its own root layout). */
export default function Missing() {
  notFound();
}

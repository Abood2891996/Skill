import localFont from "next/font/local";

/** Brand typeface (Latin). */
export const instrument = localFont({
  src: "../app/fonts/InstrumentSans-Variable.woff2",
  variable: "--font-instrument",
  weight: "400 700",
  display: "swap",
  // Width axis (75–100) is used for condensed display type.
  declarations: [{ prop: "font-stretch", value: "75% 100%" }],
});

import { readFile } from "node:fs/promises";
import { join } from "node:path";
import { ImageResponse } from "next/og";
import { HORIZONTAL_LOCKUP, SYMBOL_PATHS } from "@/components/brand/logo-geometry";

export const OG_SIZE = { width: 1200, height: 630 };

/** Branded social card: logo, title and a marked label. */
export async function renderOgImage({ title, eyebrow }: { title: string; eyebrow?: string }) {
  const fontDir = join(process.cwd(), "src/app/fonts");
  const [semibold, regular] = await Promise.all([
    readFile(join(fontDir, "InstrumentSans-SemiBold.woff")),
    readFile(join(fontDir, "InstrumentSans-Regular.woff")),
  ]);
  const { width, height, symbolTransform, wordTransform, wordPathLead, wordPathRest } = HORIZONTAL_LOCKUP;
  const logoH = 44;

  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          background: "#0B3A42",
          padding: "72px 80px",
          fontFamily: "Instrument Sans",
          position: "relative",
        }}
      >
        <svg width={(logoH * width) / height} height={logoH} viewBox={`0 0 ${width} ${height}`}>
          <g transform={symbolTransform}>
            <path fill="#FFFFFF" d={SYMBOL_PATHS.j} />
            <path fill="#FFFFFF" d={SYMBOL_PATHS.d} />
            <rect fill="#FFFFFF" x={SYMBOL_PATHS.signal.x} y={SYMBOL_PATHS.signal.y} width={6} height={6} />
          </g>
          <g transform={wordTransform}>
            <path fill="#FFFFFF" d={wordPathLead} />
          </g>
          <path fill="#FFFFFF" transform={wordTransform} d={wordPathRest} />
        </svg>
        <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-start", maxWidth: 960 }}>
          {eyebrow ? <div style={{ fontSize: 30, fontWeight: 600, color: "#0D1F23", background: "#FFD84A", padding: "4px 14px", marginBottom: 28 }}>{eyebrow}</div> : null}
          <div style={{ fontSize: 76, lineHeight: 1.06, color: "#FFFFFF", fontWeight: 600, letterSpacing: "-0.02em" }}>{title}</div>
        </div>
      </div>
    ),
    {
      ...OG_SIZE,
      fonts: [
        { name: "Instrument Sans", data: semibold, weight: 600, style: "normal" },
        { name: "Instrument Sans", data: regular, weight: 400, style: "normal" },
      ],
    },
  );
}

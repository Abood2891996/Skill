"use client";

import { useEffect, useRef, useState } from "react";
import { SignalField } from "@/components/hero/SignalField";

const LANES = ["Content", "Inquiries", "Calls", "Tasks", "Data"];
const CYAN = "53, 214, 232";
const VIOLET = "162, 155, 255";
const GREY = "180, 191, 208";
const ORIGINS = 10; // incoming streams, two per lane
const PER_PATH = 3; // packets travelling on each path
const SPEED = 1.35; // px per frame at 60 fps
const TRAIL = 56; // px

type Pt = { x: number; y: number };
interface Path {
  pts: Pt[];
  len: number[]; // cumulative length at each point
  total: number;
  lane: number;
  gate1: number; // distance where the Review gate is crossed
  gate2: number;
}
interface Packet {
  path: number;
  d: number; // distance travelled
}

/**
 * Hero visual: streams of work enter from the left, pass the Review and
 * Quality gates, take on a lane's colour and converge on "Reported".
 * Precomputed paths, constant-speed packets with soft trails; paused
 * off-screen and in hidden tabs; reduced motion gets the static diagram.
 */
export function SignalFlow() {
  const boxRef = useRef<HTMLDivElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const [reduced, setReduced] = useState(false);

  useEffect(() => {
    const mq = window.matchMedia("(prefers-reduced-motion: reduce)");
    const t = window.setTimeout(() => setReduced(mq.matches), 0);
    return () => window.clearTimeout(t);
  }, []);

  useEffect(() => {
    if (reduced) return;
    const box = boxRef.current;
    const canvas = canvasRef.current;
    const ctx = canvas?.getContext("2d");
    if (!box || !canvas || !ctx) return;

    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    let w = 0, h = 0;
    let paths: Path[] = [];
    let packets: Packet[] = [];
    let font = "500 12px system-ui, sans-serif";
    const gateEnergy = [0, 0];
    const ripples: number[] = [];
    let running = true, visible = true, frame = 0;

    const g1 = () => w * 0.34;
    const g2 = () => w * 0.56;
    const laneY = (i: number) => h * (0.16 + (0.68 * i) / (LANES.length - 1));
    const node = () => ({ x: w * 0.9, y: h * 0.5 });

    const cubic = (a: Pt, b: Pt, c: Pt, d: Pt, n: number): Pt[] =>
      Array.from({ length: n + 1 }, (_, k) => {
        const t = k / n, u = 1 - t;
        return {
          x: u * u * u * a.x + 3 * u * u * t * b.x + 3 * u * t * t * c.x + t * t * t * d.x,
          y: u * u * u * a.y + 3 * u * u * t * b.y + 3 * u * t * t * c.y + t * t * t * d.y,
        };
      });

    const build = () => {
      const n = node();
      paths = Array.from({ length: ORIGINS }, (_, k) => {
        const lane = Math.min(LANES.length - 1, Math.floor(k / 2));
        const ly = laneY(lane);
        const oy = h * (0.04 + (0.92 * k) / (ORIGINS - 1));
        const inStart = { x: 0, y: oy }, inEnd = { x: g1() - 18, y: ly };
        const incoming = cubic(inStart, { x: w * 0.16, y: oy }, { x: w * 0.2, y: ly }, inEnd, 40);
        const straight: Pt[] = [{ x: w * 0.72, y: ly }];
        const merge = cubic({ x: w * 0.72, y: ly }, { x: w * 0.82, y: ly }, { x: w * 0.8, y: n.y }, n, 30);
        const pts = [...incoming, ...straight, ...merge.slice(1)];
        const len = [0];
        for (let i = 1; i < pts.length; i++) {
          const p = pts[i]!, q = pts[i - 1]!;
          len.push(len[i - 1]! + Math.hypot(p.x - q.x, p.y - q.y));
        }
        // The straight run starts where the incoming curve ends (x = g1 - 18), so a gate's distance is linear from there.
        const runStart = len[incoming.length - 1]!;
        const at = (x: number) => runStart + (x - inEnd.x);
        return { pts, len, total: len[len.length - 1]!, lane, gate1: at(g1()), gate2: at(g2()) };
      });
      packets = paths.flatMap((p, i) =>
        Array.from({ length: PER_PATH }, (_, j) => ({ path: i, d: ((j + (i % 2) * 0.5) / PER_PATH) * p.total })),
      );
    };

    const layout = () => {
      const r = box.getBoundingClientRect();
      w = r.width;
      h = r.height;
      canvas.style.display = "block";
      canvas.style.width = `${w}px`;
      canvas.style.height = `${h}px`;
      canvas.width = Math.round(w * dpr);
      canvas.height = Math.round(h * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      font = `500 ${w < 420 ? 11 : 12}px ${getComputedStyle(document.body).fontFamily}`;
      build();
    };

    const pointAt = (p: Path, d: number): Pt => {
      let lo = 0, hi = p.len.length - 1;
      while (lo < hi) {
        const mid = (lo + hi) >> 1;
        if ((p.len[mid] ?? 0) < d) lo = mid + 1;
        else hi = mid;
      }
      const i = Math.max(1, lo);
      const a = p.pts[i - 1]!, b = p.pts[i]!;
      const la = p.len[i - 1]!, lb = p.len[i]!;
      const t = lb > la ? (d - la) / (lb - la) : 0;
      return { x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t };
    };

    const drawScene = () => {
      ctx.clearRect(0, 0, w, h);
      // paths
      ctx.lineWidth = 1;
      for (const p of paths) {
        ctx.beginPath();
        p.pts.forEach((pt, i) => {
          if (i) ctx.lineTo(pt.x, pt.y);
          else ctx.moveTo(pt.x, pt.y);
        });
        ctx.strokeStyle = "rgba(244,247,251,0.07)";
        ctx.stroke();
      }
      // gates
      const top = laneY(0) - 24, gh = laneY(LANES.length - 1) - laneY(0) + 48;
      [g1(), g2()].forEach((x, i) => {
        const e = gateEnergy[i] ?? 0;
        ctx.fillStyle = `rgba(23,36,56,${0.55 + e * 0.2})`;
        ctx.strokeStyle = `rgba(${CYAN},${0.16 + e * 0.5})`;
        ctx.beginPath();
        ctx.roundRect(x - 9, top, 18, gh, 9);
        ctx.fill();
        ctx.stroke();
        ctx.fillStyle = "rgba(180,191,208,0.8)";
        ctx.font = font;
        ctx.textAlign = "center";
        ctx.fillText(i ? "Quality" : "Review", x, top - 10);
      });
      // lane labels
      ctx.textAlign = "left";
      ctx.fillStyle = "rgba(180,191,208,0.7)";
      LANES.forEach((l, i) => ctx.fillText(l, g1() + 16, laneY(i) - 8));
    };

    const drawNode = () => {
      const n = node();
      for (let i = ripples.length - 1; i >= 0; i--) {
        const r = (ripples[i] ?? 0) + 0.9;
        ripples[i] = r;
        if (r > 44) ripples.splice(i, 1);
        else {
          ctx.strokeStyle = `rgba(${CYAN},${(1 - r / 44) * 0.45})`;
          ctx.lineWidth = 1;
          ctx.beginPath();
          ctx.roundRect(n.x - r / 2, n.y - r / 2, r, r, 4);
          ctx.stroke();
        }
      }
      const glow = ctx.createRadialGradient(n.x, n.y, 0, n.x, n.y, 52);
      glow.addColorStop(0, `rgba(${CYAN},0.28)`);
      glow.addColorStop(1, `rgba(${CYAN},0)`);
      ctx.fillStyle = glow;
      ctx.fillRect(n.x - 56, n.y - 56, 112, 112);
      ctx.fillStyle = "#7FE6F1";
      ctx.beginPath();
      ctx.roundRect(n.x - 9, n.y - 9, 18, 18, 4);
      ctx.fill();
      ctx.font = font;
      ctx.textAlign = "center";
      const ly = n.y + 34, lw = ctx.measureText("Reported").width + 14;
      ctx.fillStyle = "rgba(11,18,32,0.9)";
      ctx.beginPath();
      ctx.roundRect(n.x - lw / 2, ly - 14, lw, 20, 6);
      ctx.fill();
      ctx.fillStyle = "rgba(162,155,255,0.95)";
      ctx.fillText("Reported", n.x, ly);
    };

    const step = (dt: number) => {
      gateEnergy[0] = (gateEnergy[0] ?? 0) * 0.92;
      gateEnergy[1] = (gateEnergy[1] ?? 0) * 0.92;
      drawScene();
      ctx.lineCap = "round";
      for (const k of packets) {
        const p = paths[k.path]!;
        const before = k.d;
        k.d += SPEED * dt;
        if (before < p.gate1 && k.d >= p.gate1) gateEnergy[0] = Math.min(1, (gateEnergy[0] ?? 0) + 0.25);
        if (before < p.gate2 && k.d >= p.gate2) gateEnergy[1] = Math.min(1, (gateEnergy[1] ?? 0) + 0.25);
        if (k.d >= p.total) {
          k.d -= p.total;
          if (ripples.length < 4) ripples.push(18);
        }
        const structured = k.d > p.gate1;
        const col = structured ? (p.lane % 2 ? VIOLET : CYAN) : GREY;
        const head = pointAt(p, k.d);
        const tail = pointAt(p, Math.max(0, k.d - TRAIL));
        const grad = ctx.createLinearGradient(tail.x, tail.y, head.x, head.y);
        grad.addColorStop(0, `rgba(${col},0)`);
        grad.addColorStop(1, `rgba(${col},${structured ? 0.9 : 0.45})`);
        ctx.strokeStyle = grad;
        ctx.lineWidth = structured ? 2 : 1.5;
        ctx.beginPath();
        const steps = 6;
        for (let s = 0; s <= steps; s++) {
          const pt = pointAt(p, Math.max(0, k.d - TRAIL + (TRAIL * s) / steps));
          if (s) ctx.lineTo(pt.x, pt.y);
          else ctx.moveTo(pt.x, pt.y);
        }
        ctx.stroke();
        ctx.fillStyle = `rgba(${col},${structured ? 1 : 0.6})`;
        ctx.beginPath();
        ctx.arc(head.x, head.y, structured ? 2.4 : 1.8, 0, Math.PI * 2);
        ctx.fill();
      }
      drawNode();
    };

    let last = performance.now();
    const loop = (t: number) => {
      const dt = Math.min(3, (t - last) / 16.67);
      last = t;
      if (running && visible) step(dt);
      frame = requestAnimationFrame(loop);
    };

    layout();
    frame = requestAnimationFrame(loop);
    const ro = new ResizeObserver(layout);
    ro.observe(box);
    const io = new IntersectionObserver((entries) => (visible = entries[0]?.isIntersecting ?? true));
    io.observe(box);
    const onVis = () => (running = !document.hidden);
    document.addEventListener("visibilitychange", onVis);
    return () => {
      cancelAnimationFrame(frame);
      ro.disconnect();
      io.disconnect();
      document.removeEventListener("visibilitychange", onVis);
    };
  }, [reduced]);

  if (reduced) return <SignalField />;

  return (
    <div ref={boxRef} className="signal-flow-box" aria-hidden="true">
      <canvas ref={canvasRef} className="signal-flow-canvas" />
    </div>
  );
}

"use client";

import { useEffect, useRef, useState } from "react";
import { SignalField } from "@/components/hero/SignalField";

const LANES = ["Content", "Inquiries", "Calls", "Tasks", "Data"];
const GATES = [
  { at: 0.3, label: "Review" },
  { at: 0.52, label: "Quality" },
] as const;
const FIRST_GATE = GATES[0].at;
const CYAN = "53, 214, 232";
const VIOLET = "162, 155, 255";

interface P {
  x: number;
  y: number;
  px: number;
  py: number;
  vx: number;
  vy: number;
  lane: number; // -1 while unstructured
  seed: number;
  size: number;
  gate: number; // index of the next gate to pass
  packet: boolean; // a brighter "unit" of work
  target: number; // lane this item will join
}

/**
 * Hero visual: unstructured work (scattered particles) flows in from the left,
 * passes JoDesx's review and quality gates, and leaves as five ordered lanes
 * that converge on "Reported". Pointer pushes particles aside.
 * Canvas 2D, paused off-screen and in hidden tabs; reduced motion gets the
 * static SignalField diagram instead.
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
    const section = box?.closest("section");
    if (!box || !canvas || !section) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    const dpr = Math.min(window.devicePixelRatio || 1, 1.75);
    let W = 0, H = 0;
    let bx = 0, by = 0, bw = 0, bh = 0; // lane box, in section coordinates
    let mobile = false;
    let particles: P[] = [];
    const pointer = { x: -9999, y: -9999 };
    let pulse = 0;
    const gateEnergy = [0, 0];
    const ripples: number[] = [];
    let running = true;
    let visible = true;
    let frame = 0;
    let font = "500 12px system-ui, sans-serif";

    const laneY = (i: number) => by + bh * (0.14 + (0.72 * i) / (LANES.length - 1));
    const gateX = (at: number) => bx + bw * at;
    const nodeX = () => bx + bw * (mobile ? 0.84 : 0.9);
    const nodeY = () => by + bh * 0.5;
    const mergeStart = () => bx + bw * 0.68;

    const spawn = (p: P, initial: boolean) => {
      const left = mobile ? bx - 8 : 0;
      const right = gateX(FIRST_GATE) - 30;
      p.x = initial ? left + Math.random() * (right - left) : left - Math.random() * 60;
      p.y = mobile ? by + Math.random() * bh : Math.random() * H;
      p.px = p.x;
      p.py = p.y;
      p.vx = 0.6 + Math.random() * 1.1;
      p.vy = (Math.random() - 0.5) * 0.6;
      p.lane = -1;
      p.seed = Math.random() * 1000;
      p.size = 0.9 + Math.random() * 1.5;
      p.gate = 0;
      p.packet = Math.random() < 0.07;
      p.target = Math.floor(Math.random() * LANES.length);
    };

    const layout = () => {
      const s = section.getBoundingClientRect();
      const b = box.getBoundingClientRect();
      W = s.width;
      H = s.height;
      bx = b.left - s.left;
      by = b.top - s.top;
      bw = b.width;
      bh = b.height;
      mobile = window.innerWidth < 1024;
      canvas.style.left = `${-bx}px`;
      canvas.style.top = `${-by}px`;
      canvas.style.width = `${W}px`;
      canvas.style.height = `${H}px`;
      canvas.style.display = "block";
      canvas.width = Math.round(W * dpr);
      canvas.height = Math.round(H * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      const ff = getComputedStyle(document.body).fontFamily;
      font = `500 ${mobile ? 11 : 12}px ${ff}`;
      const target = mobile ? 650 : 1700;
      if (particles.length !== target) {
        particles = Array.from({ length: target }, () => {
          const p: P = { x: 0, y: 0, px: 0, py: 0, vx: 0, vy: 0, lane: -1, seed: 0, size: 1, gate: 0, packet: false, target: 0 };
          spawn(p, true);
          return p;
        });
      } else particles.forEach((p) => spawn(p, true));
    };

    const drawStatic = () => {
      // lanes
      ctx.lineWidth = 1;
      for (let i = 0; i < LANES.length; i++) {
        const y = laneY(i);
        ctx.strokeStyle = "rgba(244,247,251,0.10)";
        ctx.beginPath();
        ctx.moveTo(gateX(FIRST_GATE) - 24, y);
        ctx.lineTo(mergeStart(), y);
        ctx.bezierCurveTo(mergeStart() + bw * 0.12, y, nodeX() - bw * 0.1, nodeY(), nodeX(), nodeY());
        ctx.stroke();
        ctx.fillStyle = "rgba(180,191,208,0.75)";
        ctx.font = font;
        ctx.textAlign = "right";
        ctx.fillText(LANES[i] ?? "", gateX(FIRST_GATE) - 34, y + 4);
      }
      // gates
      for (const g of GATES) {
        const x = gateX(g.at);
        const gi = GATES.indexOf(g);
        const en = gateEnergy[gi] ?? 0;
        const top = laneY(0) - 26, h = laneY(LANES.length - 1) - laneY(0) + 52;
        if (en > 0.02) {
          ctx.save();
          ctx.shadowColor = `rgba(${CYAN},${0.6 * en})`;
          ctx.shadowBlur = 28 * en;
          ctx.fillStyle = `rgba(${CYAN},${0.10 * en})`;
          ctx.beginPath();
          ctx.roundRect(x - 11, top, 22, h, 8);
          ctx.fill();
          ctx.restore();
        }
        ctx.fillStyle = "rgba(23,36,56,0.55)";
        ctx.strokeStyle = `rgba(${CYAN},${0.14 + 0.45 * en})`;
        ctx.beginPath();
        ctx.roundRect(x - 11, top, 22, h, 8);
        ctx.fill();
        ctx.stroke();
        ctx.fillStyle = "rgba(180,191,208,0.8)";
        ctx.textAlign = "center";
        ctx.fillText(g.label, x, top - 10);
      }
      // node
      for (let i = ripples.length - 1; i >= 0; i--) {
        const rr = (ripples[i] ?? 0) + 1.2;
        ripples[i] = rr;
        if (rr > 70) ripples.splice(i, 1);
        else {
          ctx.strokeStyle = `rgba(${CYAN},${(1 - rr / 70) * 0.5})`;
          ctx.lineWidth = 1.5;
          ctx.strokeRect(nodeX() - rr / 2, nodeY() - rr / 2, rr, rr);
        }
      }
      const r = 9 + pulse * 6;
      const grd = ctx.createRadialGradient(nodeX(), nodeY(), 0, nodeX(), nodeY(), 46 + pulse * 18);
      grd.addColorStop(0, `rgba(${CYAN},${0.35 + pulse * 0.3})`);
      grd.addColorStop(1, `rgba(${CYAN},0)`);
      ctx.fillStyle = grd;
      ctx.fillRect(nodeX() - 70, nodeY() - 70, 140, 140);
      ctx.fillStyle = "#7FE6F1";
      ctx.fillRect(nodeX() - r / 2 - 4, nodeY() - r / 2 - 4, r + 8, r + 8);
    };

    const drawLabel = () => {
      ctx.globalCompositeOperation = "source-over";
      ctx.font = font;
      ctx.textAlign = "center";
      const y = nodeY() + (mobile ? 40 : 36);
      const w = ctx.measureText("Reported").width + 14;
      ctx.fillStyle = "rgba(11,18,32,0.85)";
      ctx.beginPath();
      ctx.roundRect(nodeX() - w / 2, y - 14, w, 20, 6);
      ctx.fill();
      ctx.fillStyle = "rgba(162,155,255,0.95)";
      ctx.fillText("Reported", nodeX(), y);
    };

    const step = (t: number) => {
      ctx.clearRect(0, 0, W, H);
      drawStatic();
      pulse *= 0.94;
      gateEnergy[0] = (gateEnergy[0] ?? 0) * 0.9;
      gateEnergy[1] = (gateEnergy[1] ?? 0) * 0.9;
      ctx.globalCompositeOperation = "lighter";
      const cy = by + bh * 0.5;
      const g0 = gateX(FIRST_GATE);
      const ms = mergeStart();
      const nx = nodeX(), ny = nodeY();
      for (const p of particles) {
        p.px = p.x;
        p.py = p.y;
        // pointer repulsion
        const dx = p.x - pointer.x, dy = p.y - pointer.y;
        const d2 = dx * dx + dy * dy;
        if (d2 < 110 * 110 && d2 > 1) {
          const f = (1 - Math.sqrt(d2) / 110) * 2.4;
          const d = Math.sqrt(d2);
          p.vx += (dx / d) * f;
          p.vy += (dy / d) * f;
        }
        if (p.lane < 0) {
          // unstructured drift
          const prog = Math.max(0, Math.min(1, p.x / g0));
          p.vy += Math.sin(t * 0.0012 + p.seed) * 0.05;
          const aim = laneY(p.target) * 0.6 + cy * 0.4;
          if (!mobile) p.vy += (aim - p.y) * 0.0011 * prog * prog;
          p.vx += (0.9 + prog * 1.3 - p.vx) * 0.03;
          p.vy *= 0.96;
          p.x += p.vx;
          p.y += p.vy;
          if (p.x > g0 - 26) {
            p.lane = p.target;
            p.vx = 2.2 + Math.random() * 0.8;
          }
          if (p.y < -10 || p.y > H + 10) spawn(p, false);
        } else {
          const ly = laneY(p.lane);
          if (p.x < ms) {
            p.y += (ly - p.y) * 0.16 + p.vy;
            p.vy *= 0.85;
          } else {
            const k = Math.min(1, (p.x - ms) / (nx - ms));
            const e = k * k * (3 - 2 * k);
            const target = ly + (ny - ly) * e;
            p.y += (target - p.y) * 0.25 + p.vy;
            p.vy *= 0.85;
          }
          p.vx += (2.6 - p.vx) * 0.05;
          p.x += p.vx;
          const gx = GATES[p.gate]?.at;
          if (gx !== undefined && p.x >= gateX(gx)) {
            gateEnergy[p.gate] = Math.min(1, (gateEnergy[p.gate] ?? 0) + 0.035);
            p.gate++;
          }
          if (p.x >= nx - 2) {
            pulse = Math.min(1, pulse + 0.05);
            if (p.packet && ripples.length < 6) ripples.push(14);
            spawn(p, false);
          }
        }
        // draw
        if (p.lane < 0) {
          const prog = Math.max(0, Math.min(1, p.x / g0));
          ctx.fillStyle = `rgba(190,200,215,${0.1 + prog * prog * (mobile ? 0.5 : 0.45)})`;
          ctx.fillRect(p.x, p.y, p.size, p.size);
        } else {
          const col = p.lane % 2 ? VIOLET : CYAN;
          if (p.packet) {
            ctx.fillStyle = `rgba(${col},0.95)`;
            ctx.fillRect(p.x - 2.5, p.y - 2.5, 5, 5);
          }
          ctx.strokeStyle = `rgba(${col},0.55)`;
          ctx.lineWidth = 1.4;
          ctx.beginPath();
          ctx.moveTo(p.px - p.vx * 7, p.py);
          ctx.lineTo(p.x, p.y);
          ctx.stroke();
        }
      }
    };

    const loopReset = () => {
      ctx.globalCompositeOperation = "source-over";
    };

    const loop = (t: number) => {
      if (running && visible) {
        step(t);
        drawLabel();
        loopReset();
      }
      frame = requestAnimationFrame(loop);
    };

    layout();
    frame = requestAnimationFrame(loop);

    const ro = new ResizeObserver(() => layout());
    ro.observe(section);
    const io = new IntersectionObserver((entries) => (visible = entries[0]?.isIntersecting ?? true));
    io.observe(section);
    const onVis = () => (running = !document.hidden);
    const onMove = (e: PointerEvent) => {
      const r = canvas.getBoundingClientRect();
      pointer.x = e.clientX - r.left;
      pointer.y = e.clientY - r.top;
    };
    const onLeave = () => {
      pointer.x = pointer.y = -9999;
    };
    document.addEventListener("visibilitychange", onVis);
    section.addEventListener("pointermove", onMove, { passive: true });
    section.addEventListener("pointerleave", onLeave);
    return () => {
      cancelAnimationFrame(frame);
      ro.disconnect();
      io.disconnect();
      document.removeEventListener("visibilitychange", onVis);
      section.removeEventListener("pointermove", onMove);
      section.removeEventListener("pointerleave", onLeave);
    };
  }, [reduced]);

  if (reduced) return <SignalField />;

  return (
    <div ref={boxRef} className="signal-flow-box" aria-hidden="true">
      <canvas ref={canvasRef} className="signal-flow-canvas" />
    </div>
  );
}

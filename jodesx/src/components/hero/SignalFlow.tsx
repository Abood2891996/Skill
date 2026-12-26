"use client";

import { useEffect, useRef, useState } from "react";
import { SignalField } from "@/components/hero/SignalField";
import { useLocale, useUi } from "@/i18n/LocaleProvider";

const LANE_COUNT = 6;
const CYAN = "53, 214, 232";
const GREY = "150, 163, 184";
const AMBER = "245, 177, 76";
const SPEED = 0.9; // px per frame at 60 fps
const GAP = 56; // px between finished items on a lane

type Item = {
  lane: number;
  x: number;
  // the "as received" disorder, fades to zero at the station entrance
  dy: number;
  rot: number;
  size: number;
  phase: number;
  flawed: boolean;
};

const rand = (a: number, b: number) => a + Math.random() * (b - a);
const ease = (t: number) => t * t * (3 - 2 * t);

/**
 * Hero visual: work arrives uneven (scattered, tilted, some flagged),
 * passes through the JoDesx station (review, then verify) and leaves as
 * aligned, evenly spaced, checked items. Paused off-screen and in hidden
 * tabs; reduced motion gets the static diagram.
 * On the Arabic site the flow is mirrored (work moves right to left, in the
 * reading direction) while the labels stay readable.
 */
export function SignalFlow() {
  const { signal: t } = useUi();
  const rtl = useLocale() === "ar";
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
    let w = 0, h = 0, small = false;
    let fontFamily = "system-ui, sans-serif";
    let items: Item[] = [];
    const LANES = t.lanes.slice(0, LANE_COUNT);
    const arrivals = LANES.map(() => 0); // pulse on each lane's delivery mark
    const flashes: { x: number; y: number; t: number }[] = [];
    let scan = 0;
    let running = true, visible = true, frame = 0;

    // geometry
    const top = () => h * 0.13;
    const bottom = () => h * 0.8;
    const laneY = (i: number) => top() + ((bottom() - top()) * (i + 0.5)) / LANES.length;
    const sIn = () => w * 0.35; // station entrance
    const sOut = () => w * 0.62; // station exit
    const review = () => sIn() + (sOut() - sIn()) * 0.33;
    const verify = () => sIn() + (sOut() - sIn()) * 0.7;
    const end = () => w - 14;

    const spawn = (lane: number, x: number): Item => ({
      lane,
      x,
      dy: rand(-1, 1) * (bottom() - top()) * 0.22,
      rot: rand(-0.7, 0.7),
      size: rand(5, 12),
      phase: rand(0, Math.PI * 2),
      flawed: Math.random() < 0.3,
    });

    const build = () => {
      items = [];
      LANES.forEach((_, lane) => {
        const offset = (lane * GAP) / LANES.length + rand(0, 10);
        for (let x = end() - offset; x > -GAP; x -= GAP) items.push(spawn(lane, x));
      });
    };

    const layout = () => {
      const r = box.getBoundingClientRect();
      w = r.width;
      h = r.height;
      small = w < 440;
      canvas.style.display = "block";
      canvas.style.width = `${w}px`;
      canvas.style.height = `${h}px`;
      canvas.width = Math.round(w * dpr);
      canvas.height = Math.round(h * dpr);
      // Mirror the drawing horizontally for right-to-left reading.
      if (rtl) ctx.setTransform(-dpr, 0, 0, dpr, canvas.width, 0);
      else ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      fontFamily = getComputedStyle(document.body).fontFamily;
      build();
    };

    /** Draws text unmirrored even when the scene is mirrored (RTL). */
    const text = (value: string, x: number, y: number, align: CanvasTextAlign) => {
      if (!rtl) {
        ctx.textAlign = align;
        ctx.fillText(value, x, y);
        return;
      }
      ctx.save();
      ctx.translate(x, y);
      ctx.scale(-1, 1);
      ctx.textAlign = align === "left" ? "right" : align === "right" ? "left" : align;
      ctx.fillText(value, 0, 0);
      ctx.restore();
    };

    const label = (value: string, x: number, y: number, align: CanvasTextAlign, alpha = 0.62, size = small ? 10 : 11) => {
      ctx.font = `600 ${size}px ${fontFamily}`;
      ctx.fillStyle = `rgba(${GREY},${alpha})`;
      text(value, x, y, align);
    };

    const drawFrame = () => {
      ctx.clearRect(0, 0, w, h);
      const t0 = top() - 18, b0 = bottom() + 18;

      // finished lanes (hairlines from the station to the delivery mark)
      ctx.lineWidth = 1;
      LANES.forEach((name, i) => {
        const y = Math.round(laneY(i)) + 0.5;
        ctx.strokeStyle = "rgba(244,247,251,0.08)";
        ctx.beginPath();
        ctx.moveTo(sIn(), y);
        ctx.lineTo(end(), y);
        ctx.stroke();
        // delivery mark
        const a = arrivals[i] ?? 0;
        ctx.strokeStyle = `rgba(${CYAN},${0.35 + a * 0.65})`;
        ctx.beginPath();
        ctx.moveTo(end(), y - 7);
        ctx.lineTo(end(), y + 7);
        ctx.stroke();
        if (!small || i % 2 === 0) label(name, sOut() + 10, y - 9, "left", 0.55);
      });

      // station body
      ctx.fillStyle = "rgba(20,31,49,0.72)";
      ctx.strokeStyle = "rgba(244,247,251,0.14)";
      ctx.beginPath();
      ctx.roundRect(sIn(), t0, sOut() - sIn(), b0 - t0, 10);
      ctx.fill();
      ctx.stroke();
      // scan line sweeping the station
      const sy = t0 + ((b0 - t0) * (0.5 + 0.5 * Math.sin(scan)));
      const g = ctx.createLinearGradient(0, sy - 18, 0, sy + 18);
      g.addColorStop(0, `rgba(${CYAN},0)`);
      g.addColorStop(0.5, `rgba(${CYAN},0.10)`);
      g.addColorStop(1, `rgba(${CYAN},0)`);
      ctx.fillStyle = g;
      ctx.fillRect(sIn() + 1, Math.max(t0, sy - 18), sOut() - sIn() - 2, 36);
      // checkpoints
      [review(), verify()].forEach((x, i) => {
        ctx.setLineDash([2, 4]);
        ctx.strokeStyle = `rgba(${CYAN},0.32)`;
        ctx.beginPath();
        ctx.moveTo(Math.round(x) + 0.5, t0 + 8);
        ctx.lineTo(Math.round(x) + 0.5, b0 - 8);
        ctx.stroke();
        ctx.setLineDash([]);
        if (!small) label(i ? t.verify : t.review, x, t0 - 8, "center", 0.75);
      });
      if (small) label(t.reviewVerify, (sIn() + sOut()) / 2, t0 - 8, "center", 0.75);
      // station name
      ctx.font = `700 ${small ? 10 : 11}px ${fontFamily}`;
      ctx.fillStyle = `rgba(${CYAN},0.9)`;
      text("JoDesx", (sIn() + sOut()) / 2, b0 + 16, "center");

      // ruler: as received | handled | as delivered
      const ry = h - (small ? 22 : 26);
      ctx.strokeStyle = "rgba(244,247,251,0.16)";
      ctx.beginPath();
      ctx.moveTo(0, ry + 0.5);
      ctx.lineTo(w, ry + 0.5);
      ctx.stroke();
      for (const x of [0.5, sIn(), sOut(), w - 0.5]) {
        ctx.beginPath();
        ctx.moveTo(Math.round(x) + 0.5, ry - 5);
        ctx.lineTo(Math.round(x) + 0.5, ry + 5);
        ctx.stroke();
      }
      for (let x = 0; x < w; x += 16) {
        ctx.beginPath();
        ctx.moveTo(x + 0.5, ry);
        ctx.lineTo(x + 0.5, ry + 2.5);
        ctx.stroke();
      }
      const ly = ry + (small ? 16 : 18);
      label(t.received, sIn() / 2, ly, "center", 0.6);
      label(small ? t.handled : t.handledBy, (sIn() + sOut()) / 2, ly, "center", 0.85);
      label(t.delivered, (sOut() + w) / 2, ly, "center", 0.6);
    };

    const drawItem = (it: Item) => {
      const baseY = laneY(it.lane);
      if (it.x < sIn()) {
        // as received: disorder fades out as the item reaches the station
        const k = 1 - ease(Math.min(1, Math.max(0, it.x / sIn())));
        const wobble = Math.sin(it.phase + it.x * 0.03) * 6 * k;
        const y = baseY + it.dy * k + wobble;
        const s = 8 + (it.size - 8) * k;
        ctx.save();
        ctx.translate(it.x, y);
        ctx.rotate(it.rot * k);
        ctx.strokeStyle = `rgba(${GREY},${0.35 + 0.3 * (1 - k)})`;
        ctx.lineWidth = 1;
        ctx.strokeRect(-s / 2, -s / 2, s, s);
        if (it.flawed) {
          ctx.fillStyle = `rgba(${AMBER},0.85)`;
          ctx.fillRect(s / 2 - 3, -s / 2 - 1, 4, 4);
        }
        ctx.restore();
        return;
      }
      const y = baseY;
      if (it.x < review()) {
        ctx.strokeStyle = `rgba(${GREY},0.7)`;
        ctx.lineWidth = 1;
        ctx.strokeRect(it.x - 4, y - 4, 8, 8);
        if (it.flawed) {
          ctx.fillStyle = `rgba(${AMBER},0.9)`;
          ctx.fillRect(it.x + 1, y - 5, 4, 4);
        }
        return;
      }
      // reviewed: filled; verified: filled with a check
      const verified = it.x >= verify();
      ctx.fillStyle = verified ? `rgba(${CYAN},1)` : `rgba(${CYAN},0.55)`;
      ctx.beginPath();
      ctx.roundRect(it.x - 4.5, y - 4.5, 9, 9, 2);
      ctx.fill();
      if (verified) {
        // The check mark keeps its usual shape when the scene is mirrored.
        const m = rtl ? -1 : 1;
        ctx.strokeStyle = "rgba(8,14,26,0.95)";
        ctx.lineWidth = 1.4;
        ctx.beginPath();
        ctx.moveTo(it.x - 2.2 * m, y + 0.2);
        ctx.lineTo(it.x - 0.5 * m, y + 1.9);
        ctx.lineTo(it.x + 2.4 * m, y - 1.8);
        ctx.stroke();
      }
    };

    const step = (dt: number) => {
      scan += 0.012 * dt;
      for (let i = 0; i < arrivals.length; i++) arrivals[i] = (arrivals[i] ?? 0) * 0.93;
      drawFrame();
      for (const it of items) {
        const before = it.x;
        it.x += SPEED * dt;
        if (it.flawed && before < review() && it.x >= review()) {
          flashes.push({ x: it.x, y: laneY(it.lane), t: 1 });
          it.flawed = false;
        }
        if (it.x >= end()) {
          arrivals[it.lane] = 1;
          Object.assign(it, spawn(it.lane, it.x - Math.ceil((end() + GAP) / GAP) * GAP));
        }
        drawItem(it);
      }
      // a flagged item is corrected at Review: brief amber ring
      for (let i = flashes.length - 1; i >= 0; i--) {
        const f = flashes[i]!;
        f.t -= 0.035 * dt;
        if (f.t <= 0) {
          flashes.splice(i, 1);
          continue;
        }
        ctx.strokeStyle = `rgba(${AMBER},${f.t * 0.8})`;
        ctx.lineWidth = 1;
        const r = 7 + (1 - f.t) * 9;
        ctx.beginPath();
        ctx.roundRect(f.x - r, f.y - r, r * 2, r * 2, 3);
        ctx.stroke();
      }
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
  }, [reduced, rtl, t]);

  if (reduced) return <SignalField labels={t} mirror={rtl} />;

  return (
    <div ref={boxRef} className="signal-flow-box" aria-hidden="true">
      <canvas ref={canvasRef} className="signal-flow-canvas" />
    </div>
  );
}

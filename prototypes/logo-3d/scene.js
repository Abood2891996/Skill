// The JoDesx mark as one physical object: six fitted plates and a block of paper slips.
// Native scroll is the only clock. Every value below is a track along the page, readable in both directions.
import * as THREE from 'three';
import { SVGLoader } from './lib/SVGLoader.js';
import { RoundedBoxGeometry } from './lib/RoundedBoxGeometry.js';
import { toCreasedNormals } from './lib/BufferGeometryUtils.js';
import { makeStage } from './stage.js';

const canvas = document.getElementById('c'), root = document.documentElement;
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const { lerp, clamp, damp } = THREE.MathUtils;
const J = 'M10 5H16V31A12 12 0 0 1 4 43V37A6 6 0 0 0 10 31Z';
const D = 'M21 5H26A19 19 0 0 1 26 43H21V37H26A13 13 0 0 0 26 11H21Z';
const PLATES = 6, DEPTH = 0.15, STEP = 0.158, SLIPS = 40, CORE = { x: -0.05, y: 1.9, s: 0.6 };
const ease = (x, a, b) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * t * (t * (t * 6 - 15) + 10); };
const rnd = i => { const s = Math.sin(i * 127.1 + 11.7) * 43758.5453; return s - Math.floor(s); };

// Smooth curve through [position, value] points that never overshoots a value.
function track(k) {
  const n = k.length, x = k.map(a => a[0]), y = k.map(a => a[1]), d = [], m = [];
  for (let i = 0; i < n - 1; i++) d.push((y[i + 1] - y[i]) / (x[i + 1] - x[i]));
  for (let i = 0; i < n; i++) m.push(i === 0 ? 0 : i === n - 1 ? 0 : d[i - 1] * d[i] <= 0 ? 0 : 2 / (1 / d[i - 1] + 1 / d[i]));
  return v => {
    if (v <= x[0]) return y[0]; if (v >= x[n - 1]) return y[n - 1];
    let i = 0; while (v > x[i + 1]) i++;
    const h = x[i + 1] - x[i], t = (v - x[i]) / h, a = t * t, b = a * t;
    return (2 * b - 3 * a + 1) * y[i] + (b - 2 * a + t) * h * m[i] + (3 * a - 2 * b) * y[i + 1] + (b - a) * h * m[i + 1];
  };
}
const columns = rows => rows[0].slice(1).map((_, c) => track(rows.map(r => [r[0], r[c + 1]])));

/* Page position: chapter n is held on screen from 2n to 2n+1, and the page travels to the next from 2n+1 to 2n+2.
   0 opening · 2 requests · 4 six services · 6 quality · 8 the name.
   Camera rows: position, azimuth, mirrored azimuth, height angle, distance, look-at x y z, subject shift x y.
   The mirrored parts follow the reading direction. */
const WIDE = columns([
  [0.00, -30, 0, 5, 13.9, 0, 1.86, 0, -.215, -.02],
  [1.00, 16, 0, 9, 12.2, 0, 1.84, 0, -.205, -.02],
  [1.45, 2, 0, 11, 12.6, 0, 1.9, 0, -.04, 0],
  [2.00, -12, 0, 13, 7.5, .1, 1.9, 0, .25, 0],
  [2.36, 6, 0, 8, 10.4, .1, 1.95, 0, .225, 0],
  [2.66, 18, 0, 24, 8.4, .1, 1.9, 0, .235, 0],
  [3.00, 24, 0, 33, 7.6, .1, 1.85, 0, .25, 0],
  [4.00, 34, 0, 21, 17, 0, 1.7, 0, -.215, -.035],
  [4.50, 48, 0, 17, 15.4, 0, 1.8, 0, -.21, -.035],
  [5.00, 60, 0, 13, 15.6, 0, 1.85, 0, -.21, -.035],
  [6.00, 44, 0, 13, 9.9, .9, 2.1, 0, .2, 0],
  [6.25, 57, 0, 15, 7.9, 1.2, 2.25, 0, .2, 0],
  [6.47, 40, 0, 17, 10.8, 1.3, 2.05, 0, .2, 0],
  [6.69, 63, 0, 11, 7.2, 1.35, 2.3, 0, .215, 0],
  [7.00, 24, 0, 7, 12.8, .1, 1.9, 0, .185, 0],
  [7.52, 2, 0, 5, 10.6, .3, 1.9, 0, .2, 0],
  [8.02, -24, 0, 3, 10.4, 5.2, 1.75, 0, 0, .04],
  [8.32, -16, 0, 3, 11.4, 11.2, 1.7, 0, 0, .06],
  [8.72, 0, 0, 1, 35, 6.9, 1.9, 0, 0, .13],
  [9.00, 0, 0, 0, 36, 6.9, 1.9, 0, 0, .165]
]);
const TALL = columns([
  [0.00, -30, 0, 6, 25, 0, 1.9, 0, 0, .2],
  [1.00, 18, 0, 10, 23, 0, 1.9, 0, 0, .2],
  [2.00, -14, 0, 14, 10.5, -.05, 1.9, 0, 0, .2],
  [2.36, 6, 0, 8, 16, 0, 1.95, 0, 0, .2],
  [2.66, 20, 0, 26, 12.4, -.05, 1.9, 0, 0, .2],
  [3.00, 30, 0, 34, 10.6, -.05, 1.8, 0, 0, .2],
  [4.00, 34, 0, 22, 29, 0, 1.7, 0, 0, .235],
  [4.50, 48, 0, 18, 27, 0, 1.8, 0, 0, .235],
  [5.00, 60, 0, 14, 27, 0, 1.85, 0, 0, .235],
  [6.00, 44, 0, 13, 17, .6, 2.0, 0, 0, .19],
  [6.25, 57, 0, 15, 12.6, 1.1, 2.2, 0, 0, .19],
  [6.47, 40, 0, 17, 18, 1.2, 2.0, 0, 0, .19],
  [6.69, 64, 0, 11, 11.5, 1.2, 2.3, 0, 0, .19],
  [7.00, 24, 0, 7, 23, .1, 1.9, 0, 0, .19],
  [7.60, -10, 0, 4, 17, -.2, 1.0, 0, 0, .08],
  [8.00, -22, 0, 3, 15, -1.9, -1.7, 0, 0, .06],
  [8.32, -14, 0, 2, 15, 2.0, -1.9, 0, 0, .06],
  [8.72, 0, 0, 1, 38, 0, .5, 0, 0, .15],
  [9.00, 0, 0, 0, 39, 0, .5, 0, 0, .16]
]);
const T = {
  tone: track([[3.38, 0], [3.8, 1], [5.25, 1], [5.75, 0]]),                 // studio lights up for the services, down again after
  spread: track([[3.45, 0], [4.02, 1], [5.05, 1], [5.6, 0]]),              // plates apart
  raw: track([[5.5, 0], [5.95, 1]]),                                       // plates before finishing
  laser: track([[6.0, 0], [6.12, 1], [6.74, 1], [6.79, .0], [6.81, 1], [6.97, 1], [7.05, 0]]),
  laserAt: track([[6.12, -1.6], [6.3, 3.6], [6.36, 3.6], [6.44, 3.15], [6.74, 3.15], [6.795, -1.9], [6.815, -1.9], [6.97, 4.9], [7.05, 5.6]]),
  polish: track([[6.81, -2.2], [6.97, 4.9], [7.05, 6]]),
  drawer: track([[6.36, 0], [6.45, 1], [6.52, 1], [6.6, 0]]),              // one plate pulled out for review
  wall: track([[7.05, 0], [7.6, 1]]),
  env: track([[0, -.5], [1, .85], [2, .2], [3, 1.4], [4, .4], [5, 1.5], [6, 2.1], [6.8, 2.6], [7, 3.3], [8, 4.2], [9, 5.4]]),
  key: track([[0, 690], [1, 690], [2, 600], [3, 620], [3.75, 520], [5.25, 520], [5.8, 260], [6.78, 250], [6.84, 700], [7.6, 640], [9, 640]]),
  fill: track([[0, .32], [3.3, .36], [3.75, 1.5], [5.25, 1.5], [5.8, .2], [6.8, .2], [7, .34], [9, .42]]),
  fixed: track([[1.1, 0], [1.9, 1], [3.1, 1], [3.9, 0]]),                   // the slips scene keeps its text on the left in both languages
  fov: track([[8.3, 24], [8.8, 8], [9, 7]]),                               // long lens at the end, so the name has its exact flat proportions
  lens: track([[0, .011], [1, .012], [2, .02], [3, .024], [4, .013], [5, .013], [6, .02], [7, .012], [7.6, .022], [8.4, .02], [8.75, 0]])
};

let renderer;
try {
  renderer = new THREE.WebGLRenderer({ canvas, antialias: false, alpha: false, powerPreference: 'high-performance' });
  start().catch(fail);
} catch (e) { fail(e); }
function fail(e) { console.warn('3D off:', e); root.classList.add('no3d'); window.jd.ready?.(); }

function studio() {                                  // large soft boxes and black flags, the way polished metal is photographed
  const s = new THREE.Scene(); s.background = new THREE.Color(0x0a101c);
  const box = (w, h, x, y, z, c, i) => {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ color: new THREE.Color(c).multiplyScalar(i), side: THREE.DoubleSide }));
    m.position.set(x, y, z); m.lookAt(0, 1, 0); s.add(m);
  };
  box(9, 5, -4, 9, 4, 0xfff3e4, 7); box(2.4, 10, -9, 3, 3, 0xffffff, 6.5); box(1.1, 11, 8.5, 3, 4, 0xe9f1ff, 9);
  box(.5, 11, 5.4, 3, 8.5, 0xffffff, 7); box(10, 1.2, 0, 5, -9, 0xdbe7ff, 5); box(6, 7, 9, 2, -7, 0x8ea6cf, 1.2); box(14, 3, 0, -5, 6, 0x223152, 1.6); box(8, 6, 1, 2, 12, 0x5b6f95, .9);
  const pm = new THREE.PMREMGenerator(renderer), t = pm.fromScene(s, .015).texture; pm.dispose(); return t;
}

const cv = (w, h, f) => { const c = document.createElement('canvas'); c.width = w; c.height = h; f(c.getContext('2d'), w, h); return c; };
function noiseTex(size, sx, sy, passes) {            // tiling noise: cloudy for stone, streaked for brushed metal
  const c = cv(size, size, x => {
    x.fillStyle = '#808080'; x.fillRect(0, 0, size, size);
    let seed = 7; const r = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
    passes.forEach(([n, w, h, a]) => { for (let i = 0; i < n; i++) {
      const v = r() > .5 ? 255 : 0, px = r() * size, py = r() * size, ww = w * (.4 + r()) * sx, hh = h * (.4 + r()) * sy;
      x.fillStyle = `rgba(${v},${v},${v},${a * r()})`;
      for (const ox of [0, -size]) for (const oy of [0, -size]) x.fillRect(px + ox, py + oy, ww, hh);
    } });
  });
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.anisotropy = 8; return t;
}

function shapesOf(d) { return SVGLoader.createShapes(new SVGLoader().parse(`<svg xmlns="http://www.w3.org/2000/svg"><path d="${d}"/></svg>`).paths[0]); }
function solid(shape, scale, ox, oy, depth, bevel, curve = 40) {
  let g = new THREE.ExtrudeGeometry(shape, { depth: (depth - bevel * 2) / scale, curveSegments: curve, bevelEnabled: true, bevelThickness: bevel / scale, bevelSize: bevel / scale, bevelOffset: -bevel / scale, bevelSegments: 3 });
  g.translate(ox, oy, -(depth - bevel * 2) / scale / 2); g.scale(scale, -scale, scale);
  if (g.index) g = g.toNonIndexed();
  for (const n of ['position', 'normal', 'uv']) {    // y was flipped, so turn the faces back out
    const a = g.attributes[n], s = a.itemSize, v = a.array;
    for (let i = 0; i < v.length; i += s * 3) for (let q = 0; q < s; q++) { const t = v[i + s + q]; v[i + s + q] = v[i + 2 * s + q]; v[i + 2 * s + q] = t; }
  }
  g = toCreasedNormals(g, .5);
  const P = g.attributes.position, N = g.attributes.normal;   // the large faces are perfectly flat, so say so
  for (let i = 0; i < P.count; i += 3) if (Math.abs(P.getZ(i) - P.getZ(i + 1)) < 1e-6 && Math.abs(P.getZ(i) - P.getZ(i + 2)) < 1e-6) for (let q = 0; q < 3; q++) N.setXYZ(i + q, 0, 0, Math.sign(P.getZ(i)));
  return g;
}

// Shared by every plate: the inspection line, and the finish it leaves behind.
const FX = { uLine: { value: 0 }, uAt: { value: 0 }, uRaw: { value: 0 }, uPol: { value: 9 } };
function finish(mat) {
  mat.onBeforeCompile = s => {
    Object.assign(s.uniforms, FX);
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vJd;').replace('#include <project_vertex>', '#include <project_vertex>\nvJd=(modelMatrix*vec4(transformed,1.)).xyz;');
    s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 vJd;uniform float uLine,uAt,uRaw,uPol;')
      .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>
        float jdS=vJd.y+vJd.x*.85; float jdRaw=uRaw*smoothstep(-.03,.03,jdS-uPol);
        roughnessFactor=mix(roughnessFactor,.62+.3*(roughnessFactor-.3),jdRaw); diffuseColor.rgb*=mix(vec3(1.),vec3(.47,.5,.56),jdRaw);`)
      .replace('#include <emissivemap_fragment>', `#include <emissivemap_fragment>
        float jdD=abs(jdS-uAt); totalEmissiveRadiance+=vec3(.82,.97,1.)*uLine*(2.6*smoothstep(.013,.006,jdD)+.16*exp(-jdD*jdD*160.)+.035*exp(-jdD*jdD*9.));`);
  };
  return mat;
}

function slipAtlas(lang) {                           // four faces: call, message, file, violet cover
  const words = lang === 'ar' ? ['مكالمة', 'رسالة', 'ملف'] : ['Call', 'Message', 'File'];
  const icon = [
    'M22 16.9v3a2 2 0 0 1-2.2 2A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7l.9 3.2a2 2 0 0 1-.5 2.1L8.100 10.3a16 16 0 0 0 6 6l1.300-1.300a2 2 0 0 1 2.100-.5l3.200.9a2 2 0 0 1 1.300 1.500z',
    'M3 5h18v13H9l-5 4v-4H3z', 'M14 2H5v20h14V7zM14 2v5h5M8.500 12h7M8.500 16h7'];
  return cv(2048, 512, x => {
    x.fillStyle = '#f6f4ef'; x.fillRect(0, 0, 1536, 512); x.fillStyle = '#6A5CF6'; x.fillRect(1536, 0, 512, 512);
    words.forEach((w, i) => {
      x.save(); x.translate(i * 512, 0);
      const rtl = lang === 'ar', e = rtl ? 452 : 60;
      x.fillStyle = '#10192b'; x.font = '700 74px Plex, Instrument, sans-serif'; x.textAlign = rtl ? 'right' : 'left'; x.direction = rtl ? 'rtl' : 'ltr'; x.fillText(w, e, 128);
      x.save(); x.translate(rtl ? 60 : 380, 58); x.scale(3, 3); x.lineWidth = 2; x.lineJoin = x.lineCap = 'round'; x.strokeStyle = '#10192b'; x.stroke(new Path2D(icon[i])); x.restore();
      x.strokeStyle = '#b9bfcc'; x.lineWidth = 3;
      for (let n = 0; n < 4; n++) { const y = 232 + n * 62, len = [392, 392, 392, 210][n]; x.beginPath(); x.moveTo(rtl ? 452 : 60, y); x.lineTo(rtl ? 452 - len : 60 + len, y); x.stroke(); }
      x.restore();
    });
  });
}

async function start() {
  const small = Math.min(innerWidth, innerHeight) < 600;
  let dpr = Math.min(devicePixelRatio, small ? 1.6 : 1.6);
  renderer.toneMapping = THREE.NeutralToneMapping; renderer.toneMappingExposure = 1;
  renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFShadowMap; renderer.shadowMap.autoUpdate = false;
  await document.fonts?.load('700 74px Plex', 'مكالمة').catch(() => {});

  const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(24, 1, .5, 240);
  scene.environment = studio();
  const stone = noiseTex(512, 1, 1, [[260, 90, 90, .1], [900, 26, 26, .12], [5200, 3, 3, .3]]);
  const stage = makeStage(renderer, scene, small, stone);

  const key = new THREE.SpotLight(0xfff5ea, 300, 90, .42, .9, 2); key.castShadow = true;
  key.shadow.mapSize.set(small ? 1024 : 2048, small ? 1024 : 2048); key.shadow.radius = small ? 3 : 5; key.shadow.bias = -.0003; key.shadow.normalBias = .018; key.shadow.camera.near = 4; key.shadow.camera.far = 60;
  const rim = new THREE.DirectionalLight(0xcfdcff, 1.1); rim.position.set(6, 5, -7);
  const fill = new THREE.HemisphereLight(0xeaf1ff, 0x2a3550, .3);
  scene.add(key, key.target, rim, fill);

  // --- plates ---
  const brushed = noiseTex(512, 1, 1, [[9000, 1, 420, .1], [5000, 1, 140, .08]]); brushed.repeat.set(.2, .03);
  const grain = noiseTex(256, 1, 1, [[9000, 1.500, 1.500, .4]]); grain.repeat.set(.16, .16);
  const mark = new THREE.Group(); scene.add(mark);
  const mesh = (geo, mat, parent) => { const m = new THREE.Mesh(geo, mat); m.castShadow = m.receiveShadow = true; parent.add(m); return m; };
  const metal = finish(new THREE.MeshPhysicalMaterial({ color: 0x3fdcee, emissive: 0x0f7f8c, emissiveIntensity: .32, metalness: .2, roughness: .38, roughnessMap: brushed, bumpMap: brushed, bumpScale: .06, clearcoat: .3, clearcoatRoughness: .35 }));
  const ceramic = finish(new THREE.MeshPhysicalMaterial({ color: 0xf2f5fa, metalness: 0, roughness: .42, bumpMap: grain, bumpScale: .12, clearcoat: .55, clearcoatRoughness: .22 }));
  const gJ = solid(shapesOf(J)[0], .1, -24.5, -43, DEPTH, .014), gD = solid(shapesOf(D)[0], .1, -24.5, -43, DEPTH, .014);
  const plates = Array.from({ length: PLATES }, (_, i) => { const g = new THREE.Group(); mark.add(g); return { g, j: mesh(gJ, metal, g), d: mesh(gD, ceramic, g), z: (PLATES - 1) / 2 - i, dx: (rnd(i * 3 + 5) - .5) * .17 + (i % 2 ? .035 : -.035), ry: (rnd(i + 21) - .5) * .05 }; });

  // --- the violet square: a block of paper slips on a steel pin ---
  const steel = new THREE.MeshStandardMaterial({ color: 0x3b4454, metalness: 1, roughness: .3 });
  const pin = mesh(new THREE.CylinderGeometry(.013, .013, 1, 12), steel, mark), tray = mesh(new RoundedBoxGeometry(.6, .012, .6, 2, .004), steel, mark);
  tray.position.set(CORE.x, CORE.y - CORE.s / 2 - .007, 0);
  const TH = CORE.s / SLIPS, gs = new THREE.BoxGeometry(CORE.s, TH, CORE.s, 10, 1, 10);
  { const uv = gs.attributes.uv, nr = gs.attributes.normal, face = new Float32Array(uv.count);
    for (let i = 0; i < uv.count; i++) { const y = nr.getY(i);
      if (y > .5) face[i] = 1; else if (y < -.5) uv.setXY(i, .01, .02); else uv.setXY(i, 3.5, .5); }
    gs.setAttribute('aFace', new THREE.BufferAttribute(face, 1)); }
  const kind = new Float32Array(SLIPS), bend = new Float32Array(SLIPS), shut = new Float32Array(SLIPS), air = [];
  for (let i = 0; i < SLIPS; i++) kind[i] = i === SLIPS - 1 ? 3 : i % 3;
  gs.setAttribute('aKind', new THREE.InstancedBufferAttribute(kind, 1)); const aBend = new THREE.InstancedBufferAttribute(bend, 1); gs.setAttribute('aBend', aBend);
  const aShut = new THREE.InstancedBufferAttribute(shut, 1); gs.setAttribute('aShut', aShut);
  const paperTex = new THREE.CanvasTexture(slipAtlas('ar')); paperTex.colorSpace = THREE.SRGBColorSpace; paperTex.anisotropy = 8;
  const paper = new THREE.MeshStandardMaterial({ map: paperTex, roughness: .78, metalness: 0 });
  paper.onBeforeCompile = s => {
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nattribute float aFace,aKind,aBend,aShut;')
      .replace('#include <uv_vertex>', '#include <uv_vertex>\nvMapUv=aShut>.5?vec2(.875,.5):vec2((uv.x+aFace*aKind)*.25,uv.y);')
      .replace('#include <beginnormal_vertex>', '#include <beginnormal_vertex>\nif(abs(normal.y)>.5)objectNormal=normalize(vec3(-2.*aBend*(position.x+position.z*.4),1.,-.8*aBend*(position.x+position.z*.4))*sign(normal.y));')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nfloat jq=position.x+position.z*.4;transformed.y+=aBend*jq*jq;');
  };
  const slips = new THREE.InstancedMesh(gs, paper, SLIPS); slips.castShadow = slips.receiveShadow = true;
  for (let i = 0; i < SLIPS; i++) slips.setColorAt(i, new THREE.Color().setScalar(i === SLIPS - 1 ? 1 : .92 + (i % 2) * .05 + rnd(i + 70) * .03)); slips.frustumCulled = false; mark.add(slips);
  const slot = Array.from({ length: SLIPS }, (_, i) => {
    const r = n => rnd(i * 7.3 + n), near = i % 9 === 4;
    return { y: CORE.y - CORE.s / 2 + (i + .5) * TH, 
      px: r(4), py: .35 + r(5) * 3.5, pz: near ? 3.4 + r(6) * 1.6 : -2.6 + r(6) * 4.6, rx: (r(7) - .5) * 2.6, ry: (r(8) - .5) * 5, rz: (r(9) - .5) * 2.2, f: .5 + r(10), b: (r(11) - .35) * .55, near };
  });

  // --- the name, exact lockup proportions ---
  const letters = [], word = new THREE.Group(); scene.add(word);
  const paint = new THREE.MeshPhysicalMaterial({ vertexColors: true, color: 0xffffff, roughness: .4, metalness: .1, clearcoat: .5, clearcoatRoughness: .25, bumpMap: grain, bumpScale: .1 });
  const src = (await (await fetch('logo.svg')).text()).match(/<path[^>]*d="M[^"]+"/g).slice(-2).map(s => s.match(/ d="([^"]+)"/)[1]);
  const cA = new THREE.Color(0x35d6e8), cB = new THREE.Color(0x786bff), cW = new THREE.Color(0xf2f5fa), tmp = new THREE.Color();
  src.forEach((d, part) => shapesOf(d).forEach(sh => {
    const g = solid(sh, 1 / 27.4737, 0, 0, .42, .02, 24), n = g.attributes.position, col = new Float32Array(n.count * 3);
    for (let i = 0; i < n.count; i++) (part ? tmp.copy(cW) : tmp.lerpColors(cA, cB, clamp(n.getX(i) * 27.4737 / 100.9, 0, 1))).toArray(col, i * 3);
    g.setAttribute('color', new THREE.BufferAttribute(col, 3)); letters.push(mesh(g, paint, word));
  }));

  /* page position */
  const secs = [...document.querySelectorAll('main>section')];
  let W = 1, H = 1, tall = false, at = [], rig = WIDE, sized = '';
  function measure() {
    const r = canvas.getBoundingClientRect(); W = r.width; H = r.height; tall = W <= 820; rig = tall ? TALL : WIDE;
    const size = `${W}x${H}x${dpr}`;                   // phones fire resize whenever the address bar hides
    if (size !== sized) { sized = size; renderer.setPixelRatio(dpr); renderer.setSize(W, H, false); cam.aspect = W / H; cam.updateProjectionMatrix(); stage.size(Math.round(W * dpr), Math.round(H * dpr)); }
    const max = root.scrollHeight - innerHeight; at = [];
    secs.forEach((s, i) => { at.push(Math.min(s.offsetTop, max), i === secs.length - 1 ? max : s.offsetTop + s.offsetHeight - innerHeight); });
  }
  function where(y) { let i = 0; while (i < at.length - 2 && y > at[i + 1]) i++; return i + clamp((y - at[i]) / Math.max(1, at[i + 1] - at[i]), 0, 1); }
  addEventListener('resize', measure); new ResizeObserver(measure).observe(document.querySelector('main')); measure();
  window.jd.where = () => where(scrollY); window.jd.yOf = g => { const i = Math.min(at.length - 2, Math.floor(g)); return lerp(at[i], at[i + 1], g - i); };

  let mx = 0, my = 0, px = 0, py = 0;
  if (matchMedia('(hover:hover)').matches) addEventListener('pointermove', e => { mx = e.clientX / innerWidth - .5; my = e.clientY / innerHeight - .5; }, { passive: true });

  const dir = new THREE.Vector3(), tgt = new THREE.Vector3(), o = new THREE.Object3D(), q0 = new THREE.Quaternion(), q1 = new THREE.Quaternion(), eu = new THREE.Euler(), v0 = new THREE.Vector3(), v1 = new THREE.Vector3();
  const COMPOSED = [0, 1, 2.96, 3, 4.5, 5, 6.98, 7, 9, 9];                // resting frames for people who prefer less motion
  let g = where(scrollY), side = window.jd.rtl ? 1 : -1, clock = 0, last = 0, intro = calm.matches || scrollY > 40 ? 1 : 0, slow = 0, n = 0, quality = 2, langNow = 'ar', act = 0;

  function draw(now) {
    const dt = Math.min((now - last) / 1000 || .016, .05), still = calm.matches; last = now;
    if (!still) clock += dt;
    const want = where(scrollY);
    g = still ? COMPOSED[Math.floor(want)] : window.jd.hold ?? damp(g, want, 5.5, dt);
    intro = still ? 1 : Math.min(1, intro + dt / 2.6);
    side = still ? (window.jd.rtl ? 1 : -1) : damp(side, window.jd.rtl ? 1 : -1, 5, dt);
    px = damp(px, still ? 0 : mx, 3, dt); py = damp(py, still ? 0 : my, 3, dt);
    if (langNow !== root.lang) { langNow = root.lang; paperTex.image = slipAtlas(langNow); paperTex.needsUpdate = true; }
    const open = ease(intro, .05, 1), tone = T.tone(g);

    // camera
    const [az, am, el, ds, tx, ty, tz, sx, sy0] = rig.map(f => f(g)), short = tall ? clamp(780 / H, 1, 1.24) : 1, sy = sy0 + (short - 1) * .22;
    const free = 1 - ease(g, 8.4, 8.8), hand = lerp(side, 1, T.fixed(g)), fov = T.fov(g);
    if (cam.fov !== fov) { cam.fov = fov; cam.updateProjectionMatrix(); }
    const a = (az + am * side + (px * 9 + Math.sin(clock * .21) * 1.3) * free - (1 - open) * 16) * Math.PI / 180;
    const e = Math.max(.6, el - py * 4 * free + (1 - open) * 5) * Math.PI / 180;
    const back = ds * Math.tan(Math.PI / 15) / Math.tan(fov * Math.PI / 360) * (tall ? Math.max(1, .49 / cam.aspect) * (1 + (short - 1) * 1.15) : Math.max(1, (g > 7.4 ? 1.62 : 1.5) / cam.aspect));
    dir.set(Math.sin(a) * Math.cos(e), Math.sin(e), Math.cos(a) * Math.cos(e));
    tgt.set(tx, ty, tz); cam.position.copy(tgt).addScaledVector(dir, back); cam.position.y = Math.max(cam.position.y, tall && g > 7.5 ? -9 : .25); cam.lookAt(tgt);
    cam.setViewOffset(W, H, -sx * hand * W, sy * H, W, H); cam.updateMatrixWorld();

    // light: the key follows the subject; the reflections turn as the page moves
    const wl = T.wall(g), U = stage.U;
    const away = ease(g, 8.3, 8.8);
    key.position.set(tx - 6.5 + wl * 1.5 - away * 5, ty + 9.5 - wl * 2.5 + away * 5, 8.5 + wl * 6 + away * 15); key.target.position.set(tx * .9, lerp(1.5, ty, wl), 0);
    key.angle = lerp(lerp(.36, .42, wl), .62, away); key.intensity = T.key(g) * open * key.position.distanceToSquared(key.target.position) / 210;
    rim.intensity = lerp(1.1, .5, tone) * open * (1 - wl * .85); fill.intensity = T.fill(g) * lerp(.3, 1, open);
    scene.environmentRotation.set(0, T.env(g) + px * .5 + (1 - open) * -1.6, 0); scene.environmentIntensity = lerp(.62, 1.05, tone) * lerp(.12, 1, open) * lerp(1, .55, ease(g, 5.6, 6) * (1 - ease(g, 6.8, 7)));
    U.uTone.value = tone; U.uC.value.set(.5 + sx * hand, .5 + sy + .04); U.uConX.value = clamp(tx, -1, 1) * (1 - wl);
    U.uPool.value.set(lerp(tx * .5, tx, wl), lerp(.4, ty + .3, wl), lerp(.055, lerp(.045, .012, away), wl), open * lerp(1, .32, ease(g, 5.6, 6) * (1 - ease(g, 6.8, 7))) * (1 + wl * .5));
    U.uFloor.value = 1 - ease(g, 7.05, 7.5); U.uWall.value = wl; stage.floor.visible = U.uFloor.value > .002; stage.wall.visible = wl > .002;
    stage.lens.uniforms.uFade.value = lerp(.0, 1, ease(intro, 0, .35));

    // plates
    const sp = T.spread(g), raw = T.raw(g), dr = T.drawer(g), first = (1 - open) * .5;
    FX.uLine.value = still ? 0 : T.laser(g); FX.uAt.value = T.laserAt(g); FX.uRaw.value = still ? 0 : raw; FX.uPol.value = T.polish(g);
    metal.emissiveIntensity = .32 * (1 - tone * .7) * open * (1 - .6 * T.raw(g) * (1 - ease(g, 6.82, 6.97))); metal.color.setHex(0x3fdcee).lerp(tmp.setHex(0x12a9bd), tone);
    const svc = window.jd.active;
    plates.forEach((p, i) => {
      const up = still ? +(svc === i) * sp : (ease(g, 4 + i / 6 - .035, 4 + i / 6 + .045) - ease(g, 4 + (i + 1) / 6 - .035, 4 + (i + 1) / 6 + (i === 5 ? .16 : .045)));
      const off = still ? 0 : ease(g, 5.6, 5.95) * (1 - ease(g, 6.6 + i * .018, 6.66 + i * .018));
      p.g.position.set(p.dx * off, up * .44, p.z * (STEP + sp * .56 + first * .5) + up * .04);
      p.g.rotation.y = p.ry * off + up * (still ? 0 : lerp(-.2, .24, clamp((g - 4) * 6 - i, 0, 1)));   // the plate in question turns slowly while it is being read
      p.d.position.x = i === 2 ? dr * 1.5 : 0;
    });

    // pin runs to the floor and shows only when the plates part
    pin.visible = tray.visible = g < 7.9;
    const low = Math.max(sp, first) > .01 ? 0 : .3; pin.scale.y = 1.6 - low; pin.position.set(CORE.x, low + (1.6 - low) / 2 - .01, 0);

    // slips: they lift off, hang in the air, then land one by one in their own place
    const loose = g > 2.02 && g < 3 && !still;
    for (let i = 0; i < SLIPS; i++) {
      const s = slot[i], k = i / (SLIPS - 1), out = loose ? ease(g, 2.03 + (1 - k) * .13, 2.24 + (1 - k) * .13) : 0, home = loose ? ease(g, 2.46 + k * .35, 2.6 + k * .35) : 1, f = out * (1 - home);
      const spanX = tall ? lerp(-1.7, 1.7, s.px) : (s.near ? lerp(.7, 1.9, s.px) : lerp(-.75, 3.4, s.px)), w = clock * .35 * s.f + i;
      v0.set(CORE.x, s.y, 0);
      v1.set(spanX, tall ? (s.near ? 1.9 : 1) + (s.py - .35) * (s.near ? .4 : .72) : s.py, s.near ? s.pz : s.pz).add(o.position.set(Math.sin(w) * .1, Math.sin(w * 1.3) * .13, Math.cos(w) * .1));
      const lift = Math.sin(Math.min(1, f) * Math.PI) * (home > 0 ? .95 : .55);
      o.position.lerpVectors(v0, v1, f); o.position.y += lift;
      q0.setFromEuler(eu.set(0, 0, 0)); q1.setFromEuler(eu.set(.55 + s.rx + Math.sin(w * .9) * .22, s.ry * .35 + w * .12, s.rz + Math.cos(w * .8) * .18));
      o.quaternion.slerpQuaternions(q0, q1, Math.min(1, f * 1.15)); o.scale.setScalar(1); o.updateMatrix(); slips.setMatrixAt(i, o.matrix);
      bend[i] = s.b * f; air[i] = f;
    }
    for (let i = 0; i < SLIPS - 1; i++) shut[i] = +(air[i] < 1e-4 && air[i + 1] < 1e-4);   // faces pressed together are never seen
    aShut.needsUpdate = true;
    slips.instanceMatrix.needsUpdate = true; aBend.needsUpdate = true;

    // name
    word.visible = g > 7.02;
    if (tall) { word.scale.setScalar(27.4737 * .0202991); word.position.set(-3.4063, -2.777, -.3); } else { word.scale.setScalar(1); word.position.set(3.647, .59, -.26); }

    stage.lens.uniforms.focus.value = cam.position.distanceTo(v0.set(lerp(tx, 0, .3), ty, g > 4 && g < 5 ? (plates[clamp(Math.floor((g - 4) * 6), 0, 5)].g.position.z * .7) : .35)); stage.lens.uniforms.ap.value = quality > 1 ? T.lens(g) * (small ? .7 : 1) : 0;
    stage.lens.uniforms.uT.value = still ? 0 : (n % 60) * 1.7;
    stage.render(cam, [], quality);
    window.jd.tone?.(tone > .2);

    // weaker devices: drop resolution first, then lens blur, then reflections
    if (++n > 50 && dt > .028) { if (++slow > 24) { slow = 0; if (dpr > 1.05) dpr = Math.max(1, dpr - .25); else if (quality > 0 && !window.jd.hold) quality--; measure(); } } else slow = Math.max(0, slow - .5);
  }
  await renderer.compileAsync(scene, cam);
  renderer.setAnimationLoop(draw); draw(performance.now());
  document.addEventListener('visibilitychange', () => { last = performance.now(); renderer.setAnimationLoop(document.hidden ? null : draw); });
  canvas.addEventListener('webglcontextlost', () => fail('context lost'));
  // for checks: render one exact page position
  window.jd.at = (v, start = 1) => { renderer.setAnimationLoop(null); window.jd.hold = v; g = v; intro = start; clock = 3; side = window.jd.rtl ? 1 : -1; draw(performance.now()); };
  root.classList.add('on3d'); window.jd.ready?.();
}

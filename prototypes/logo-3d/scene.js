// The JoDesx logo as one solid object on a dark, reflecting floor. Native scroll is the only clock.
import * as THREE from 'three';
import { SVGLoader } from './lib/SVGLoader.js';
import { RoundedBoxGeometry } from './lib/RoundedBoxGeometry.js';
import { toCreasedNormals } from './lib/BufferGeometryUtils.js';
import { Reflector } from './lib/Reflector.js';

const canvas = document.getElementById('c'), root = document.documentElement;
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const { lerp, clamp, smoothstep, damp } = THREE.MathUtils;
const CYAN = 0x35d6e8, VIOLET = 0x786bff;
const J = 'M10 5H16V31A12 12 0 0 1 4 43V37A6 6 0 0 0 10 31Z';
const D = 'M21 5H26A19 19 0 0 1 26 43H21V37H26A13 13 0 0 0 26 11H21Z';
const CORE = V(-0.05, 1.9, 0);      // the violet square
const GATE = V(0.86, 1.9, 0);       // free part of the opening in the D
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

/* Page position g: chapter n is held on screen from 2n to 2n+1 and the page travels to the next from 2n+1 to 2n+2.
   0 opening, 2 requests, 4 six services, 6 quality, 8 the name (after the ordinary page content).
   Camera rows: g, azimuth, height angle, distance, look-at x y z, subject shift x y. */
const WIDE = columns([
  [0.00, -21, 4.4, 10.4, 0, 1.76, 0, -.21, 0],
  [1.00, -9, 6, 10, 0, 1.8, 0, -.21, 0],
  [1.50, 3, 10, 9.6, .1, 1.85, 0, .06, 0],
  [2.00, 13, 12, 8.7, .1, 1.86, 0, .215, -.01],
  [2.60, 8, 15, 7.7, .1, 1.95, 0, .22, 0],
  [3.00, 3, 17, 8, .1, 1.92, 0, .22, 0],
  [4.00, -9, 25, 14.2, 0, 1.05, 1.5, -.215, -.035],
  [5.00, 7, 22, 13.8, 0, 1.05, 1.5, -.215, -.035],
  [6.00, -27, 10, 11.4, .1, 1.72, .2, .205, 0],
  [7.00, -38, 6, 10.8, .1, 1.78, .3, .215, 0],
  [8.00, -24, 4, 11, 5.4, 1.9, 0, 0, .1],
  [8.45, -11, 3, 17, 6.8, 1.9, 0, 0, .13],
  [8.80, 0, 0, 27, 6.9, 1.9, 0, 0, .165],
  [9.00, 0, 0, 27, 6.9, 1.9, 0, 0, .165]
]);
const TALL = columns([
  [0.00, -19, 4.6, 17.4, 0, 1.8, 0, 0, .17],
  [1.00, -8, 6, 17, 0, 1.8, 0, 0, .17],
  [2.00, 10, 12, 13.6, .1, 1.9, 0, 0, .185],
  [3.00, 3, 16, 12, .1, 1.95, 0, 0, .19],
  [4.00, -7, 34, 25.6, 0, 1.1, 2.1, 0, .19],
  [5.00, 6, 32, 25.2, 0, 1.1, 2.1, 0, .19],
  [6.00, -28, 9, 17.8, .25, 1.8, .2, 0, .185],
  [7.00, -38, 6, 17.2, .25, 1.8, .2, 0, .185],
  [8.00, -18, 3, 22, 0, .9, 0, 0, .14],
  [8.45, -8, 2, 28, 0, .6, 0, 0, .135],
  [8.80, 0, 0, 30, 0, .5, 0, 0, .135],
  [9.00, 0, 0, 30, 0, .5, 0, 0, .135]
]);
const FIXED = track([[1.15, 0], [1.9, 1], [3.1, 1], [3.85, 0]]);          // the requests scene keeps its text on the left in both languages
const LENS = track([[8.2, 32], [8.8, 8], [9, 8]]);                       // long lens at the end: the name in its exact flat proportions
const REST = [0, 2.5, 4.5, 6.5, 9];                                       // one composed frame per chapter for people who prefer less motion

/* Requests waiting in the air: x y z, turn x y z. They go into the square in this order. */
const AIR = [
  [.62, 3.2, .9, .16, -.5, .2], [1.42, 2.55, 1.5, -.2, .46, -.12], [-.5, 3.42, .85, .24, .5, -.24], [1.72, 3.38, .9, .2, -.62, .26],
  [.55, 1.02, 1.8, -.34, .42, .14], [1.62, 1.62, 1.3, .1, -.56, -.18], [1.2, .55, 1, -.3, .5, -.24], [1.95, .9, .8, -.12, -.66, .2],
  [-.6, .72, 1.5, -.36, .5, .12], [2.1, 2.4, .85, .16, -.44, -.16]
];
const CARD = { w: .52, h: .385, t: .012 };

let renderer;
try {
  renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
  start().catch(fail);
} catch (e) { fail(e); }
function fail(e) { console.warn('3D off:', e); root.classList.add('no3d'); }

function studio() {                 // soft boxes, as in a product photo
  const s = new THREE.Scene();
  s.background = new THREE.Color(0x070c17);
  const box = (w, h, p, c, i) => {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ color: new THREE.Color(c).multiplyScalar(i), side: THREE.DoubleSide }));
    m.position.copy(p); m.lookAt(0, 1, 0); s.add(m);
  };
  box(7, 3, V(-3, 8, 3), 0xffffff, 9);
  box(1.4, 8, V(-8, 3, 2), 0xdff4ff, 7);
  box(1, 8, V(8, 3, -1), 0xcfd6ff, 8);
  box(9, 1, V(0, 4, -9), 0xffffff, 4);
  box(12, 5, V(0, 1, 11), 0x31415f, 1.4);
  const pm = new THREE.PMREMGenerator(renderer), t = pm.fromScene(s, 0.03).texture;
  pm.dispose();
  return t;
}

function shapesOf(d) {
  const p = new SVGLoader().parse(`<svg xmlns="http://www.w3.org/2000/svg"><path d="${d}"/></svg>`).paths[0];
  return SVGLoader.createShapes(p);
}
function solid(shape, scale, ox, oy, depth, bevel) {
  const g = new THREE.ExtrudeGeometry(shape, { depth: depth / scale, curveSegments: 40, bevelEnabled: true, bevelThickness: bevel / scale, bevelSize: bevel / scale, bevelOffset: -bevel / scale, bevelSegments: 5 });
  g.translate(ox, oy, -depth / scale / 2);
  g.scale(scale, -scale, scale);    // SVG y points down
  const idx = g.index;              // flipping one axis turns faces inside out, so turn them back
  const flip = a => { for (let i = 0; i < a.length; i += 9) for (let n = 0; n < 3; n++) { const t = a[i + 3 + n]; a[i + 3 + n] = a[i + 6 + n]; a[i + 6 + n] = t; } };
  if (!idx) { flip(g.attributes.position.array); flip(g.attributes.normal.array); }
  return toCreasedNormals(g, 0.55);
}

function floor(small) {
  const f = new Reflector(new THREE.CircleGeometry(26, 64), {
    textureWidth: small ? 384 : 900, textureHeight: small ? 640 : 620, multisample: small ? 0 : 4,
    shader: {
      name: 'Floor',
      uniforms: { color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null } },
      vertexShader: 'uniform mat4 textureMatrix;varying vec4 vUv;varying vec3 vP;void main(){vUv=textureMatrix*vec4(position,1.);vP=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
      fragmentShader: `uniform sampler2D tDiffuse;varying vec4 vUv;varying vec3 vP;
        void main(){
          vec2 u=vUv.xy/vUv.w;vec4 s=vec4(0.);float t=0.;
          for(int i=-3;i<=3;i++)for(int j=-3;j<=3;j++){float w=exp(-float(i*i+j*j)*.16);vec2 q=u+vec2(float(i)*.0022,float(j)*.0034);vec2 m=smoothstep(vec2(0.),vec2(.04),q)*smoothstep(vec2(1.),vec2(.96),q);s+=texture2D(tDiffuse,q)*w*m.x*m.y;t+=w;}
          s/=t;
          float r=length(vP.xy);
          float pool=exp(-r*r*.03);
          vec3 base=vec3(.010,.019,.042)*pool;
          vec3 col=base+s.rgb*.34;
          gl_FragColor=vec4(col,clamp(max(pool*.75,s.a*.5)*smoothstep(26.,9.,r),0.,1.));
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
        }`
    }
  });
  f.material.transparent = true;
  f.rotation.x = -Math.PI / 2;
  return f;
}

async function iconTexture(svg) {
  const img = new Image();
  img.src = 'data:image/svg+xml,' + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="-7 -7 38 38" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${svg}</svg>`);
  await img.decode();
  const c = document.createElement('canvas'); c.width = c.height = 256;
  c.getContext('2d').drawImage(img, 0, 0, 256, 256);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  return t;
}

function cardAtlas(lang) {           // three printed slips: call, message, file
  const words = lang === 'ar' ? ['مكالمة', 'رسالة', 'ملف'] : ['Call', 'Message', 'File'], rtl = lang === 'ar';
  const c = document.createElement('canvas'); c.width = 1536; c.height = 379; const x = c.getContext('2d');
  x.fillStyle = '#fbfaf7'; x.fillRect(0, 0, 1536, 379);
  words.forEach((w, i) => {
    x.save(); x.translate(i * 512, 0); x.fillStyle = x.strokeStyle = '#10192b';
    x.font = `700 ${rtl ? 118 : 96}px Plex, Instrument, sans-serif`; x.textAlign = rtl ? 'right' : 'left'; x.direction = rtl ? 'rtl' : 'ltr'; x.fillText(w, rtl ? 462 : 50, 168);
    x.strokeStyle = '#c3c9d5'; x.lineWidth = 7; x.lineCap = 'round';
    [412, 250].forEach((len, n) => { const y = 252 + n * 58; x.beginPath(); x.moveTo(rtl ? 462 : 50, y); x.lineTo(rtl ? 462 - len : 50 + len, y); x.stroke(); });
    x.restore();
  });
  return c;
}

async function start() {
  const small = Math.min(innerWidth, innerHeight) < 600;
  let dpr = Math.min(devicePixelRatio, 1.75);
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.05;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  await Promise.all([document.fonts?.load('700 90px Plex', 'مكالمة'), document.fonts?.load('700 90px Instrument', 'Call')]).catch(() => {});

  const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(32, 1, 0.5, 240);
  scene.environment = studio();
  const key = new THREE.SpotLight(0xffffff, 190, 0, 0.5, 0.8, 2);
  key.castShadow = true; key.shadow.mapSize.setScalar(small ? 1024 : 2048); key.shadow.bias = -0.0004; key.shadow.normalBias = 0.02; key.shadow.camera.near = 3;
  const rim = new THREE.DirectionalLight(0xe4ecff, 1.5); rim.position.set(5, 4, -6);
  const inner = new THREE.PointLight(VIOLET, 9, 5, 2); inner.position.set(CORE.x, CORE.y, 0.1);
  const fill = new THREE.DirectionalLight(0xffffff, 0.9); fill.position.set(-3, 4, 9);
  scene.add(key, key.target, rim, fill, inner);

  // --- the logo ---
  const mark = new THREE.Group(); scene.add(mark);
  const add = (geo, mat, parent = mark) => { const m = new THREE.Mesh(geo, mat); m.castShadow = m.receiveShadow = true; parent.add(m); return m; };
  const matJ = new THREE.MeshPhysicalMaterial({ color: 0x32d8ea, emissive: 0x06343b, metalness: 0.3, roughness: 0.26, clearcoat: 1, clearcoatRoughness: 0.12 });
  const matD = new THREE.MeshPhysicalMaterial({ color: 0xe9edf4, metalness: 0.05, roughness: 0.34, clearcoat: 0.8, clearcoatRoughness: 0.18 });
  const matV = new THREE.MeshPhysicalMaterial({ color: VIOLET, emissive: 0x4a38f0, emissiveIntensity: 0.6, roughness: 0.2, clearcoat: 1, clearcoatRoughness: 0.08 });
  add(solid(shapesOf(J)[0], 0.1, -24.5, -43, 0.95, 0.055), matJ);
  add(solid(shapesOf(D)[0], 0.1, -24.5, -43, 0.95, 0.055), matD);
  const core = new THREE.Group(); mark.add(core);
  add(new RoundedBoxGeometry(0.6, 0.6, 0.6, 5, 0.055), matV, core);
  const slot = new THREE.Mesh(new THREE.BoxGeometry(CARD.w + .025, .004, .034), new THREE.MeshBasicMaterial({ color: 0x0c0a2a })); slot.position.y = .3; core.add(slot);

  // --- the name, in the exact proportions of the logo file ---
  const WORD = (await (await fetch('logo.svg')).text()).match(/<path[^>]*d="M[^"]+"/g).slice(-2).map(s => s.match(/ d="([^"]+)"/)[1]);
  const word = new THREE.Group(); scene.add(word);
  const matW = matD.clone(); matW.vertexColors = true; matW.color.set(0xffffff);
  const cA = new THREE.Color(CYAN), cB = new THREE.Color(VIOLET), cW = new THREE.Color(0xe9edf4), col = new THREE.Color();
  WORD.forEach((d, part) => shapesOf(d).forEach(sh => {
    const g = solid(sh, 1 / 27.4737, 0, 0, 0.5, 0.03), n = g.attributes.position, c = new Float32Array(n.count * 3);
    for (let i = 0; i < n.count; i++) (part ? col.copy(cW) : col.lerpColors(cA, cB, clamp(n.getX(i) * 27.4737 / 100.9, 0, 1))).toArray(c, i * 3);
    g.setAttribute('color', new THREE.BufferAttribute(c, 3)); add(g, matW, word);
  }));
  const wall = new THREE.Mesh(new THREE.PlaneGeometry(160, 90), new THREE.MeshStandardMaterial({ color: 0x24324f, roughness: .92 })); wall.position.z = -.5; wall.receiveShadow = true; scene.add(wall);

  // --- six service blocks, each with the icon used in the list ---
  const maps = await Promise.all(window.jd.icons.map(iconTexture));
  const blocks = maps.map(map => {
    const g = new THREE.Group();
    const body = add(new RoundedBoxGeometry(0.86, 0.86, 0.86, 5, 0.08), new THREE.MeshPhysicalMaterial({ color: 0x1c2a45, metalness: 0.35, roughness: 0.32, clearcoat: 1, clearcoatRoughness: 0.15, emissive: CYAN, emissiveIntensity: 0 }), g);
    const face = new THREE.MeshBasicMaterial({ map, transparent: true, toneMapped: false, depthWrite: false });
    const f = new THREE.Mesh(new THREE.PlaneGeometry(0.86, 0.86), face); f.position.z = 0.433; g.add(f);
    g.userData = { body, face, on: 0 }; scene.add(g);
    return g;
  });

  // --- requests: printed slips ---
  const paperTex = new THREE.CanvasTexture(cardAtlas(root.lang)); paperTex.colorSpace = THREE.SRGBColorSpace; paperTex.anisotropy = 8;
  const gc = new THREE.BoxGeometry(CARD.w, CARD.h, CARD.t, 12, 1, 1);
  { const uv = gc.attributes.uv, nr = gc.attributes.normal, face = new Float32Array(uv.count);
    for (let i = 0; i < uv.count; i++) { if (Math.abs(nr.getZ(i)) > .5) face[i] = 1; else uv.setXY(i, .02, .03); }
    gc.setAttribute('aFace', new THREE.BufferAttribute(face, 1)); }
  const bend = new THREE.InstancedBufferAttribute(new Float32Array(AIR.length), 1);
  gc.setAttribute('aKind', new THREE.InstancedBufferAttribute(new Float32Array(AIR.map((_, i) => i % 3)), 1)); gc.setAttribute('aBend', bend);
  const paper = new THREE.MeshStandardMaterial({ map: paperTex, roughness: .7 });
  paper.onBeforeCompile = s => {
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nattribute float aFace,aKind,aBend;')
      .replace('#include <uv_vertex>', '#include <uv_vertex>\nvMapUv=vec2((uv.x+aFace*aKind)/3.,uv.y);')
      .replace('#include <beginnormal_vertex>', '#include <beginnormal_vertex>\nif(abs(normal.z)>.5)objectNormal=normalize(vec3(-2.*aBend*position.x,0.,1.)*sign(normal.z));')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\ntransformed.z+=aBend*position.x*position.x;');
  };
  const slips = new THREE.InstancedMesh(gc, paper, AIR.length); slips.castShadow = slips.receiveShadow = true; slips.frustumCulled = false; scene.add(slips);

  // --- quality: loose work goes through the D and comes out lined up ---
  const M = 14;
  const units = new THREE.InstancedMesh(new RoundedBoxGeometry(0.44, 0.44, 0.44, 4, 0.045), new THREE.MeshPhysicalMaterial({ roughness: 0.28, metalness: 0.2, clearcoat: 1 }), M);
  units.frustumCulled = false; units.castShadow = true; scene.add(units);
  const grey = new THREE.Color(0x71829f), cy = new THREE.Color(CYAN), o = new THREE.Object3D();
  const ground = floor(small); scene.add(ground);

  /* page position */
  const secs = [...document.querySelectorAll('.chapter')], rest = document.querySelector('.rest'), end = document.querySelector('.end');
  let W = 1, H = 1, tall = false, at = [], rig = WIDE, sized = '';
  function measure() {
    const r = canvas.getBoundingClientRect(); W = r.width; H = r.height; tall = W <= 820; rig = tall ? TALL : WIDE;
    const size = `${W}x${H}x${dpr}`;                     // phones fire resize whenever the address bar hides
    if (size !== sized) { sized = size; renderer.setPixelRatio(dpr); renderer.setSize(W, H, false); cam.aspect = W / H; }
    at = secs.flatMap(s => [s.offsetTop, s.offsetTop + s.offsetHeight - innerHeight]);
    at.push(end.offsetTop - innerHeight, end.offsetTop + end.offsetHeight - innerHeight);
  }
  function where(y) {
    let i = 0; while (i < at.length - 2 && y > at[i + 1]) i++;
    if (i === 7) return y < (at[7] + at[8]) / 2 ? 7 : 8;   // the page content covers the stage here
    return i + clamp((y - at[i]) / Math.max(1, at[i + 1] - at[i]), 0, 1);
  }
  addEventListener('resize', measure); new ResizeObserver(measure).observe(document.querySelector('main')); measure();
  window.jd.where = () => where(scrollY); window.jd.yOf = g => { const i = Math.min(at.length - 2, Math.floor(g)); return lerp(at[i], at[i + 1], g - i); };

  let mx = 0, my = 0, px = 0, py = 0;
  if (matchMedia('(hover:hover)').matches) addEventListener('pointermove', e => { mx = e.clientX / innerWidth - .5; my = e.clientY / innerHeight - .5; }, { passive: true });

  const tgt = V(0, 0, 0), dir = V(0, 0, 0), p0 = V(0, 0, 0), p1 = V(0, 0, 0), eu = new THREE.Euler(), q0 = new THREE.Quaternion(), q1 = new THREE.Quaternion();
  let g = where(scrollY), side = window.jd.rtl ? 1 : -1, clock = 0, last = 0, intro = calm.matches || scrollY > 40 ? 1 : 0, slow = 0, frames = 0, lang = root.lang;

  function draw(now) {
    const dt = Math.min((now - last) / 1000 || 0.016, 0.05), still = calm.matches, hold = window.jd.hold; last = now;
    const want = hold ?? where(scrollY), r = rest.getBoundingClientRect();
    if (hold === undefined && r.top <= 0 && r.bottom >= innerHeight) { g = want; return; }   // nothing of the stage is visible
    if (!still) clock += dt;
    g = still ? REST[Math.min(4, Math.round(want / 2 - .25))] : Math.abs(want - g) > 3 ? want : damp(g, want, 7, dt);
    intro = still ? 1 : Math.min(1, intro + dt / 1.7);
    const e = 1 - Math.pow(1 - intro, 4), sign = g > 7.5;
    side = still ? (window.jd.rtl ? 1 : -1) : damp(side, window.jd.rtl ? 1 : -1, 6, dt);
    px = damp(px, still ? 0 : mx, 4, dt); py = damp(py, still ? 0 : my, 4, dt);
    if (lang !== root.lang) { lang = root.lang; paperTex.image = cardAtlas(lang); paperTex.needsUpdate = true; }

    // camera
    const [az, el, ds, tx, ty, tz, sx, sy0] = rig.map(f => f(g)), short = tall ? clamp(780 / H, 1, 1.24) : 1, sy = sy0 + (short - 1) * .22;
    const free = 1 - ease(g, 8.3, 8.8), hand = lerp(side, 1, FIXED(g)); cam.fov = LENS(g);
    const a = (az + (px * 8 + Math.sin(clock * .3) * 1.1) * free) * Math.PI / 180, h = Math.max(0, el - py * 3.5 * free + (1 - e) * 6) * Math.PI / 180;
    const back = (ds + (1 - e) * 4) * Math.tan(Math.PI * 16 / 180) / Math.tan(cam.fov * Math.PI / 360) * (tall ? Math.max(1, .49 / cam.aspect) * (1 + (short - 1) * 1.1) : Math.max(1, 1.62 / cam.aspect));
    dir.set(Math.sin(a) * Math.cos(h), Math.sin(h), Math.cos(a) * Math.cos(h)); tgt.set(tx, ty, tz);
    cam.position.copy(tgt).addScaledVector(dir, back); cam.lookAt(tgt);
    cam.setViewOffset(W, H, -sx * hand * W, sy * H, W, H);

    // light
    key.position.set(sign ? tx - 9 : -4.5, sign ? ty + 11 : 8, sign ? 24 : 5); key.target.position.set(sign ? tx : 0, sign ? ty : 1.4, 0);
    key.angle = sign ? .5 : .5; key.intensity = (sign ? 2.5 : 2.15) * key.position.distanceToSquared(key.target.position);
    fill.intensity = sign ? .55 : .9; rim.visible = !sign; scene.environmentIntensity = sign ? .5 : .8;
    scene.environmentRotation.y = sign ? 0 : Math.min(g, 7) * .16;       // highlights travel over the logo as the page moves
    wall.visible = word.visible = sign; ground.visible = !sign;

    // the square, and the requests it takes in
    let gulp = 0;
    const loose = g > 1.05 && g < 3.02 && !still || still && g === 2.5; slips.visible = loose; slot.visible = g > .6 && g < 3.8;
    if (loose) {
      AIR.forEach((s, i) => {
        const n = AIR.length, come = ease(g, 1.42 + i * .022, 1.84 + i * .022), t0 = 2.1 + i / n * .74, over = ease(g, t0, t0 + .13), down = ease(g, t0 + .115, t0 + .19), w = clock * .5 + i * 2.1;
        p0.set(tall ? s[0] * .62 - .1 : s[0], tall ? 1.95 + (s[1] - 1.95) * .92 : s[1], s[2]);
        p0.x += (1 - come) * (4.5 + rnd(i) * 2); p0.y += (1 - come) * (rnd(i + 9) - .3) * 3 + Math.sin(w) * .05; p0.z -= (1 - come) * 3;
        p1.set(CORE.x, CORE.y + .3 + CARD.h / 2 + .16 - down * (CARD.h + .16 + .06), 0);
        o.position.lerpVectors(p0, p1, over); o.position.y += Math.sin(over * Math.PI) * .28; o.position.z = lerp(p0.z + Math.sin(over * Math.PI) * .2, 0, ease(over, .55, 1));   // around the front of the D, never through it
        q0.setFromEuler(eu.set(s[3] + Math.sin(w * .8) * .07, s[4] + Math.cos(w * .7) * .1, s[5] + Math.sin(w * .6) * .05)); q1.identity();
        o.quaternion.slerpQuaternions(q0, q1, over); o.scale.setScalar(down >= 1 ? 0 : 1); o.updateMatrix(); slips.setMatrixAt(i, o.matrix);
        bend.array[i] = (rnd(i + 40) - .35) * 1.5 * (1 - over);
        gulp = Math.max(gulp, smoothstep(g, t0 + .13, t0 + .185) * (1 - smoothstep(g, t0 + .19, t0 + .26)));
      });
      slips.instanceMatrix.needsUpdate = bend.needsUpdate = true;
    }
    core.position.set(CORE.x, CORE.y + (1 - e) * 2.4 - gulp * .025, 0);
    matV.emissiveIntensity = .5 + gulp * .5; inner.intensity = (sign ? 0 : 5.5 + gulp * 9) * e;
    mark.position.y = tall && sign ? 1.75 : 0;
    if (tall) { word.scale.setScalar(.5577); word.position.set(-3.4063, -1.027, -.36); } else { word.scale.setScalar(1); word.position.set(3.647, .59, -.25); }

    // the six blocks come out of the square and stand clear of the logo
    const out = g > 3 && g < 6, away = g > 5 ? 1 - ease(g, 5.03, 5.55) : 1;
    blocks.forEach((b, n) => {
      const q = out ? ease(g, 3.2 + n * .03, 3.8 + n * .03) * away : 0, d = b.userData, c = tall ? (n % 3 - 1) * -side : 0, row = n < 3 ? 0 : 1;
      d.on = still ? +(window.jd.active === n) : damp(d.on, window.jd.active === n ? 1 : 0, 9, dt);
      b.visible = q > .002; if (!b.visible) return;
      const th = (n - 2.5) * -side * .52, fx = tall ? c * 1.36 : Math.sin(th) * 3.15, fz = tall ? 2.95 + row * 1.85 : 1.25 + Math.cos(th) * 2.35;
      b.position.set(lerp(CORE.x, fx, q), lerp(CORE.y, .44 + d.on * .3, q) + Math.sin(q * Math.PI) * .7, lerp(0, fz, q));
      b.scale.setScalar(lerp(.3, 1, q)); b.rotation.set(d.on * -.2, (1 - q) * 2.4 * -side + (tall ? 0 : th * .35), 0);
      d.body.material.emissiveIntensity = d.on * .62; d.face.color.setHex(0x9fb0cc).lerp(col.setHex(0xffffff), d.on);
    });

    // loose work lines up as it passes through the D
    const s3 = ease(g, 5.6, 6) * (sign ? 0 : 1); units.visible = s3 > .002;
    if (units.visible) {
      const reach = tall ? 9.1 : lerp(6.9, 9.1, (side + 1) / 2);         // in English the text is on that side, so the line ends sooner
      for (let n = 0; n < M; n++) {
        const t = ((n + clock * .5) % M) / M, z = -4.6 + t * reach, before = smoothstep(-z, .2, 2.6);
        o.position.set(GATE.x + (rnd(n) - .5) * 1.2 * before + Math.max(0, -z - .2) * .56, GATE.y + (rnd(n + 31) - .5) * 2.7 * before, z);
        o.rotation.set(before * (rnd(n + 3) - .5) * 3, before * (rnd(n + 5) - .5) * 3, 0);
        o.scale.setScalar(s3 * smoothstep(t, 0, .1) * (1 - smoothstep(t, .88, 1))); o.updateMatrix(); units.setMatrixAt(n, o.matrix);
        units.setColorAt(n, col.lerpColors(grey, cy, smoothstep(z, -.3, .3)));
      }
      units.instanceMatrix.needsUpdate = units.instanceColor.needsUpdate = true;
    }

    renderer.render(scene, cam);
    // weaker devices: lower the resolution instead of dropping frames
    if (++frames > 40 && dt > 0.03 && dpr > 1) { if (++slow > 30) { dpr = Math.max(1, dpr - 0.3); slow = 0; measure(); } } else slow = Math.max(0, slow - 1);
  }
  await renderer.compileAsync(scene, cam);
  renderer.setAnimationLoop(draw); draw(performance.now());
  document.addEventListener('visibilitychange', () => { last = performance.now(); renderer.setAnimationLoop(document.hidden ? null : draw); });
  canvas.addEventListener('webglcontextlost', () => fail('context lost'));
  // for checks: render one exact page position
  window.jd.at = (v, from = 1) => { renderer.setAnimationLoop(null); window.jd.hold = v; g = v; intro = from; clock = 3; side = window.jd.rtl ? 1 : -1; blocks.forEach((b, n) => { b.userData.on = +(window.jd.active === n); }); draw(performance.now()); };
  root.classList.add('on3d');
}

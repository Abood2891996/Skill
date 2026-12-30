// The JoDesx mark as a 3D object. Scroll position picks the camera; nothing hijacks the scroll.
import * as THREE from 'three';
import { SVGLoader } from './lib/SVGLoader.js';
import { RoundedBoxGeometry } from './lib/RoundedBoxGeometry.js';
import { toCreasedNormals } from './lib/BufferGeometryUtils.js';
import { Reflector } from './lib/Reflector.js';

const canvas = document.getElementById('c');
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const { lerp, clamp, smoothstep, damp } = THREE.MathUtils;
const CYAN = 0x35d6e8, WHITE = 0xf4f7fb, VIOLET = 0x786bff;
const J = 'M10 5H16V31A12 12 0 0 1 4 43V37A6 6 0 0 0 10 31Z';
const D = 'M21 5H26A19 19 0 0 1 26 43H21V37H26A13 13 0 0 0 26 11H21Z';
const CORE = V(-0.05, 1.9, 0);      // where the violet square sits
const GATE = V(0.62, 1.9, 0);       // middle of the opening in the D

let renderer;
try {
  renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance' });
  start().catch(fail);
} catch (e) { fail(e); }
function fail(e) { console.warn('3D off:', e); document.documentElement.classList.add('no3d'); }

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

async function start() {
  const small = Math.min(innerWidth, innerHeight) < 600;
  let dpr = Math.min(devicePixelRatio, small ? 1.6 : 1.75);
  renderer.setPixelRatio(dpr);
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.05;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(32, 1, 0.1, 90);
  scene.environment = studio();
  scene.environmentIntensity = 0.8;

  const key = new THREE.SpotLight(0xffffff, 190, 30, 0.5, 0.8, 2);
  key.position.set(-4.5, 8, 5); key.target.position.set(0, 1.4, 0);
  key.castShadow = true; key.shadow.mapSize.set(1024, 1024); key.shadow.bias = -0.0004; key.shadow.normalBias = 0.02;
  const rim = new THREE.DirectionalLight(0xe4ecff, 1.5); rim.position.set(5, 4, -6);
  const inner = new THREE.PointLight(VIOLET, 9, 5, 2); inner.position.copy(CORE); inner.position.z = 0.1;
  const fill = new THREE.DirectionalLight(0xffffff, 0.9); fill.position.set(-3, 4, 9);
  scene.add(key, key.target, rim, fill, inner);

  // --- the mark ---
  const mark = new THREE.Group(); scene.add(mark);
  const add = (geo, mat, parent = mark) => { const m = new THREE.Mesh(geo, mat); m.castShadow = m.receiveShadow = true; parent.add(m); return m; };
  const matJ = new THREE.MeshPhysicalMaterial({ color: 0x32d8ea, emissive: 0x06343b, metalness: 0.3, roughness: 0.26, clearcoat: 1, clearcoatRoughness: 0.12 });
  const matD = new THREE.MeshPhysicalMaterial({ color: 0xe6ebf3, metalness: 0.05, roughness: 0.34, clearcoat: 0.8, clearcoatRoughness: 0.18 });
  const matV = new THREE.MeshPhysicalMaterial({ color: VIOLET, emissive: 0x4a38f0, emissiveIntensity: 0.6, roughness: 0.2, clearcoat: 1, clearcoatRoughness: 0.08 });
  add(solid(shapesOf(J)[0], 0.1, -24.5, -43, 0.95, 0.055), matJ);
  add(solid(shapesOf(D)[0], 0.1, -24.5, -43, 0.95, 0.055), matD);
  const core = add(new RoundedBoxGeometry(0.6, 0.6, 0.6, 5, 0.055), matV);
  core.position.copy(CORE);

  // --- the name, exact lockup proportions, stands up in the last scene ---
  const WORD = (await (await fetch('logo.svg')).text()).match(/<path[^>]*d="M1[^"]+"|<path[^>]*d="M[^"]+"/g).slice(-2).map(s => s.match(/ d="([^"]+)"/)[1]);
  const word = new THREE.Group(); scene.add(word);
  const letters = [];
  const matW = matD.clone(); matW.vertexColors = true; matW.color.set(0xffffff);
  const a = new THREE.Color(CYAN), b = new THREE.Color(VIOLET), w = new THREE.Color(0xe6ebf3), tmp = new THREE.Color();
  WORD.forEach((d, part) => shapesOf(d).forEach(sh => {
    const g = solid(sh, 1 / 27.4737, 0, 0, 0.7, 0.035), n = g.attributes.position, col = new Float32Array(n.count * 3);
    for (let i = 0; i < n.count; i++) (part ? tmp.copy(w) : tmp.lerpColors(a, b, clamp(n.getX(i) * 27.4737 / 100.9, 0, 1))).toArray(col, i * 3);
    g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    g.computeBoundingBox();
    const m = add(g, matW, word); m.userData.x = g.boundingBox.min.x; letters.push(m);
  }));
  letters.sort((p, q) => p.userData.x - q.userData.x);

  // --- six service blocks ---
  const maps = await Promise.all(window.jd.icons.map(iconTexture));
  const blocks = maps.map(map => {
    const g = new THREE.Group();
    const body = add(new RoundedBoxGeometry(0.86, 0.86, 0.86, 5, 0.08), new THREE.MeshPhysicalMaterial({ color: 0x1c2a45, metalness: 0.35, roughness: 0.32, clearcoat: 1, clearcoatRoughness: 0.15, emissive: CYAN, emissiveIntensity: 0 }), g);
    const face = new THREE.MeshBasicMaterial({ map, transparent: true, toneMapped: false, depthWrite: false });
    const f = new THREE.Mesh(new THREE.PlaneGeometry(0.86, 0.86), face); f.position.z = 0.433; g.add(f);
    const t = new THREE.Mesh(f.geometry, face); t.rotation.x = -Math.PI / 2; t.position.y = 0.433; g.add(t);
    g.userData = { body, face, on: 0 }; scene.add(g);
    return g;
  });

  // --- requests arriving (scene 2) and work passing the check (scene 4) ---
  const N = small ? 34 : 60, M = 15;
  const bit = new RoundedBoxGeometry(0.2, 0.2, 0.2, 3, 0.03), unit = new RoundedBoxGeometry(0.46, 0.46, 0.46, 4, 0.045);
  const bits = new THREE.InstancedMesh(bit, new THREE.MeshStandardMaterial({ roughness: 0.4, metalness: 0.2 }), N);
  const units = new THREE.InstancedMesh(unit, new THREE.MeshPhysicalMaterial({ roughness: 0.28, metalness: 0.2, clearcoat: 1 }), M);
  bits.frustumCulled = units.frustumCulled = false; units.castShadow = true;
  scene.add(bits, units);
  const rnd = i => { const s = Math.sin(i * 127.1 + 11.7) * 43758.5453; return s - Math.floor(s); };
  const seeds = Array.from({ length: N }, (_, i) => ({ t: i / N, x: (rnd(i) - .5) * 9, y: rnd(i + 99) * 5.5 - 1.6, z: -7 - rnd(i + 7) * 3, r: rnd(i + 55) * 6 }));
  const grey = new THREE.Color(0x71829f), cy = new THREE.Color(CYAN), vi = new THREE.Color(VIOLET), col = new THREE.Color();
  const o = new THREE.Object3D();

  scene.add(floor(small));

  // --- camera stops. x shifts the subject away from the text and mirrors with the language, unless fixed ---
  const wide = [
    { p: V(-3.6, 2.5, 9.6), t: V(0, 1.75, 0), x: 0.21, y: 0 },
    { p: V(-1.5, 2.5, 4.1), t: V(-0.02, 1.95, 0), x: -0.33, y: 0, fixed: true },
    { p: V(-2.6, 6.0, 11.6), t: V(0, 1.25, 1.4), x: 0.21, y: 0 },
    { p: V(5.6, 3.0, 7.4), t: V(0.5, 1.7, 0.3), x: -0.19, y: 0 },
    { p: V(6.0, 2.6, 33), t: V(6.8, 1.9, 0), x: 0, y: 0.15 }
  ];
  const tall = [
    { p: V(-5.4, 3.1, 16.6), t: V(0, 1.8, 0), x: 0, y: 0.15 },
    { p: V(-1.8, 2.7, 6.4), t: V(0, 1.95, 0), x: 0, y: 0.19 },
    { p: V(-2.8, 10.2, 20), t: V(0, 1.2, 1.6), x: 0, y: 0.235 },
    { p: V(7.6, 4.0, 13.4), t: V(0.5, 1.75, 0.2), x: 0, y: 0.17 },
    { p: V(-1.4, 3.4, 25), t: V(0, 2.6, 0), x: 0, y: 0.17 }
  ];

  const secs = [...document.querySelectorAll('section')];
  let W = 0, H = 0, stops = [], isTall = false, marks = [];
  function measure() {
    const r = canvas.getBoundingClientRect(); W = r.width; H = r.height;
    renderer.setSize(W, H, false);
    cam.aspect = W / H; isTall = W <= 820;
    marks = isTall ? tall : wide;
    const max = document.documentElement.scrollHeight - innerHeight;
    // a stop is reached when its text is in the reading position
    stops = secs.map((s, i) => { const y = s.offsetTop + s.offsetHeight - innerHeight; return i ? Math.min(isTall ? y : s.offsetTop + s.offsetHeight / 2 - innerHeight / 2, max) : 0; });
    stops[4] = max;
  }
  function target() {
    const y = scrollY; let i = 0;
    while (i < 3 && y > stops[i + 1]) i++;
    const f = clamp((y - stops[i]) / (stops[i + 1] - stops[i] || 1), 0, 1);
    return i + smoothstep(f, 0.14, 0.86);
  }
  addEventListener('resize', measure); new ResizeObserver(measure).observe(document.querySelector('main'));
  measure();

  let mx = 0, my = 0, px = 0, py = 0;
  if (matchMedia('(hover:hover)').matches) addEventListener('pointermove', e => { mx = e.clientX / innerWidth - .5; my = e.clientY / innerHeight - .5; });

  const bell = (k, c, w = 0.8) => smoothstep(1 - Math.abs(k - c) / w, 0, 1);
  const pos = V(0, 0, 0), tgt = V(0, 0, 0);
  let k = target(), side = window.jd.rtl ? -1 : 1, clock = 0, last = 0, intro = calm.matches ? 1 : 0, slow = 0, frames = 0;

  function draw(now) {
    const dt = Math.min((now - last) / 1000 || 0.016, 0.05); last = now;
    const still = calm.matches;
    if (!still) clock += dt;
    const want = target();
    k = still ? Math.round(want) : damp(k, want, 7, dt);
    intro = still ? 1 : Math.min(1, intro + dt / 1.7);
    const e = 1 - Math.pow(1 - intro, 4);
    side = still ? (window.jd.rtl ? -1 : 1) : damp(side, window.jd.rtl ? -1 : 1, 6, dt);
    px = damp(px, still ? 0 : mx, 4, dt); py = damp(py, still ? 0 : my, 4, dt);

    // camera
    const i = Math.min(3, Math.floor(k)), f = k - i, A = marks[i], B = marks[i + 1];
    pos.lerpVectors(A.p, B.p, f); tgt.lerpVectors(A.t, B.t, f);
    const arc = Math.sin(f * Math.PI);                       // move around the logo, not through it
    pos.addScaledVector(V(0, 0.35, 1.2), arc * (i < 3 ? 1 : 0));
    const near = 1 - bell(k, 1) * 0.6;
    pos.x += px * 1.4 * near + Math.sin(clock * 0.35) * 0.22 * near; pos.y -= py * 0.6 * near;
    pos.z += (1 - e) * 4; pos.y += (1 - e) * 1.6;
    if (!isTall) pos.sub(tgt).multiplyScalar(Math.max(1, 1.62 / cam.aspect)).add(tgt);   // narrow windows step back
    cam.position.copy(pos); cam.lookAt(tgt);
    const shift = m => m.fixed ? m.x : m.x * -side;
    cam.setViewOffset(W, H, lerp(shift(A), shift(B), f) * W, lerp(A.y, B.y, f) * H, W, H);

    // mark
    const end = smoothstep(k, 3.15, 4);
    core.position.y = CORE.y + (1 - e) * 2.4;
    const busy = bell(k, 1);
    const beat = still ? 0 : Math.pow(0.5 + 0.5 * Math.sin(clock * 3.2), 3);
    fill.intensity = 0.9 + end * 1.6;
    matV.emissiveIntensity = 0.45 + busy * (0.15 + beat * 0.6);
    inner.intensity = (5.5 + busy * (4 + beat * 7)) * e;
    core.rotation.y = busy * Math.sin(clock * 0.8) * 0.12;
    mark.position.y = isTall ? end * 1.75 : 0;

    // name
    word.visible = k > 3.1;
    if (isTall) { word.scale.setScalar(0.42); word.position.set(-2.55, 0.05, 0.4); }
    else { word.scale.setScalar(1); word.position.set(3.647, 0.59, 0); }
    letters.forEach((m, n) => {
      const q = smoothstep(end, 0.25 + n * 0.07, 0.6 + n * 0.07);
      m.position.y = (1 - q) * -4; m.visible = q > 0.01;
    });

    // six blocks come out of the violet square
    const s2 = bell(k, 2, 0.85);
    blocks.forEach((g, n) => {
      const c = n % 3 - 1, row = n < 3 ? 0 : 1;
      const q = smoothstep(s2, n * 0.05, 0.7 + n * 0.05), d = g.userData;
      d.on = still ? +(window.jd.active === n) : damp(d.on, window.jd.active === n ? 1 : 0, 9, dt);
      const dir = side;                                       // reading order follows the language
      g.visible = q > 0.01;
      g.position.set(lerp(CORE.x, c * 1.28 * dir, q), lerp(CORE.y, 0.44 + d.on * 0.34, q) + Math.sin(q * Math.PI) * 0.5, lerp(0, 1.7 + row * 1.6, q));
      g.scale.setScalar(lerp(0.3, 1, q)); g.rotation.y = (1 - q) * 2.4 + d.on * -0.22;
      d.body.material.emissiveIntensity = d.on * 0.62;
      d.face.color.setHex(0x9fb0cc).lerp(col.setHex(0xffffff), d.on);
    });

    // requests fly in and are taken in by the square
    bits.visible = busy > 0.01;
    if (bits.visible) {
      seeds.forEach((s, n) => {
        const t = (s.t + clock * 0.085) % 1, q = t * t * (3 - 2 * t), sw = Math.sin(t * Math.PI) * 0.5;
        o.position.set(lerp(s.x, CORE.x, q) + Math.sin(s.r + t * 5) * sw, lerp(s.y + 1.6, CORE.y, q) + Math.cos(s.r + t * 4) * sw * .6, lerp(s.z, 0, t));
        o.rotation.set(s.r * (1 - q), s.r * 1.7 * (1 - q), 0);
        o.scale.setScalar(busy * smoothstep(t, 0, 0.15) * (0.55 + rnd(n) * 0.9));
        o.updateMatrix(); bits.setMatrixAt(n, o.matrix);
        bits.setColorAt(n, col.lerpColors(grey, vi, smoothstep(t, 0.72, 0.98)));
      });
      bits.instanceMatrix.needsUpdate = bits.instanceColor.needsUpdate = true;
    }

    // work lines up as it passes through the D
    const s3 = bell(k, 3, 0.8);
    units.visible = s3 > 0.01;
    if (units.visible) {
      for (let n = 0; n < M; n++) {
        const t = ((n + clock * 0.55) % M) / M, z = -7 + t * 13, before = smoothstep(-z, 0.15, 3.2);
        o.position.set(GATE.x + (rnd(n) - .5) * 2.2 * before, GATE.y + (rnd(n + 31) - .5) * 1.9 * before, z);
        o.rotation.set(before * rnd(n + 3) * 3, before * rnd(n + 5) * 3, 0);
        o.scale.setScalar(s3 * smoothstep(t, 0, 0.12) * (1 - smoothstep(z, 1.7, 3.3)));
        o.updateMatrix(); units.setMatrixAt(n, o.matrix);
        units.setColorAt(n, col.lerpColors(grey, cy, smoothstep(z, -0.35, 0.35)));
      }
      units.instanceMatrix.needsUpdate = units.instanceColor.needsUpdate = true;
    }

    renderer.render(scene, cam);
    // weaker phones: lower the resolution instead of dropping frames
    if (++frames > 40 && dt > 0.03 && dpr > 1) { if (++slow > 30) { dpr = Math.max(1, dpr - 0.3); renderer.setPixelRatio(dpr); renderer.setSize(W, H, false); slow = 0; } } else slow = Math.max(0, slow - 1);
  }
  // for checks: jump to a scene without waiting
  window.jd.jump = v => { k = v; intro = 1; };
  await renderer.compileAsync(scene, cam);
  renderer.setAnimationLoop(draw);
  document.addEventListener('visibilitychange', () => renderer.setAnimationLoop(document.hidden ? null : draw));
  canvas.classList.add('on');
}

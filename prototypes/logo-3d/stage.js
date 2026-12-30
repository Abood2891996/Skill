// The photo studio: backdrop, floor reflection, contact shadow and the camera lens.
import * as THREE from 'three';

// One backdrop formula shared by background, floor and wall, so no edge between them is ever visible.
const BACKDROP = `
uniform vec2 uRes; uniform vec2 uC; uniform float uTone;
vec3 backdrop(){
  vec2 u=gl_FragCoord.xy/uRes; vec2 q=(u-uC)*vec2(min(uRes.x/uRes.y,1.6),1.);
  float r=length(q);
  vec3 dark=mix(vec3(.026,.038,.066),vec3(.0052,.0085,.0165),smoothstep(0.,.95,r));
  vec3 light=mix(vec3(.88,.905,.94),vec3(.56,.62,.71),smoothstep(.1,1.15,r));
  return mix(dark,light,uTone);
}`;

export function makeStage(renderer, scene, small, noise) {
  const U = {
    uRes: { value: new THREE.Vector2(1, 1) }, uC: { value: new THREE.Vector2(.5, .5) }, uTone: { value: 0 },
    tRef: { value: null }, tRefZ: { value: null }, uInv: { value: new THREE.Matrix4() }, uRef: { value: 1 },
    tCon: { value: null }, uConX: { value: 0 }, uCon: { value: 1 }, uPool: { value: new THREE.Vector4(0, 0, .05, 1) },
    tNoise: { value: noise }, uFloor: { value: 1 }, uWall: { value: 0 }, uShade: { value: 1 }
  };
  const UW = { ...U };

  const back = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({
    uniforms: U, depthTest: false, depthWrite: false, toneMapped: false,
    vertexShader: 'void main(){gl_Position=vec4(position.xy,1.,1.);}',
    fragmentShader: BACKDROP + 'void main(){gl_FragColor=vec4(backdrop(),1.);}'
  }));
  back.frustumCulled = false; back.renderOrder = -10; scene.add(back);

  const vs = `varying vec3 vW;
    #include <common>
    #include <shadowmap_pars_vertex>
    void main(){
      #include <beginnormal_vertex>
      #include <defaultnormal_vertex>
      #include <begin_vertex>
      #include <project_vertex>
      #include <worldpos_vertex>
      #include <shadowmap_vertex>
      vW=(modelMatrix*vec4(position,1.)).xyz;
    }`;
  const head = `varying vec3 vW; uniform sampler2D tRef,tRefZ,tCon,tNoise; uniform mat4 uInv; uniform float uRef,uConX,uCon,uFloor,uWall,uShade; uniform vec4 uPool;
    ${BACKDROP}
    #include <common>
    #include <packing>
    #include <bsdfs>
    #include <lights_pars_begin>
    #include <shadowmap_pars_fragment>
    #include <shadowmask_pars_fragment>`;
  const lit = u => ({ ...THREE.UniformsUtils.clone(THREE.UniformsLib.lights), ...u });

  const TAPS = small ? 10 : 22;
  const floor = new THREE.Mesh(new THREE.CircleGeometry(30, 64), new THREE.ShaderMaterial({
    uniforms: lit(U), lights: true, toneMapped: false, vertexShader: vs,
    fragmentShader: `${head}
    void main(){
      vec3 bg=backdrop();
      vec2 scr=gl_FragCoord.xy/uRes;
      float n=texture2D(tNoise,vW.xz*.11).r, n2=texture2D(tNoise,vW.zx*.47+.3).r;
      float shade=getShadowMask();
      vec2 cuv=(vW.xz-vec2(uConX,0.))/9.+.5;
      float con=texture2D(tCon,cuv).r*step(abs(cuv.x-.5),.5)*step(abs(cuv.y-.5),.5);
      float d=length(vW.xz-uPool.xy);
      float pool=exp(-d*d*uPool.z);
      vec3 col=bg*mix(vec3(.94+.12*n),vec3(1.),uTone);
      col+=mix(vec3(.030,.040,.062),vec3(.10,.095,.085),uTone)*pool*uPool.w*(.8+.4*n)*mix(.35,1.,shade);
      col*=mix(mix(vec3(.34),vec3(.62,.67,.76),uTone),vec3(1.),mix(1.,shade,.35+.65*pool));
      col*=1.-con*uCon*mix(.92,.72,uTone);
      // reflection: blur grows with the height of the reflected point, as on honed stone
      vec2 ru=vec2(1.-scr.x,scr.y)+(vec2(n2,n)-.5)*.0035;
      vec4 p=uInv*vec4(ru*2.-1.,texture2D(tRefZ,ru).r*2.-1.,1.); float h=clamp(p.y/p.w,0.,4.);
      vec4 s=vec4(0.); float w=0.; float rot=6.283*fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));
      for(int i=0;i<${TAPS};i++){
        float f=float(i)+.5, a=f*2.39996+rot, r=sqrt(f/float(${TAPS}));
        vec2 q=ru+vec2(cos(a)*uRes.y/uRes.x,sin(a)*1.7)*r*(.0016+h*.0125);
        vec4 z=uInv*vec4(q*2.-1.,texture2D(tRefZ,q).r*2.-1.,1.); float hh=clamp(z.y/z.w,0.,4.);
        vec4 c=texture2D(tRef,q); float k=exp(-hh*.85);
        s+=vec4(min(c.rgb,vec3(2.)),c.a)*k; w+=1.;
      }
      s/=w;
      float fres=.10+.55*pow(1.-clamp(normalize(cameraPosition-vW).y,0.,1.),4.);
      col=mix(col,col*(1.-s.a*.35)+s.rgb*fres*1.5,uRef*mix(1.,.42,uTone));
      float far=smoothstep(26.,7.,length(vW.xz-vec2(uConX,0.)));
      gl_FragColor=vec4(mix(bg,col,far*uFloor),1.);
    }`
  }));
  floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true; scene.add(floor);

  const wall = new THREE.Mesh(new THREE.PlaneGeometry(90, 50), new THREE.ShaderMaterial({
    uniforms: lit(UW), lights: true, toneMapped: false, vertexShader: vs,
    fragmentShader: `${head}
    void main(){
      vec3 bg=backdrop();
      float n=texture2D(tNoise,vW.xy*.09).r, n2=texture2D(tNoise,vW.yx*.6+.2).r;
      float shade=getShadowMask();
      vec2 e=(vW.xy-uPool.xy)*vec2(.62,1.); float pool=exp(-dot(e,e)*uPool.z);
      vec3 col=bg*(.9+.2*n)+vec3(.040,.050,.076)*pool*uPool.w*(.86+.2*n+.08*n2);
      col*=mix(vec3(.16,.17,.2),vec3(1.),mix(1.,shade,pool));
      gl_FragColor=vec4(mix(bg,col,uWall),1.);
    }`
  }));
  wall.position.set(4, 2, -.95); wall.receiveShadow = true; wall.visible = false; scene.add(wall);

  // --- mirror pass ---
  const refT = new THREE.WebGLRenderTarget(4, 4, { type: THREE.HalfFloatType, samples: small ? 0 : 2 });
  refT.depthTexture = new THREE.DepthTexture(4, 4); U.tRef.value = refT.texture; U.tRefZ.value = refT.depthTexture;
  const mir = new THREE.PerspectiveCamera(), t = new THREE.Vector3(), up = new THREE.Vector3(), m = new THREE.Matrix4();

  // --- contact shadow: the scene seen from under the floor, blurred ---
  const CS = small ? 128 : 256, opt = { type: THREE.UnsignedByteType, depthBuffer: true };
  const conA = new THREE.WebGLRenderTarget(CS, CS, opt), conB = new THREE.WebGLRenderTarget(CS, CS, { depthBuffer: false });
  U.tCon.value = conA.texture;
  const under = new THREE.OrthographicCamera(-4.5, 4.5, 4.5, -4.5, .001, 1.3); under.rotation.x = Math.PI / 2;
  const deep = new THREE.MeshDepthMaterial({ depthPacking: THREE.BasicDepthPacking });
  deep.onBeforeCompile = s => { s.fragmentShader = s.fragmentShader.replace('gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );', 'float q=1.-fragCoordZ; gl_FragColor=vec4(vec3(q*q),1.);'); };
  deep.side = THREE.DoubleSide;
  const full = new THREE.Mesh(new THREE.PlaneGeometry(2, 2)), fsScene = new THREE.Scene(), fsCam = new THREE.Camera(); fsScene.add(full); full.frustumCulled = false;
  const fsv = 'varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}';
  const blur = new THREE.ShaderMaterial({
    uniforms: { t: { value: null }, d: { value: new THREE.Vector2() } }, vertexShader: fsv, depthTest: false, toneMapped: false,
    fragmentShader: 'uniform sampler2D t;uniform vec2 d;varying vec2 vUv;void main(){vec4 s=vec4(0.);float w=0.;for(int i=-6;i<=6;i++){float k=exp(-float(i*i)*.07);s+=texture2D(t,vUv+d*float(i))*k;w+=k;}gl_FragColor=s/w;}'
  });

  // --- main frame and lens ---
  const main = new THREE.WebGLRenderTarget(4, 4, { type: THREE.HalfFloatType, samples: 4 });
  main.depthTexture = new THREE.DepthTexture(4, 4);
  const lens = new THREE.ShaderMaterial({
    uniforms: { t: { value: main.texture }, z: { value: main.depthTexture }, uRes: U.uRes, nf: { value: new THREE.Vector2() }, focus: { value: 10 }, ap: { value: 0 }, uTone: U.uTone, uT: { value: 0 }, uFade: { value: 1 } },
    vertexShader: fsv, depthTest: false, depthWrite: false,
    fragmentShader: `uniform sampler2D t,z;uniform vec2 uRes,nf;uniform float focus,ap,uTone,uT,uFade;varying vec2 vUv;
      float dist(vec2 u){float d=texture2D(z,u).r*2.-1.;return 2.*nf.x*nf.y/(nf.y+nf.x-d*(nf.y-nf.x));}
      float coc(float d,float mx){if(d>nf.y*.98)return 0.;float c=abs(d-focus)/d*ap*uRes.y;return min(c*smoothstep(1.2,3.2,c),mx);}
      float rnd(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
      float ign(vec2 p){return fract(52.9829189*fract(dot(p,vec2(.06711056,.00583715))));}
      void main(){
        vec3 c=texture2D(t,vUv).rgb; float mx=uRes.y*${small ? '.008' : '.0135'};
        if(ap>0.){
          float cd=dist(vUv),cs=coc(cd,mx),tot=1.; c=min(c,vec3(3.));
          float a=ign(gl_FragCoord.xy)*6.283,r=${small ? '1.6' : '1.2'};
          for(int i=0;i<${small ? 18 : 64};i++){
            if(r>mx)break;
            vec2 u=vUv+vec2(cos(a),sin(a))*r/uRes; vec3 sc=min(texture2D(t,u).rgb,vec3(3.));
            float sd=dist(u),ss=coc(sd,mx); if(sd>cd)ss=clamp(ss,0.,cs*2.);
            float m=smoothstep(r-.5,r+.5,ss); c+=mix(c/tot,sc,m); tot+=1.; a+=2.39996; r+=${small ? '1.6' : '1.2'}/r*1.0+.02*r;
          }
          c/=tot;
        }
        vec2 v=vUv-.5; c*=1.-dot(v,v)*mix(.55,.22,uTone);
        gl_FragColor=vec4(c*uFade,1.);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
        gl_FragColor.rgb+=(rnd(gl_FragCoord.xy+uT)-.5)*mix(.020,.024,uTone);
      }`
  });

  function pass(mat, target) { full.material = mat; renderer.setRenderTarget(target); renderer.render(fsScene, fsCam); }

  return {
    U, floor, wall, lens,
    size(w, h) {
      U.uRes.value.set(w, h); main.setSize(w, h);
      const k = small ? .4 : .5; refT.setSize(Math.round(w * k), Math.round(h * k));
    },
    render(cam, hide, quality) {
      const cc = renderer.getClearColor(new THREE.Color()), full3 = quality > 0;
      renderer.shadowMap.needsUpdate = true;
      const bv = back.visible, fv = floor.visible, wv = wall.visible;
      back.visible = floor.visible = wall.visible = false;
      if (fv && U.uFloor.value > .01) {
        // contact shadow
        under.position.set(U.uConX.value, 0, 0); hide.forEach(o => { o.userData.v = o.visible; o.visible = false; });
        scene.overrideMaterial = deep; const env = scene.environment; scene.environment = null;
        renderer.setClearColor(0x000000, 0); renderer.setRenderTarget(conA); renderer.clear(); renderer.render(scene, under);
        scene.overrideMaterial = null; scene.environment = env; hide.forEach(o => { o.visible = o.userData.v; });
        for (const s of [1, .45]) {
          blur.uniforms.t.value = conA.texture; blur.uniforms.d.value.set(s * .0062, 0); pass(blur, conB);
          blur.uniforms.t.value = conB.texture; blur.uniforms.d.value.set(0, s * .0062); pass(blur, conA);
        }
        // mirror
        if (full3) {
          cam.getWorldDirection(t); mir.position.copy(cam.position).setY(-cam.position.y);
          up.set(0, 1, 0).applyQuaternion(cam.quaternion); up.y *= -1; mir.up.copy(up);
          t.y *= -1; t.add(mir.position); mir.lookAt(t);
          mir.projectionMatrix.copy(cam.projectionMatrix); mir.projectionMatrix.elements[8] *= -1;
          mir.projectionMatrixInverse.copy(mir.projectionMatrix).invert(); mir.updateMatrixWorld();
          U.uInv.value.copy(m.multiplyMatrices(mir.matrixWorld, mir.projectionMatrixInverse));
          renderer.setClearColor(0x000000, 0); renderer.setRenderTarget(refT); renderer.clear(); renderer.render(scene, mir);
        }
      }
      back.visible = bv; floor.visible = fv; wall.visible = wv;
      renderer.setClearColor(cc, 1);
      renderer.setRenderTarget(main); renderer.clear(); renderer.render(scene, cam);
      lens.uniforms.nf.value.set(cam.near, cam.far);
      pass(lens, null);
    }
  };
}

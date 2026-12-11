// OnePress 3D model viewer (three.js). Bundled into web/model3d/viewer.js by
// `npm run build` in this folder. Flutter loads it lazily (see
// lib/ui/model/model3d/) and talks to it through window.OnePress3D:
//
//   OnePress3D.supported()                       -> bool (WebGL available)
//   const v = OnePress3D.create(element, {base, reduceMotion, interactive, onEvent})
//   v.update({gender, skinTone, hair, hairColor, garments: [{template, color, pattern}]})
//   v.cue('turn' | 'look_down' | 'weight_shift' | 'hand_on_hip')
//   v.dispose()
//
// onEvent receives 'loading', 'ready' or 'error:<message>'.

import * as THREE from 'three';
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js';
import { DRACOLoader } from 'three/examples/jsm/loaders/DRACOLoader.js';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { clone as cloneSkinned } from 'three/examples/jsm/utils/SkeletonUtils.js';

const SCRIPT_BASE = (() => {
  const s = document.currentScript && document.currentScript.src;
  return s ? s.substring(0, s.lastIndexOf('/') + 1) : 'model3d/';
})();

// Pattern tile in metres (the GLB's UVs are in metres; 0.15 wraps evenly
// around torso, arms, legs and skirts).
const TILE = 0.15;
const MOVES = ['weight_shift', 'hand_on_hip', 'turn', 'weight_shift', 'look_down'];
const FADE = 0.7;

// Draw order / depth bias so layers never flicker against each other.
const LAYER = {
  base_bottom: 1, base_top: 2, jeans_skinny: 3, jeans_straight: 3, trousers: 3,
  shorts: 3, skirt: 4, dress: 4, tshirt: 5, shirt: 5, hoodie: 6, blazer: 7,
  jacket: 7, sneakers: 2, heels: 2, boots: 3,
};

let gltfLoader = null;
const modelCache = new Map();
const textureCache = new Map();

function loader() {
  if (gltfLoader) return gltfLoader;
  const draco = new DRACOLoader();
  draco.setDecoderPath(SCRIPT_BASE + 'draco/');
  gltfLoader = new GLTFLoader();
  gltfLoader.setDRACOLoader(draco);
  return gltfLoader;
}

function loadModel(url) {
  if (!modelCache.has(url)) {
    modelCache.set(url, new Promise((resolve, reject) => loader().load(url, resolve, undefined, reject)));
  }
  return modelCache.get(url);
}

const manifestCache = new Map();
/** The model's .json (heel pose etc.); null if it can't be read. */
function loadManifest(url) {
  if (!manifestCache.has(url)) {
    manifestCache.set(url, fetch(url).then((r) => (r.ok ? r.json() : null)).catch(() => null));
  }
  return manifestCache.get(url);
}

function loadTexture(url) {
  if (!textureCache.has(url)) {
    textureCache.set(url, new Promise((resolve, reject) => new THREE.TextureLoader().load(url, (t) => {
      t.flipY = false;
      t.colorSpace = THREE.SRGBColorSpace;
      t.anisotropy = 4;
      resolve(t);
    }, undefined, reject)));
  }
  return textureCache.get(url);
}

// ------------------------------------------------------------ patterns --

const patternCache = new Map();

function patternTexture(pattern, hex) {
  const key = pattern + hex;
  if (patternCache.has(key)) return patternCache.get(key);
  const S = 256;
  const c = document.createElement('canvas');
  c.width = c.height = S;
  const g = c.getContext('2d');
  const base = new THREE.Color(hex);
  // Pattern = the garment colour on a near-white ground. A garment that is
  // itself near-white (white tee with stripes) gets navy stripes on its own
  // colour instead, or the pattern would be invisible.
  const lum = 0.2126 * base.r + 0.7152 * base.g + 0.0722 * base.b; // linear
  const pale = lum > 0.55;
  const light = pale ? base.getStyle() : base.clone().lerp(new THREE.Color('#f6f3ec'), 0.85).getStyle();
  const col = pale ? '#2e3b53' : base.getStyle();
  // Deterministic noise.
  let seed = 7;
  const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);

  if (pattern === 'stripes') {
    g.fillStyle = light; g.fillRect(0, 0, S, S);
    g.fillStyle = col;
    for (let i = 0; i < 3; i++) g.fillRect(0, i * S / 3, S, S / 3 * 0.42);
  } else if (pattern === 'check') {
    g.fillStyle = light; g.fillRect(0, 0, S, S);
    g.globalAlpha = 0.55; g.fillStyle = col;
    for (let i = 0; i < 2; i++) {
      g.fillRect(i * S / 2, 0, S / 4, S);
      g.fillRect(0, i * S / 2, S, S / 4);
    }
    g.globalAlpha = 1;
  } else if (pattern === 'floral') {
    const [ground, petal] = pale ? [light, col] : [col, light];
    g.fillStyle = ground; g.fillRect(0, 0, S, S);
    const spots = [[0.25, 0.25], [0.75, 0.4], [0.35, 0.78], [0.85, 0.9]];
    for (const [x, y] of spots) {
      for (const [dx, dy] of [[0, 0], [S, 0], [-S, 0], [0, S], [0, -S]]) {
        flower(g, x * S + dx, y * S + dy, S * 0.07, petal);
      }
    }
  } else if (pattern === 'denim') {
    g.fillStyle = col; g.fillRect(0, 0, S, S);
    // Twill: fine diagonals, lighter weft, slight fading.
    g.lineWidth = 1.2;
    for (let i = -S; i < S * 2; i += 4) {
      g.strokeStyle = `rgba(255,255,255,${0.06 + rnd() * 0.06})`;
      g.beginPath(); g.moveTo(i, 0); g.lineTo(i + S, S); g.stroke();
    }
    for (let i = 0; i < 1400; i++) {
      g.fillStyle = `rgba(${rnd() < 0.5 ? '255,255,255' : '0,0,0'},${rnd() * 0.07})`;
      g.fillRect(rnd() * S, rnd() * S, 2, 1);
    }
  }
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(1 / TILE, 1 / TILE);
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 4;
  patternCache.set(key, t);
  return t;
}

function flower(g, x, y, r, fill) {
  g.fillStyle = fill;
  for (let k = 0; k < 5; k++) {
    const a = k / 5 * Math.PI * 2;
    g.beginPath();
    g.arc(x + Math.cos(a) * r * 0.75, y + Math.sin(a) * r * 0.75, r * 0.55, 0, Math.PI * 2);
    g.fill();
  }
  g.fillStyle = 'rgba(200,150,60,0.9)';
  g.beginPath(); g.arc(x, y, r * 0.35, 0, Math.PI * 2); g.fill();
}

function softShadowTexture() {
  const c = document.createElement('canvas');
  c.width = c.height = 128;
  const g = c.getContext('2d');
  const grd = g.createRadialGradient(64, 64, 4, 64, 64, 64);
  grd.addColorStop(0, 'rgba(0,0,0,0.42)');
  grd.addColorStop(0.5, 'rgba(0,0,0,0.16)');
  grd.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = grd; g.fillRect(0, 0, 128, 128);
  return new THREE.CanvasTexture(c);
}

// -------------------------------------------------------------- viewer --

class Viewer {
  constructor(el, opts = {}) {
    this.el = el;
    this.base = opts.base || 'assets/assets/models/';
    this.reduceMotion = !!opts.reduceMotion;
    this.interactive = opts.interactive !== false;
    this.onEvent = typeof opts.onEvent === 'function' ? opts.onEvent : () => {};
    this.look = null;
    this.gender = null;
    this.model = null;
    this.disposed = false;
    this.visible = true;
    this.yaw = 0;
    this.yawTarget = 0;
    this.nextMoveAt = 0;
    this.clock = new THREE.Clock();

    const small = Math.min(window.innerWidth, window.innerHeight) < 700;
    const r = this.renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, powerPreference: 'default' });
    r.setPixelRatio(Math.min(window.devicePixelRatio || 1, small ? 1.75 : 2));
    r.outputColorSpace = THREE.SRGBColorSpace;
    r.toneMapping = THREE.ACESFilmicToneMapping;
    r.toneMappingExposure = 0.98;
    r.shadowMap.enabled = true;
    r.shadowMap.type = THREE.PCFSoftShadowMap;
    r.setClearColor(0x000000, 0);
    const cv = r.domElement;
    cv.style.width = '100%';
    cv.style.height = '100%';
    cv.style.display = 'block';
    cv.style.touchAction = 'pan-y';
    cv.setAttribute('aria-hidden', 'true');
    el.appendChild(cv);

    const scene = this.scene = new THREE.Scene();
    const pmrem = new THREE.PMREMGenerator(r);
    scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
    scene.environmentIntensity = 0.55;
    pmrem.dispose();

    // Soft studio light: big warm key, cool fill, rim from behind.
    scene.add(new THREE.HemisphereLight(0xfff6ee, 0xd9cfc4, 0.55));
    const key = new THREE.DirectionalLight(0xfff1e6, 1.9);
    key.position.set(-1.6, 3.2, 2.6);
    key.castShadow = true;
    key.shadow.mapSize.set(1024, 1024);
    key.shadow.camera.left = -0.8; key.shadow.camera.right = 0.8;
    key.shadow.camera.top = 2.1; key.shadow.camera.bottom = -0.2;
    key.shadow.camera.near = 0.5; key.shadow.camera.far = 8;
    key.shadow.bias = -0.0004;
    key.shadow.normalBias = 0.02;
    key.shadow.radius = 6;
    scene.add(key);
    const fill = new THREE.DirectionalLight(0xe8eeff, 0.6);
    fill.position.set(2.2, 1.6, 2.0);
    scene.add(fill);
    const rim = new THREE.DirectionalLight(0xffffff, 0.9);
    rim.position.set(0.5, 2.5, -2.5);
    scene.add(rim);

    // Floor: shadow catcher + a soft contact shadow under the feet.
    const floor = new THREE.Mesh(new THREE.PlaneGeometry(4, 4), new THREE.ShadowMaterial({ opacity: 0.14 }));
    floor.rotation.x = -Math.PI / 2;
    floor.receiveShadow = true;
    scene.add(floor);
    const blob = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 0.5),
      new THREE.MeshBasicMaterial({ map: softShadowTexture(), transparent: true, depthWrite: false }));
    blob.rotation.x = -Math.PI / 2;
    blob.position.y = 0.002;
    scene.add(blob);

    this.camera = new THREE.PerspectiveCamera(20, 1, 0.1, 30);
    this.root = new THREE.Group();
    scene.add(this.root);

    this._resize = this._resize.bind(this);
    this._loop = this._loop.bind(this);
    this.ro = new ResizeObserver(this._resize);
    this.ro.observe(el);
    this.io = new IntersectionObserver((entries) => {
      this.visible = entries.some((e) => e.isIntersecting);
      if (this.visible) this._kick();
    });
    this.io.observe(el);
    this._onVis = () => this._kick();
    document.addEventListener('visibilitychange', this._onVis);
    if (this.interactive) this._drag(cv);
    this._resize();
  }

  // ------------------------------------------------------------ public --

  update(look) {
    if (typeof look === 'string') look = JSON.parse(look);
    const prev = this.look;
    this.look = look;
    if (look.gender !== this.gender) {
      this.gender = look.gender;
      this._load(look.gender);
      return;
    }
    if (!this.model) return;
    this._dress();
    // Adding a piece: look down at the outfit.
    if (prev && look.garments.length > prev.garments.length && !look.quiet) this.cue('look_down');
  }

  cue(name) {
    if (this.reduceMotion || !this.actions || !this.actions[name]) return;
    this._play(name);
  }

  // Drag to rotate (up to 30 degrees), driven by the host app's gestures.
  dragBy(fraction) {
    const max = Math.PI / 6;
    this.dragging = true;
    this.releasedAt = null;
    this.yawTarget = Math.max(-max, Math.min(max, this.yawTarget + fraction * Math.PI * 0.8));
    this._kick();
  }

  release() {
    this.dragging = false;
    this.releasedAt = this.clock.getElapsedTime();
    this._kick();
  }

  setReduceMotion(on) {
    this.reduceMotion = !!on;
    this._kick();
  }

  dispose() {
    this.disposed = true;
    cancelAnimationFrame(this.raf);
    this.ro.disconnect();
    this.io.disconnect();
    document.removeEventListener('visibilitychange', this._onVis);
    if (this.mixer) this.mixer.stopAllAction();
    this.renderer.dispose();
    this.renderer.forceContextLoss();
    this.renderer.domElement.remove();
  }

  // ----------------------------------------------------------- loading --

  async _load(gender) {
    this.onEvent('loading');
    try {
      const [gltf, manifest] = await Promise.all([
        loadModel(this.base + gender + '.glb'),
        loadManifest(this.base + gender + '.json'),
      ]);
      if (this.disposed || gender !== this.gender) return;
      this.heel = manifest && manifest.heels ? manifest.heels : null;
      this.heelsOn = false;
      if (this.model) {
        this.root.remove(this.model);
        this.mixer.stopAllAction();
      }
      const model = this.model = cloneSkinned(gltf.scene);
      this.skinMaterial = null;
      this.parts = {};
      this.garments = {};
      this.hairs = {};
      let minY = Infinity;
      let maxY = -Infinity;
      model.traverse((o) => {
        if (!o.isMesh) return;
        o.frustumCulled = false;
        // Multi-material meshes load as a group of primitives: use the
        // group's name (G_sneakers), not the primitive's (G_sneakers_1).
        const known = (n) => /^(G_|Hair_|Body$|Body_feet$|Eyes$|Eyebrows$|Eyelashes$)/.test(n || '');
        const name = known(o.name) && !(o.parent && /^G_/.test(o.parent.name)) ? o.name
          : (o.parent && known(o.parent.name) ? o.parent.name : o.name);
        const mats = Array.isArray(o.material) ? o.material : [o.material];
        const cloned = mats.map((m) => m.clone());
        o.material = Array.isArray(o.material) ? cloned : cloned[0];
        const tag = this._tag(name, cloned[0].name);
        if (tag.kind === 'garment') {
          (this.garments[tag.id] ||= []).push(o);
          o.castShadow = true;
          o.receiveShadow = true;
          for (const m of cloned) this._garmentMaterial(m, tag.id);
        } else if (tag.kind === 'hair') {
          (this.hairs[tag.id] ||= []).push(o);
          o.castShadow = true;
          for (const m of cloned) this._hairMaterial(m);
        } else if (tag.kind === 'body') {
          o.castShadow = true;
          o.receiveShadow = true;
          o.material = this.skinMaterial || this._skinMaterial(cloned[0]);
          if (tag.feet) { this.parts.feet = o; return; }
          this.parts.body = o;
          o.geometry.computeBoundingBox();
          minY = Math.min(minY, o.geometry.boundingBox.min.y);
          maxY = Math.max(maxY, o.geometry.boundingBox.max.y);
        } else {
          for (const m of cloned) this._detailMaterial(m, tag.id);
        }
      });
      this.height = isFinite(maxY) ? maxY : 1.75;
      this.footBones = ['l', 'r'].map((s) => ({
        foot: model.getObjectByName('foot_' + s),
        ball: model.getObjectByName('ball_' + s),
      })).filter((b) => b.foot && b.ball);
      this.root.add(model);
      this._fit();

      this.mixer = new THREE.AnimationMixer(model);
      this.actions = {};
      for (const clip of gltf.animations) {
        const a = this.mixer.clipAction(clip);
        if (clip.name !== 'idle') {
          a.setLoop(THREE.LoopOnce, 1);
          a.clampWhenFinished = false;
        }
        this.actions[clip.name] = a;
      }
      this.current = 'idle';
      if (this.actions.idle) this.actions.idle.play();
      this._mix(0);
      this.nextMoveAt = this.clock.getElapsedTime() + 3 + Math.random() * 3;
      this._dress();
      this.onEvent('ready');
      this._kick();
    } catch (e) {
      console.error('OnePress3D', e);
      this.onEvent('error:' + (e && e.message ? e.message : e));
    }
  }

  _tag(name, matName) {
    const n = name || '';
    if (n.startsWith('G_')) return { kind: 'garment', id: n.slice(2) };
    if (n.startsWith('Hair_')) return { kind: 'hair', id: n.slice(5) };
    if (n === 'Body_feet') return { kind: 'body', feet: true };
    if (n === 'Body' || matName === 'Skin') return { kind: 'body' };
    return { kind: 'detail', id: n };
  }

  _skinMaterial(src) {
    const m = new THREE.MeshPhysicalMaterial({
      map: src.map,
      roughness: 0.58,
      metalness: 0,
      sheen: 0.18,
      sheenRoughness: 0.55,
      sheenColor: new THREE.Color(0.95, 0.55, 0.45),
      specularIntensity: 0.45,
      envMapIntensity: 0.6,
    });
    m.name = 'Skin';
    this.skinMaterial = m;
    return m;
  }

  _hairMaterial(m) {
    m.transparent = false;
    m.alphaTest = 0.45;
    m.alphaToCoverage = true;
    m.side = THREE.DoubleSide;
    m.roughness = 0.5;
    m.metalness = 0;
    m.envMapIntensity = 0.45;
    m.depthWrite = true;
  }

  _detailMaterial(m, id) {
    if (/Eyebrow|Eyelash/i.test(id) || /Eyebrow|Eyelash/i.test(m.name)) {
      m.transparent = true;
      m.depthWrite = false;
      m.alphaTest = 0.05;
    } else if (/Eye/i.test(id)) {
      m.transparent = false;
      m.roughness = 0.15;
    }
  }

  _garmentMaterial(m, id) {
    m.side = THREE.DoubleSide;
    m.metalness = 0;
    if (!m.name.endsWith('_sole')) {
      m.roughness = 0.88;
      m.userData.main = true;
      const layer = LAYER[id] || 3;
      m.polygonOffset = true;
      // Constant bias only: a slope-scaled factor pulls inner layers in front
      // of outer ones along silhouettes (streaks down the sleeves). Layers
      // are kept apart in the geometry instead (layer_over in garments.py).
      m.polygonOffsetFactor = 0;
      m.polygonOffsetUnits = -layer * 2;
    }
  }

  // ---------------------------------------------------------- dressing --

  async _dress() {
    const look = this.look;
    if (!look || !this.model) return;
    const want = new Map((look.garments || []).map((g) => [g.template, g]));
    const has = (slotIds) => slotIds.some((id) => want.has(id));
    const tops = ['tshirt', 'shirt', 'hoodie', 'dress'];
    const bottoms = ['jeans_straight', 'jeans_skinny', 'trousers', 'skirt', 'shorts', 'dress'];
    if (!has(tops)) want.set('base_top', { template: 'base_top' });
    if (!has(bottoms)) want.set('base_bottom', { template: 'base_bottom' });
    // Bare feet hide under shoes (no toes through the shoe).
    const shod = has(['sneakers', 'heels', 'boots']);
    if (this.parts.feet) this.parts.feet.visible = !shod;
    const heels = !!this.heel && want.has('heels') && this.footBones.length > 0;
    if (heels !== this.heelsOn) {
      this.heelsOn = heels;
      this.model.position.y = heels ? this.heel.lift : 0;
      if (this.mixer) this._mix(0);
    }
    for (const [id, meshes] of Object.entries(this.garments)) {
      const g = want.get(id);
      for (const o of meshes) {
        o.visible = !!g;
        if (!g) continue;
        o.renderOrder = LAYER[id] || 3;
        const mats = Array.isArray(o.material) ? o.material : [o.material];
        for (const m of mats) {
          if (!m.userData.main) continue;
          if (g.color) m.color.set(g.color);
          else if (!m.userData.origColor) m.userData.origColor = m.color.clone();
          const pattern = g.pattern && g.pattern !== 'plain' ? g.pattern : null;
          if (pattern) {
            m.map = patternTexture(pattern, g.color || '#' + m.color.getHexString());
            m.color.set('#ffffff');
          } else {
            m.map = null;
          }
          if (pattern === 'denim') m.roughness = 0.95;
          m.needsUpdate = true;
        }
      }
    }
    const styles = Object.keys(this.hairs);
    const hair = this.hairs[look.hair] ? look.hair : styles[0];
    for (const [id, meshes] of Object.entries(this.hairs)) {
      for (const o of meshes) {
        o.visible = id === hair && !look.hideHair;
        const mats = Array.isArray(o.material) ? o.material : [o.material];
        for (const m of mats) m.color.set(look.hairColor || '#1e1e1e');
      }
    }
    if (look.skinTone && this.skinMaterial) {
      const url = this.base + 'textures/' + this.gender + '_' + look.skinTone + '.webp';
      try {
        const tex = await loadTexture(url);
        if (this.disposed) return;
        if (this.skinMaterial.map !== tex) {
          this.skinMaterial.map = tex;
          this.skinMaterial.needsUpdate = true;
        }
      } catch (e) {
        console.warn('OnePress3D skin', url, e);
      }
    }
    this._kick();
  }

  // --------------------------------------------------------- animation --

  _play(name) {
    const next = this.actions[name];
    const cur = this.actions[this.current];
    if (!next || this.current === name) return;
    next.reset();
    next.setEffectiveWeight(1);
    next.play();
    if (cur) cur.crossFadeTo(next, FADE, false);
    this.current = name;
    this.moveEndsAt = this.clock.getElapsedTime() + next.getClip().duration - FADE;
    this._kick();
  }

  _backToIdle() {
    const idle = this.actions.idle;
    const cur = this.actions[this.current];
    idle.reset();
    idle.play();
    cur.crossFadeTo(idle, FADE, false);
    this.current = 'idle';
    this.nextMoveAt = this.clock.getElapsedTime() + 6 + Math.random() * 4;
  }

  _tick(dt) {
    const t = this.clock.getElapsedTime();
    if (this.current !== 'idle' && t >= this.moveEndsAt) this._backToIdle();
    if (this.current === 'idle' && t >= this.nextMoveAt && !this.dragging) {
      const choices = MOVES.filter((m) => this.actions[m]);
      if (choices.length) this._play(choices[Math.floor(Math.random() * choices.length)]);
    }
    this._mix(dt);
  }

  /** Advance the animation, then put the feet in heels if they're on. */
  _mix(dt) {
    this.mixer.update(dt);
    if (this.heelsOn) this._heelPose();
  }

  /** Feet tipped forward about the ankle (toes kept level) and the body
   *  lifted, so the raised heel and the ball of the foot are on the floor.
   *  The angle and lift come from the build (manifest "heels"). Applied on
   *  top of whatever the animation set this frame. */
  _heelPose() {
    const a = THREE.MathUtils.degToRad(this.heel.footAngle);
    const model = this.model;
    model.updateMatrixWorld(true);
    const modelQ = model.getWorldQuaternion(new THREE.Quaternion());
    const turn = (bone, angle) => {
      // Rotate about the model's left-right axis, whatever the parent's frame.
      const pq = bone.parent.getWorldQuaternion(new THREE.Quaternion());
      const rel = modelQ.clone().invert().multiply(pq);           // parent in model space
      const r = new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(1, 0, 0), angle);
      const local = rel.clone().invert().multiply(r).multiply(rel); // r in parent space
      bone.quaternion.premultiply(local);
      bone.updateMatrixWorld(true);
    };
    for (const { foot, ball } of this.footBones) {
      turn(foot, a);
      turn(ball, -a);
    }
  }

  // -------------------------------------------------------------- drag --

  _drag(cv) {
    let x0 = 0;
    let yaw0 = 0;
    cv.addEventListener('pointerdown', (e) => {
      this.dragging = true;
      x0 = e.clientX;
      yaw0 = this.yawTarget;
      cv.setPointerCapture(e.pointerId);
    });
    cv.addEventListener('pointermove', (e) => {
      if (!this.dragging) return;
      const w = this.el.clientWidth || 300;
      const max = Math.PI / 6;
      this.yawTarget = Math.max(-max, Math.min(max, yaw0 + (e.clientX - x0) / w * Math.PI * 0.8));
      this.releasedAt = null;
      this._kick();
    });
    const up = () => {
      if (!this.dragging) return;
      this.dragging = false;
      this.releasedAt = this.clock.getElapsedTime();
      this._kick();
    };
    cv.addEventListener('pointerup', up);
    cv.addEventListener('pointercancel', up);
  }

  // ------------------------------------------------------------ render --

  _fit() {
    const w = this.el.clientWidth || 1;
    const h = this.el.clientHeight || 1;
    const aspect = w / h;
    const cam = this.camera;
    cam.aspect = aspect;
    // Leave room for heels, so the camera doesn't move when they go on.
    const tall = (this.height || 1.75) + (this.heel ? this.heel.lift : 0);
    const H = tall * 1.07;
    const W = this.gender === 'man' ? 0.74 : 0.64;
    const vfov = THREE.MathUtils.degToRad(cam.fov);
    const distH = (H / 2) / Math.tan(vfov / 2);
    const distW = (W / 2) / (Math.tan(vfov / 2) * aspect);
    const dist = Math.max(distH, distW);
    const cy = tall * 0.5;
    cam.position.set(0, cy + 0.05, dist);
    cam.lookAt(0, cy - 0.01, 0);
    cam.updateProjectionMatrix();
  }

  _resize() {
    const w = this.el.clientWidth;
    const h = this.el.clientHeight;
    if (!w || !h) return;
    this.renderer.setSize(w, h, false);
    this._fit();
    this._kick();
  }

  _kick() {
    if (this.disposed || this.raf) return;
    this.clock.getDelta();
    this.raf = requestAnimationFrame(this._loop);
  }

  _loop() {
    this.raf = 0;
    if (this.disposed) return;
    const dt = Math.min(this.clock.getDelta(), 0.1);
    const animate = !this.reduceMotion && this.visible && !document.hidden;
    if (this.mixer && animate) this._tick(dt);
    // Drag rotation, springing back a moment after release.
    if (this.releasedAt != null && this.clock.getElapsedTime() - this.releasedAt > 2.2) {
      this.yawTarget = 0;
      this.releasedAt = null;
    }
    const k = this.reduceMotion ? 1 : Math.min(1, dt * 6);
    this.yaw += (this.yawTarget - this.yaw) * k;
    this.root.rotation.y = this.yaw;
    this.renderer.render(this.scene, this.camera);
    const settling = Math.abs(this.yawTarget - this.yaw) > 0.001 || this.releasedAt != null;
    if ((animate && this.mixer) || settling || this.dragging) this.raf = requestAnimationFrame(this._loop);
  }
}

function supported() {
  try {
    const c = document.createElement('canvas');
    return !!(window.WebGLRenderingContext && (c.getContext('webgl2') || c.getContext('webgl')));
  } catch (e) {
    return false;
  }
}

window.OnePress3D = {
  supported,
  create: (el, opts) => new Viewer(el, opts),
  preload: (base, gender) => loadModel((base || 'assets/assets/models/') + gender + '.glb'),
};
window.dispatchEvent(new Event('onepress3d-ready'));

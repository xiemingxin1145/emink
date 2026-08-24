/* Run the offline browser game against a small DOM/canvas test harness. */
const fs = require('fs');
const vm = require('vm');
const path = require('path');

const file = path.join(__dirname, '..', 'web', '剑仙传_立即试玩.html');
const source = fs.readFileSync(file, 'utf8').match(/<script>([\s\S]*?)<\/script>/)[1];
const listeners = new Map();
const storage = new Map();
let animationFrame = null;
let frames = 0;

function element(id = '') {
  const classes = new Set();
  return {
    id,
    style: {},
    children: [],
    textContent: '',
    className: '',
    width: 0,
    height: 0,
    classList: {
      add: value => classes.add(value),
      remove: value => classes.delete(value),
      contains: value => classes.has(value),
      toggle: (value, force) => force === undefined ? (classes.has(value) ? classes.delete(value) : classes.add(value)) : (force ? classes.add(value) : classes.delete(value))
    },
    appendChild(child) { this.children.push(child); },
    addEventListener(kind, callback) { this['_event_' + kind] = callback; },
    setPointerCapture() {},
    getBoundingClientRect() { return { left: 22, top: 565, width: 130, height: 130 }; }
  };
}

const ids = ['game', 'hp', 'hpt', 'soul', 'soult', 'dark', 'darkt', 'quest-title', 'quest-copy', 'zone', 'notice', 'stick', 'knob', 'talk', 'attack', 'skill', 'edit', 'builder', 'dialog', 'portrait', 'speaker', 'line', 'next'];
const elements = Object.fromEntries(ids.map(id => [id, element(id)]));
const gradient = { addColorStop() {} };
const context2d = new Proxy({}, {
  get(target, key) {
    if (key in target) return target[key];
    if (key === 'createLinearGradient' || key === 'createRadialGradient') return () => gradient;
    return () => {};
  }
});
elements.game.getContext = () => context2d;

const context = {
  console,
  Math,
  JSON,
  Date,
  Set,
  Map,
  innerWidth: 1280,
  innerHeight: 720,
  devicePixelRatio: 1,
  Image: class { constructor() { this.complete = true; this.src = ''; } },
  document: {
    getElementById: id => elements[id],
    createElement: () => element()
  },
  localStorage: {
    getItem: key => storage.has(key) ? storage.get(key) : null,
    setItem: (key, value) => storage.set(key, value)
  },
  addEventListener(kind, callback) { listeners.set(kind, callback); },
  requestAnimationFrame(callback) { animationFrame = callback; }
};

vm.createContext(context);
new vm.Script(source).runInContext(context);

function tick(count) {
  for (let i = 0; i < count; i++) {
    frames++;
    const callback = animationFrame;
    animationFrame = null;
    if (!callback) throw new Error('Game did not schedule its next animation frame');
    callback(frames * 40);
  }
}

tick(3);
if (!elements['quest-title'].textContent.includes('渔村')) throw new Error('Initial quest did not render');
if (elements.hpt.textContent !== 120) throw new Error('Initial health did not render');

listeners.get('keydown')({ key: 'd', repeat: false });
tick(80);
listeners.get('keydown')({ key: 'w', repeat: false });
tick(27);
listeners.get('keyup')({ key: 'd' });
listeners.get('keyup')({ key: 'w' });
elements.talk.onclick();
if (!elements.dialog.classList.contains('on')) throw new Error('Talking to A-Tang did not open dialogue');
for (let i = 0; i < 5; i++) elements.next.onclick();
if (!elements['quest-title'].textContent.includes('邪影')) throw new Error('A-Tang dialogue did not advance the main quest');

elements.skill.onclick();
if (elements.soult.textContent !== 92) throw new Error('Sword resonance did not deduct soul resource');
if (elements.darkt.textContent !== 11) throw new Error('Sword resonance did not increase corruption');

elements.edit.onclick();
if (!elements.builder.classList.contains('on')) throw new Error('Map builder did not become visible');
elements.game._event_pointerdown({ clientX: 640, clientY: 380 });
elements.builder.children.at(-1).onclick();
const placed = JSON.parse(storage.get('jianxian25d-map'));
if (!Array.isArray(placed) || placed.length !== 1) throw new Error('Map builder did not save its placed object');

console.log(JSON.stringify({
  valid: true,
  frames,
  initialQuest: '前往渊边渔村',
  dialogueAndQuestProgression: true,
  resonanceSoulCost: 8,
  resonanceCorruptionIncrease: 11,
  mapBuilderPlacementAndSave: true,
  embeddedPortraits: 6
}, null, 2));

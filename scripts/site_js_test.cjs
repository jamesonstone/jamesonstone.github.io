const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/js/site.js"), "utf8");
const storageKey = "jamesonstone.headerEmoji";
const skyStorageKey = "jamesonstone.homeSky";

function loadPage(storage, strips = [], { homepage = false, canMove = true } = {}) {
  const emoji = { textContent: "✨" };
  const properties = new Map();
  const sky = {
    dataset: { homeSky: "" },
    style: {
      setProperty: (name, value) => properties.set(name, value),
      removeProperty: (name) => properties.delete(name),
    },
  };
  const windowListeners = new Map();
  const motionListeners = new Map();
  const motion = {
    matches: canMove,
    addEventListener: (type, listener) => motionListeners.set(type, listener),
  };
  const frames = new Map();
  let nextFrame = 1;
  vm.runInNewContext(script, {
    document: {
      querySelector(selector) {
        if (selector === "[data-random-header-emoji]") return emoji;
        if (selector === "[data-home-sky]" && homepage) return sky;
        return null;
      },
      querySelectorAll: (selector) => selector === ".art-strip" ? strips : [],
      documentElement: {
        clientWidth: 1000,
        clientHeight: 800,
        addEventListener() {},
      },
    },
    Math: Object.assign(Object.create(Math), { random: () => 0.12 }),
    window: {
      sessionStorage: storage,
      innerWidth: 1000,
      innerHeight: 800,
      matchMedia: () => motion,
      addEventListener: (type, listener) => windowListeners.set(type, listener),
      requestAnimationFrame(callback) {
        const id = nextFrame++;
        frames.set(id, callback);
        return id;
      },
      cancelAnimationFrame: (id) => frames.delete(id),
    },
  });
  return {
    emoji,
    pageshow: windowListeners.get("pageshow"),
    sky,
    properties,
    move: (clientX, clientY, pointerType = "mouse") => {
      windowListeners.get("pointermove")?.({ clientX, clientY, pointerType });
    },
    disableMotion() {
      motion.matches = false;
      motionListeners.get("change")?.(motion);
    },
    flushFrames() {
      const pending = Array.from(frames.values());
      frames.clear();
      pending.forEach((callback) => callback());
      return pending.length;
    },
  };
}

test("the shared header changes emoji on page entry and history restoration", () => {
  const values = new Map();
  const storage = {
    getItem: (key) => values.get(key),
    setItem: (key, value) => values.set(key, value),
  };

  const home = loadPage(storage);
  const homeEmoji = home.emoji.textContent;
  assert.notEqual(homeEmoji, "✨");
  home.pageshow({ persisted: false });
  assert.equal(home.emoji.textContent, homeEmoji);

  const next = loadPage(storage);
  assert.notEqual(next.emoji.textContent, homeEmoji);
  home.pageshow({ persisted: true });

  assert.notEqual(home.emoji.textContent, homeEmoji);
  assert.notEqual(home.emoji.textContent, next.emoji.textContent);
  assert.equal(values.get(storageKey), home.emoji.textContent);
});

test("the header still rotates when session storage is unavailable", () => {
  const deny = () => { throw new Error("Session storage is unavailable"); };
  const { emoji, pageshow } = loadPage({ getItem: deny, setItem: deny });
  const first = emoji.textContent;
  assert.notEqual(first, "✨");

  pageshow({ persisted: true });
  assert.notEqual(emoji.textContent, first);
});

test("homepage loads and history restores select different skies", () => {
  const values = new Map();
  const storage = {
    getItem: (key) => values.get(key),
    setItem: (key, value) => values.set(key, value),
  };
  const first = loadPage(storage, [], { homepage: true });
  const original = first.sky.dataset.homeSky;
  assert.ok(["cirrus", "mint", "blush"].includes(original));
  first.pageshow({ persisted: false });
  assert.equal(first.sky.dataset.homeSky, original);

  const second = loadPage(storage, [], { homepage: true });
  assert.notEqual(second.sky.dataset.homeSky, original);
  first.pageshow({ persisted: true });
  assert.notEqual(first.sky.dataset.homeSky, original);
  assert.notEqual(first.sky.dataset.homeSky, second.sky.dataset.homeSky);
  assert.equal(values.get(skyStorageKey), first.sky.dataset.homeSky);

  loadPage(storage);
  assert.equal(values.get(skyStorageKey), first.sky.dataset.homeSky);
});

test("the homepage selects a sky when session storage is unavailable", () => {
  const deny = () => { throw new Error("Session storage is unavailable"); };
  const { sky, pageshow } = loadPage({ getItem: deny, setItem: deny }, [], { homepage: true });
  const first = sky.dataset.homeSky;
  assert.ok(["cirrus", "mint", "blush"].includes(first));
  pageshow({ persisted: true });
  assert.notEqual(sky.dataset.homeSky, first);
});

test("fine pointer moves coalesce and use the latest coordinates", () => {
  const first = loadPage({}, [], { homepage: true });
  const resting = new Map(first.properties);
  first.move(100, 100);
  first.move(800, 600);
  assert.deepEqual(first.properties, resting);
  assert.equal(first.flushFrames(), 1);
  assert.notDeepEqual(first.properties, resting);

  const second = loadPage({}, [], { homepage: true });
  second.move(800, 600);
  assert.equal(second.flushFrames(), 1);
  assert.deepEqual(first.properties, second.properties);
  for (const property of ["--cloud-x", "--cloud-y", "--cloud-focus-x", "--cloud-focus-y"]) {
    assert.ok(first.properties.get(property));
  }
});

test("touch events and disabled motion keep the sky still", () => {
  const touch = loadPage({}, [], { homepage: true });
  const touchResting = new Map(touch.properties);
  touch.move(800, 600, "touch");
  assert.equal(touch.flushFrames(), 0);
  assert.deepEqual(touch.properties, touchResting);

  const still = loadPage({}, [], { homepage: true, canMove: false });
  const stillResting = new Map(still.properties);
  still.move(800, 600);
  assert.equal(still.flushFrames(), 0);
  assert.deepEqual(still.properties, stillResting);
});

test("switching to reduced motion cancels queued cloud movement", () => {
  const page = loadPage({}, [], { homepage: true });
  const resting = new Map(page.properties);
  page.move(800, 600);
  assert.equal(page.flushFrames(), 1);
  assert.notDeepEqual(page.properties, resting);

  page.move(200, 200);
  page.disableMotion();
  assert.equal(page.flushFrames(), 0);
  assert.deepEqual(page.properties, resting);
});

function artStrip() {
  let position = 0;
  let onWheel;
  return {
    clientWidth: 200,
    get scrollLeft() { return position; },
    set scrollLeft(value) { position = Math.max(0, Math.min(value, 120)); },
    addEventListener(type, listener, options) {
      assert.equal(type, "wheel");
      assert.equal(options.passive, false);
      onWheel = listener;
    },
    wheel(deltaY, overrides = {}) {
      const event = {
        currentTarget: this,
        deltaX: 0,
        deltaY,
        deltaMode: 0,
        cancelable: true,
        defaultPrevented: false,
        preventDefault() { this.defaultPrevented = true; },
        ...overrides,
      };
      onWheel(event);
      return event.defaultPrevented;
    },
  };
}

test("the vertical wheel moves only its Art strip and yields at either end", () => {
  const paintings = artStrip();
  const art = artStrip();
  loadPage({}, [paintings, art]);

  assert.equal(paintings.wheel(-40), false);
  assert.equal(paintings.wheel(40), true);
  assert.equal(paintings.scrollLeft, 40);
  assert.equal(art.scrollLeft, 0);
  assert.equal(paintings.wheel(2, { deltaMode: 1 }), true);
  assert.equal(paintings.scrollLeft, 72);
  assert.equal(paintings.wheel(1, { deltaMode: 2 }), true);
  assert.equal(paintings.scrollLeft, 120);
  assert.equal(paintings.wheel(40), false);
  assert.equal(paintings.wheel(-40), true);
  assert.equal(paintings.scrollLeft, 80);
});

test("Art strips leave horizontal wheels and browser modifier gestures alone", () => {
  const art = artStrip();
  loadPage({}, [art]);

  assert.equal(art.wheel(40, { deltaX: 10 }), false);
  assert.equal(art.wheel(40, { shiftKey: true }), false);
  assert.equal(art.wheel(40, { ctrlKey: true }), false);
  assert.equal(art.wheel(40, { cancelable: false }), false);
  assert.equal(art.scrollLeft, 0);
});

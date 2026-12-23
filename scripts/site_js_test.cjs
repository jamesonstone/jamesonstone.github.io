const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/js/site.js"), "utf8");
const storageKey = "jamesonstone.headerEmoji";
const skyStorageKey = "jamesonstone.homeSky";
const blogArtStorageKey = "jamesonstone.blogFeatureImage";
const blogImages = ["/assets/first.webp", "/assets/second.webp", "/assets/third.webp"];

function loadPage(storage, strips = [], { homepage = false, blog = false, canMove = true } = {}) {
  const emoji = { textContent: "✨" };
  const blogImage = {
    src: blogImages[0],
    getAttribute: (name) => blogImage[name],
    setAttribute: (name, value) => { blogImage[name] = value; },
  };
  const blogTemplate = {
    content: { firstElementChild: { cloneNode: () => blogImage } },
    dataset: { blogFeatureImages: blogImages.join(",") },
    replaceWith: (image) => { blogTemplate.insertedSource = image.src; },
  };
  const properties = new Map();
  const skyListeners = new Map();
  const sky = {
    dataset: { homeSky: "" },
    addEventListener: (type, listener) => skyListeners.set(type, listener),
    getBoundingClientRect: () => ({ left: 40, top: 100, width: 800, height: 400 }),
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
        if (selector === "[data-blog-feature-images]" && blog) return blogTemplate;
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
    blogImage,
    blogTemplate,
    pageshow: windowListeners.get("pageshow"),
    sky,
    properties,
    move: (clientX, clientY, pointerType = "mouse") => {
      const event = { clientX, clientY, pointerType };
      skyListeners.get("pointermove")?.(event);
      windowListeners.get("pointermove")?.(event);
    },
    moveOutside: (clientX, clientY) => {
      windowListeners.get("pointermove")?.({ clientX, clientY, pointerType: "mouse" });
    },
    leaveSky: () => skyListeners.get("pointerleave")?.(),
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
  assert.ok(["cirrus", "blush", "sunset"].includes(original));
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
  assert.ok(["cirrus", "blush", "sunset"].includes(first));
  pageshow({ persisted: true });
  assert.notEqual(sky.dataset.homeSky, first);
});

test("blog entry and history restoration rotate the feature without repeating recent images", () => {
  const values = new Map();
  const storage = {
    getItem: (key) => values.get(key),
    setItem: (key, value) => values.set(key, value),
  };

  const first = loadPage(storage, [], { blog: true });
  assert.equal(first.blogImage.src, blogImages[0]);
  assert.equal(first.blogTemplate.insertedSource, blogImages[0]);
  first.pageshow({ persisted: false });
  assert.equal(first.blogImage.src, blogImages[0]);

  const second = loadPage(storage, [], { blog: true });
  assert.equal(second.blogImage.src, blogImages[1]);
  assert.equal(second.blogTemplate.insertedSource, blogImages[1]);
  first.pageshow({ persisted: true });
  assert.equal(first.blogImage.src, blogImages[2]);
  assert.equal(values.get(blogArtStorageKey), blogImages[2]);

  loadPage(storage);
  assert.equal(values.get(blogArtStorageKey), blogImages[2]);
});

test("blog history restoration rotates even with session storage disabled", () => {
  const deny = () => { throw new Error("Session storage is unavailable"); };
  const page = loadPage({ getItem: deny, setItem: deny }, [], { blog: true });
  const initialImage = page.blogImage.src;
  page.pageshow({ persisted: true });
  assert.notEqual(page.blogImage.src, initialImage);
  assert.ok(blogImages.includes(page.blogImage.src));
});

test("fine pointer moves coalesce and use coordinates relative to the hero", () => {
  const page = loadPage({}, [], { homepage: true });
  page.move(140, 150);
  page.move(640, 400);
  assert.equal(page.properties.size, 0);
  assert.equal(page.flushFrames(), 1);
  assert.deepEqual(Object.fromEntries(page.properties), {
    "--cloud-x": "26px",
    "--cloud-y": "18px",
    "--cloud-focus-x": "600px",
    "--cloud-focus-y": "300px",
  });

  page.move(240, 200);
  assert.equal(page.flushFrames(), 1);
  assert.deepEqual(Object.fromEntries(page.properties), {
    "--cloud-x": "-26px",
    "--cloud-y": "-18px",
    "--cloud-focus-x": "200px",
    "--cloud-focus-y": "100px",
  });
});

test("cloud motion settles when the pointer leaves the hero and stays still outside it", () => {
  const page = loadPage({}, [], { homepage: true });
  page.move(640, 400);
  assert.equal(page.flushFrames(), 1);
  assert.equal(page.properties.size, 4);

  page.move(240, 200);
  page.leaveSky();
  assert.equal(page.flushFrames(), 0);
  assert.equal(page.properties.size, 0);

  page.moveOutside(640, 550);
  assert.equal(page.flushFrames(), 0);
  assert.equal(page.properties.size, 0);

  page.move(640, 400);
  assert.equal(page.flushFrames(), 1);
  page.move(640, 550);
  assert.equal(page.flushFrames(), 1);
  assert.equal(page.properties.size, 0);
});

test("touch events and disabled motion keep the sky still", () => {
  const touch = loadPage({}, [], { homepage: true });
  const touchResting = new Map(touch.properties);
  touch.move(640, 400, "touch");
  assert.equal(touch.flushFrames(), 0);
  assert.deepEqual(touch.properties, touchResting);

  const still = loadPage({}, [], { homepage: true, canMove: false });
  const stillResting = new Map(still.properties);
  still.move(640, 400);
  assert.equal(still.flushFrames(), 0);
  assert.deepEqual(still.properties, stillResting);
});

test("switching to reduced motion cancels queued cloud movement", () => {
  const page = loadPage({}, [], { homepage: true });
  const resting = new Map(page.properties);
  page.move(640, 400);
  assert.equal(page.flushFrames(), 1);
  assert.notDeepEqual(page.properties, resting);

  page.move(240, 200);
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

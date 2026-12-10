const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/js/site.js"), "utf8");
const storageKey = "jamesonstone.headerEmoji";

function loadPage(storage, strips = []) {
  const emoji = { textContent: "✨" };
  let pageshow;
  vm.runInNewContext(script, {
    document: {
      querySelector: (selector) => selector === "[data-random-header-emoji]" ? emoji : null,
      querySelectorAll: (selector) => selector === ".art-strip" ? strips : [],
    },
    Math: { floor: Math.floor, random: () => 0.12 },
    window: {
      sessionStorage: storage,
      addEventListener: (type, listener) => {
        assert.equal(type, "pageshow");
        pageshow = listener;
      },
    },
  });
  return { emoji, pageshow };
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

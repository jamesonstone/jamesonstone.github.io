const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/js/site.js"), "utf8");
const storageKey = "jamesonstone.headerEmoji";

function loadPage(storage) {
  const emoji = { textContent: "✨" };
  let pageshow;
  vm.runInNewContext(script, {
    document: {
      querySelector: (selector) => selector === "[data-random-header-emoji]" ? emoji : null,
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

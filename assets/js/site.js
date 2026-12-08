(function () {
  var safeHeaderEmojis = ["✨", "📚", "📝", "💡", "🎨", "🧭", "🌿", "☕", "🪐", "💎"];
  var homeTaglines = ["Just put the AGI in the bag, bro.", "p(doom) = 0", "Let 👏 the 👏 RSI 👏 cook 👏", "model safety is an engineering problem", "model alignment to wat tho ????"];

  function getLastValue(storageKey) {
    try {
      return window.sessionStorage.getItem(storageKey);
    } catch (_error) {
      return null;
    }
  }

  function setLastValue(storageKey, value) {
    try {
      window.sessionStorage.setItem(storageKey, value);
    } catch (_error) {
      return;
    }
  }

  function pickValue(values, lastValue, displayedValue) {
    var choices = values.filter(function (value) {
      return value !== lastValue && value !== displayedValue;
    });
    var pool = choices.length > 0 ? choices : values;
    var index = Math.floor(Math.random() * pool.length);

    return pool[index];
  }

  function rotateText(selector, values, storageKey, restoring) {
    var target = document.querySelector(selector);
    if (!target) {
      return;
    }

    var displayedValue = target.textContent.trim();
    var lastValue = getLastValue(storageKey) || displayedValue;
    var value = pickValue(values, lastValue, restoring ? displayedValue : null);
    target.textContent = value;
    setLastValue(storageKey, value);
  }

  function rotatePageText(restoring) {
    rotateText("[data-random-header-emoji]", safeHeaderEmojis, "jamesonstone.headerEmoji", restoring);
    rotateText("[data-random-tagline]", homeTaglines, "jamesonstone.homeTagline");
  }

  rotatePageText(false);
  window.addEventListener("pageshow", function (event) {
    if (event.persisted) {
      rotatePageText(true);
    }
  });
}());

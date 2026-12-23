(function () {
  var safeHeaderEmojis = ["✨", "📚", "📝", "💡", "🎨", "🧭", "🌿", "☕", "🪐", "💎"];
  var homeTaglines = ["Just put the AGI in the bag, bro.", "p(doom) = 0", "Let 👏 the 👏 RSI 👏 cook 👏", "model safety is an engineering problem", "model alignment to wat tho ????"];
  var homeSkies = ["cirrus", "blush", "sunset"];
  var homeSkyKey = "jamesonstone.homeSky";
  var homeSky = document.querySelector("[data-home-sky]");
  var blogFeatureTemplate = document.querySelector("[data-blog-feature-images]");
  var blogFeatureImageKey = "jamesonstone.blogFeatureImage";
  var blogFeatureImage;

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

  function rotateHomeSky() {
    if (!homeSky) {
      return;
    }

    var sky = pickValue(homeSkies, getLastValue(homeSkyKey), homeSky.dataset.homeSky);
    homeSky.dataset.homeSky = sky;
    setLastValue(homeSkyKey, sky);
  }

  function rotateBlogFeatureImage(restoring) {
    if (!blogFeatureTemplate) {
      return;
    }

    var entering = !blogFeatureImage;
    if (entering) {
      blogFeatureImage = blogFeatureTemplate.content.firstElementChild.cloneNode(true);
    }
    var images = blogFeatureTemplate.dataset.blogFeatureImages.split(",");
    var displayedImage = blogFeatureImage.getAttribute("src");
    var image = pickValue(images, getLastValue(blogFeatureImageKey), restoring ? displayedImage : null);
    if (image !== displayedImage) {
      blogFeatureImage.setAttribute("src", image);
    }
    if (entering) {
      blogFeatureTemplate.replaceWith(blogFeatureImage);
    }
    setLastValue(blogFeatureImageKey, image);
  }

  function enableCloudDrift() {
    var canDrift = window.matchMedia("(prefers-reduced-motion: no-preference) and (any-hover: hover) and (any-pointer: fine)");
    var cloudProperties = ["--cloud-x", "--cloud-y", "--cloud-focus-x", "--cloud-focus-y"];
    var frame = null;
    var cursorX = 0;
    var cursorY = 0;

    function settleClouds() {
      if (frame !== null) {
        window.cancelAnimationFrame(frame);
        frame = null;
      }

      cloudProperties.forEach(function (property) {
        homeSky.style.removeProperty(property);
      });
    }

    function moveClouds() {
      frame = null;
      if (!canDrift.matches) {
        return;
      }

      var bounds = homeSky.getBoundingClientRect();
      var x = cursorX - bounds.left;
      var y = cursorY - bounds.top;
      if (x < 0 || x >= bounds.width || y < 0 || y >= bounds.height) {
        settleClouds();
        return;
      }

      homeSky.style.setProperty("--cloud-x", ((x / bounds.width - 0.5) * 104) + "px");
      homeSky.style.setProperty("--cloud-y", ((y / bounds.height - 0.5) * 72) + "px");
      homeSky.style.setProperty("--cloud-focus-x", x + "px");
      homeSky.style.setProperty("--cloud-focus-y", y + "px");
    }

    homeSky.addEventListener("pointermove", function (event) {
      if (!canDrift.matches || event.pointerType === "touch") {
        return;
      }

      cursorX = event.clientX;
      cursorY = event.clientY;
      if (frame === null) {
        frame = window.requestAnimationFrame(moveClouds);
      }
    }, { passive: true });

    homeSky.addEventListener("pointerleave", settleClouds);
    window.addEventListener("blur", settleClouds);
    canDrift.addEventListener("change", settleClouds);
  }

  function scrollArtStrip(event) {
    if (!event.cancelable || event.defaultPrevented || event.ctrlKey || event.shiftKey) {
      return;
    }

    var mode = event.deltaMode;
    if (event.deltaX || !event.deltaY) {
      return;
    }

    var strip = event.currentTarget;
    var distance = event.deltaY;
    if (mode === 1) {
      distance *= 16;
    } else if (mode === 2) {
      distance *= strip.clientWidth;
    }

    var before = strip.scrollLeft;
    strip.scrollLeft += distance;
    if (strip.scrollLeft !== before) {
      event.preventDefault();
    }
  }

  document.querySelectorAll(".art-strip").forEach(function (strip) {
    strip.addEventListener("wheel", scrollArtStrip, { passive: false });
  });

  rotatePageText(false);
  rotateBlogFeatureImage(false);
  if (homeSky) {
    rotateHomeSky();
    enableCloudDrift();
  }
  window.addEventListener("pageshow", function (event) {
    if (event.persisted) {
      rotatePageText(true);
      rotateHomeSky();
      rotateBlogFeatureImage(true);
    }
  });
}());

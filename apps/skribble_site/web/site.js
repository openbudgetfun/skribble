// Progressive enhancement for skribble.dev. Every control works and every
// drawing is visible without this file; it adds draw-on reveals, the theme
// toggle, copy buttons, live slider values, and seed shuffling.
(function () {
  "use strict";

  var root = document.documentElement;

  // Replays the draw-on animation inside an element.
  function redraw(element) {
    element.classList.remove("is-in");
    void element.getBoundingClientRect();
    element.classList.add("is-in");
  }

  // Reveal sections and draw their ink as they scroll into view, once the
  // page's fonts are in (see the inline script in <head>).
  function startReveals() {
  var targets = document.querySelectorAll(".draw, .reveal");
  if ("IntersectionObserver" in window) {
    var observer = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          entry.target.classList.add("is-in");
          observer.unobserve(entry.target);
        });
      },
      { rootMargin: "0px 0px -8% 0px", threshold: 0.12 },
    );
    targets.forEach(function (target) {
      observer.observe(target);
    });
  } else {
    targets.forEach(function (target) {
      target.classList.add("is-in");
    });
  }
  }
  if (root.classList.contains("inking")) {
    document.addEventListener("skribble:inked", startReveals, { once: true });
  } else {
    startReveals();
  }

  // The clouds lean towards the pointer: each moves by its own depth, so the
  // sky drifts apart like layers of paper. Only for a fine pointer, and never
  // when the reader asked for less motion.
  var still = window.matchMedia("(prefers-reduced-motion: reduce)");
  var fine = window.matchMedia("(hover: hover) and (pointer: fine)");
  document.querySelectorAll(".spring").forEach(function (stage) {
    var frame = 0;
    stage.addEventListener("pointermove", function (event) {
      if (still.matches || !fine.matches || frame) return;
      frame = requestAnimationFrame(function () {
        frame = 0;
        var box = stage.getBoundingClientRect();
        var x = ((event.clientX - box.left) / box.width) * 2 - 1;
        var y = ((event.clientY - box.top) / box.height) * 2 - 1;
        stage.style.setProperty("--mx", x.toFixed(3));
        stage.style.setProperty("--my", y.toFixed(3));
      });
    });
    stage.addEventListener("pointerleave", function () {
      stage.style.setProperty("--mx", "0");
      stage.style.setProperty("--my", "0");
    });
  });

  // Light and dark paper, remembered per browser.
  var toggle = document.querySelector(".theme-toggle");
  if (toggle) {
    var media = window.matchMedia("(prefers-color-scheme: dark)");
    var isDark = function () {
      return root.dataset.theme
        ? root.dataset.theme === "dark"
        : media.matches;
    };
    var label = function () {
      toggle.setAttribute(
        "aria-label",
        isDark() ? "Switch to light paper" : "Switch to dark paper",
      );
    };
    toggle.hidden = false;
    label();
    toggle.addEventListener("click", function () {
      root.dataset.theme = isDark() ? "light" : "dark";
      try {
        localStorage.setItem("skribble-theme", root.dataset.theme);
      } catch (error) {}
      label();
    });
    media.addEventListener("change", label);
  }

  // Copy buttons.
  document.querySelectorAll("[data-copy]").forEach(function (button) {
    button.addEventListener("click", function () {
      if (!navigator.clipboard) return;
      navigator.clipboard.writeText(button.dataset.copy).then(function () {
        var text = button.textContent;
        button.textContent = "Copied!";
        setTimeout(function () {
          button.textContent = text;
        }, 1600);
      });
    });
  });

  // Live values next to range inputs.
  document.querySelectorAll('input[type="range"][id]').forEach(function (input) {
    var output = document.querySelector('output[for="' + input.id + '"]');
    if (!output || input.id === "hero-pen") return;
    input.addEventListener("input", function () {
      output.textContent = input.value;
      input.parentElement.style.setProperty("--v", input.value);
    });
  });

  const notebook = document.querySelector(".notebook");
  if (notebook) {
    const tasks = Array.from(notebook.querySelectorAll(".note-tasks li"));
    const butterfly = notebook.querySelector(".skribble-butterfly");
    const header = notebook.querySelector(".note-head");
    function updateNotebook() {
      const pending = tasks.filter((row) => !row.querySelector("input").checked);
      const next = pending[0];
      const done = tasks.length - pending.length;
      const name = next?.querySelector(".task-label").textContent.trim();
      const count = notebook.querySelector(".note-count");
      count.textContent = done + "/" + tasks.length;
      count.setAttribute("aria-label", count.textContent + (next ? " complete. Next, " + name : " complete!"));
      notebook.querySelector("progress").value = done;
      notebook.querySelector(".note-hint span").textContent =
        !next ? "All done!" : pending.length === 1 ? "One to go!" : "Try a checkbox";
      for (const row of tasks) {
        if (row === next) row.setAttribute("aria-current", "step");
        else row.removeAttribute("aria-current");
      }
      moveSkribbleGuide(butterfly, next || header);
    }
    notebook.addEventListener("change", updateNotebook);
    updateNotebook();
  }

  // The phone's pen slider redraws the phone with another pen.
  var pens = ["gentle", "playful", "expressive"];
  var names = ["Gentle", "Playful", "Expressive"];
  var penSlider = document.getElementById("hero-pen");
  var phone = document.querySelector(".phone");
  if (penSlider && phone) {
    var penName = document.querySelector('output[for="hero-pen"]');
    penSlider.addEventListener("input", function () {
      var index = Number(penSlider.value);
      phone.dataset.pen = pens[index];
      penSlider.setAttribute("aria-valuetext", names[index]);
      if (penName) penName.textContent = names[index];
      redraw(phone);
    });
  }

  // The install command follows the chosen font family. Recursive families
  // add the command that prints the faces an app declares in its pubspec.
  var fontInstall = document.querySelector("[data-font-install]");
  document.querySelectorAll('input[name="font-family"]').forEach(function (input) {
    input.addEventListener("change", function () {
      if (fontInstall && input.checked) {
        fontInstall.textContent = input.dataset.install;
        var copy = fontInstall.parentElement.querySelector("[data-copy]");
        if (copy) copy.dataset.copy = input.dataset.install;
      }
    });
  });

  // The specimen's weight slider.
  var weight = document.getElementById("font-weight");
  var lab = document.querySelector(".font-lab");
  if (weight && lab) {
    weight.addEventListener("input", function () {
      lab.style.setProperty("--specimen-weight", weight.value);
    });
  }

  // Shuffle the fill gallery through its pre-drawn seeds. The page holds
  // the first seed; the others arrive from data-more as the gallery comes
  // near, or on the first shuffle.
  var gallery = document.querySelector(".fill-grid");
  var shuffle = document.querySelector("[data-shuffle]");
  if (gallery && shuffle) {
    var more = null;
    var loadMore = function () {
      if (more) return more;
      more = fetch(gallery.dataset.more)
        .then(function (response) {
          if (!response.ok) throw new Error(response.statusText);
          return response.text();
        })
        .then(function (html) {
          var holder = document.createElement("template");
          holder.innerHTML = html;
          var arts = gallery.querySelectorAll(".fill-art");
          holder.content.querySelectorAll("[data-card]").forEach(function (card) {
            var art = arts[Number(card.dataset.card)];
            if (art) art.append.apply(art, Array.from(card.children));
          });
        })
        .catch(function () {
          more = null;
        });
      return more;
    };
    if ("IntersectionObserver" in window) {
      var near = new IntersectionObserver(
        function (entries) {
          if (!entries.some(function (entry) { return entry.isIntersecting; })) return;
          near.disconnect();
          loadMore();
        },
        { rootMargin: "600px 0px" },
      );
      near.observe(gallery);
    }
    shuffle.addEventListener("click", function () {
      loadMore().then(function () {
        if (gallery.querySelectorAll(".seed--1").length === 0) return;
        gallery.dataset.seed = String((Number(gallery.dataset.seed) + 1) % 3);
        gallery.querySelectorAll(".fill-card").forEach(redraw);
      });
    });
  }

  // The font tester shows each family's name in its own lettering. Those
  // faces load only once the tester comes near, so the first visit does
  // not download six fonts it cannot see yet.
  if (lab) {
    var showFaces = function () {
      lab.classList.add("faces-in");
    };
    if ("IntersectionObserver" in window) {
      var labNear = new IntersectionObserver(
        function (entries) {
          if (!entries.some(function (entry) { return entry.isIntersecting; })) return;
          labNear.disconnect();
          showFaces();
        },
        { rootMargin: "800px 0px" },
      );
      labNear.observe(lab);
    } else {
      showFaces();
    }
  }
})();

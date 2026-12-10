// Site scripts: link flash, glossary tooltips, collapsible proofs and equation references.
// Loaded once from _includes/footer/custom.html with <script defer>.
//
// Loading order (why defer works):
// - Deferred scripts run in document order once the page has been parsed, before
//   DOMContentLoaded. MathJax (deferred, in the <head>) has therefore already run,
//   and the theme's main.min.js (an ordinary script after the footer) too.
// - The click handlers below listen in the capture phase on document, so they always
//   run before Minimal Mistakes' SmoothScroll, which listens in the bubble phase,
//   whatever order the scripts load in.
// - Anything that needs MathJax's output (equation ids) waits for window load and
//   then MathJax.startup.promise, which resolves once typesetting has finished.
(function () {
  "use strict";

  // ------------------------------------------------------------------
  // Shared helpers
  // ------------------------------------------------------------------

  var BOXES = ".theorem, .proposition, .lemma, .corollary, .definition, .example, .exercise";
  var SCROLL = { offset: 20, speed: 400, speedAsDuration: true, durationMax: 500 }; // as in the theme
  var scroller; // the theme's SmoothScroll, created on first use

  // the element a #hash points to, or null
  function targetOf(hash) {
    if (!hash || hash.length < 2) return null;
    var id = hash.slice(1);
    try { id = decodeURIComponent(id); } catch (e) {}
    return document.getElementById(id);
  }

  // open every closed proof around el; returns true if anything opened
  function openProofsAround(el) {
    var opened = false;
    for (var d = el && el.closest("details.proof"); d; d = d.parentElement && d.parentElement.closest("details.proof")) {
      if (!d.open) { d.open = true; opened = true; }
    }
    return opened;
  }

  // the link-target highlight (.is-flashed in custom.css)
  function flash(el) {
    el.classList.remove("is-flashed");
    void el.offsetWidth; // restart the animation if it is already set
    el.classList.add("is-flashed");
  }

  // run fn once MathJax has finished typesetting (or straight away on pages without it)
  function afterMathJax(fn) {
    if (window.MathJax && MathJax.startup && MathJax.startup.promise) MathJax.startup.promise.then(fn);
    else fn();
  }

  // ------------------------------------------------------------------
  // Link flash: Minimal Mistakes scrolls to in-page links with JavaScript, which
  // changes the URL without updating :target, so flash the target ourselves once
  // scrolling stops: a box, a paragraph (an empty <span id> flashes the paragraph
  // it sits in) or a whole displayed equation.
  // ------------------------------------------------------------------

  document.addEventListener("scrollStop", function (event) {
    var target = event.detail && event.detail.anchor;
    if (!target || !target.classList) return;
    var equation = target.closest("mjx-container");
    if (equation) { flash(equation); return; }
    if (target.tagName === "SPAN" && target.parentElement) target = target.parentElement;
    if (!target.matches(BOXES) && target.tagName !== "P") return;
    flash(target);
  });

  // ------------------------------------------------------------------
  // Glossary tooltips (_includes/term.html). CSS shows them on hover and focus;
  // this adds tapping on touch screens, Escape to dismiss, and keeping each
  // tooltip inside the screen edges.
  // ------------------------------------------------------------------

  (function () {
    var EDGE = 16; // px to keep between a tooltip and the screen edge
    var glosses = document.querySelectorAll(".gloss");
    if (!glosses.length) return;

    function place(gloss) {
      var tip = gloss.querySelector(".gloss-tip");
      if (!tip) return;
      gloss.classList.remove("is-above");
      tip.style.setProperty("--gloss-shift", "0px");
      var rect = tip.getBoundingClientRect();
      var width = document.documentElement.clientWidth;
      var shift = 0;
      if (rect.right > width - EDGE) shift = width - EDGE - rect.right;
      if (rect.left + shift < EDGE) shift = EDGE - rect.left;
      tip.style.setProperty("--gloss-shift", shift + "px");
      // flip above the term if it would run off the bottom and there is room above
      if (rect.bottom > window.innerHeight - EDGE &&
          gloss.getBoundingClientRect().top > rect.height + 2 * EDGE) {
        gloss.classList.add("is-above");
      }
    }

    function closeAll(except) {
      document.querySelectorAll(".gloss.is-open").forEach(function (gloss) {
        if (gloss !== except) gloss.classList.remove("is-open");
      });
    }

    glosses.forEach(function (gloss) {
      var term = gloss.querySelector(".gloss-term");
      gloss.addEventListener("mouseenter", function () { place(gloss); });
      gloss.addEventListener("focusin", function () { place(gloss); });
      gloss.addEventListener("mouseleave", function () {
        gloss.classList.remove("is-dismissed");
      });
      gloss.addEventListener("focusout", function (event) {
        if (!gloss.contains(event.relatedTarget)) {
          gloss.classList.remove("is-dismissed", "is-open");
        }
      });
      term.addEventListener("click", function () {
        var open = !gloss.classList.contains("is-open");
        closeAll(gloss);
        gloss.classList.remove("is-dismissed");
        gloss.classList.toggle("is-open", open);
        if (open) place(gloss);
        else term.blur(); // otherwise focus would keep it showing
      });
    });

    // tapping or clicking anywhere else closes open tooltips
    document.addEventListener("click", function (event) {
      if (!(event.target.closest && event.target.closest(".gloss"))) closeAll();
    });

    document.addEventListener("keydown", function (event) {
      if (event.key !== "Escape") return;
      glosses.forEach(function (gloss) {
        if (gloss.classList.contains("is-open") || gloss.matches(":hover") ||
            gloss.matches(":focus-within")) {
          gloss.classList.remove("is-open");
          gloss.classList.add("is-dismissed");
        }
      });
    });
  })();

  // ------------------------------------------------------------------
  // Collapsible proofs (<details class="proof">): open a closed proof when a link
  // points inside it, and expand every proof for printing.
  // ------------------------------------------------------------------

  // Clicks: run before Minimal Mistakes' smooth scrolling (capture phase), so
  // it scrolls to the target's position with the proof already open.
  document.addEventListener("click", function (event) {
    var link = event.target.closest && event.target.closest('a[href*="#"]');
    if (!link || link.pathname !== location.pathname) return;
    openProofsAround(targetOf(link.hash));
  }, true);

  // back/forward navigation to a target inside a closed proof
  window.addEventListener("hashchange", function () {
    var target = targetOf(location.hash);
    if (openProofsAround(target)) target.scrollIntoView();
  });

  // Printing: expand closed proofs, then restore them afterwards
  var openedForPrint = [];
  window.addEventListener("beforeprint", function () {
    document.querySelectorAll("details.proof:not([open])").forEach(function (d) {
      d.open = true;
      openedForPrint.push(d);
    });
  });
  window.addEventListener("afterprint", function () {
    openedForPrint.forEach(function (d) { d.open = false; });
    openedForPrint = [];
  });

  // ------------------------------------------------------------------
  // Equation references (\eqref): MathJax makes them links that jump instantly and
  // that the theme's smooth scrolling doesn't see (data-mjx-href, no href).
  // Scroll to them the theme's way instead, open a closed proof around the target,
  // flash the equation (via scrollStop above), and ignore (???) links to labels
  // that don't exist.
  // ------------------------------------------------------------------

  document.addEventListener("click", function (event) {
    var link = event.target.closest && event.target.closest("mjx-container a[data-mjx-href]");
    if (!link) return;
    event.preventDefault();
    event.stopPropagation(); // keep MathJax's own jump from running
    var href = link.getAttribute("data-mjx-href");
    if (!href || href.charAt(0) !== "#" || href.length < 2) return; // (???): undefined label
    var target = targetOf(href);
    if (!target) return;
    openProofsAround(target);
    if (!scroller && window.SmoothScroll) scroller = new SmoothScroll();
    if (scroller) {
      scroller.animateScroll(target, link, SCROLL); // updates the URL, then fires scrollStop
    } else {
      history.pushState(null, "", "#" + encodeURIComponent(target.id));
      target.scrollIntoView();
      flash(target.closest("mjx-container") || target);
    }
  }, true);

  // ------------------------------------------------------------------
  // Page load with a #hash. The browser looks for the target before MathJax has
  // made equation ids, and doesn't open a closed proof for them, so once
  // typesetting has finished: open any proof around the target, and scroll to it
  // (an equation also flashes; scroll-margin-top in custom.css keeps it off the
  // top edge).
  // ------------------------------------------------------------------

  window.addEventListener("load", function () {
    afterMathJax(function () {
      var target = targetOf(location.hash);
      var opened = openProofsAround(target);
      var equation = location.hash.indexOf("#mjx-eqn") === 0 && target && target.closest("mjx-container");
      if (equation) {
        target.scrollIntoView();
        flash(equation);
      } else if (opened) {
        target.scrollIntoView();
      }
    });
  });
})();

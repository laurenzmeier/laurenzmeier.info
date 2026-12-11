// Laurenz Meier, site script: active menu item, fountain-pen underline,
// external links in a new tab, publication search and filter.
(() => {
  // Fountain-pen stroke: starts thin, gets slightly thicker towards the end, new shape on every page load.
  const pen = w => {
    const r = (a, b) => a + Math.random() * (b - a);
    const n = 36, L = w + r(4, 12), sl = r(-2.2, 1.2), amp = r(.4, 1.4), fr = r(1.2, 2.6), ph = r(0, 6.3), tmax = r(1.3, 1.7), tmin = r(.45, .6);
    const up = [], dn = [];
    for (let i = 0; i <= n; i++) {
      const s = i / n, x = s * L, y = 6 + sl * s + amp * Math.sin(fr * Math.PI * s + ph) + (s < .08 ? (.08 - s) * 14 : 0);
      const th = (tmin + (tmax - tmin) * Math.pow(s, 1.4)) * (s > .96 ? .55 + .45 * (1 - s) / .04 : 1);
      up.push([x, y - th / 2]); dn.push([x, y + th / 2]);
    }
    const pts = up.concat(dn.reverse()), W = (L + 4).toFixed(0);
    return `<svg class="ink" width="${W}" height="14" viewBox="0 0 ${W} 14" aria-hidden="true"><path d="M${pts.map(p => p[0].toFixed(2) + " " + p[1].toFixed(2)).join("L")}Z"/></svg>`;
  };

  // Active menu item
  const file = (location.pathname.split("/").pop() || "index.html").replace(/\.html$/, "") || "index";
  const current = [...document.querySelectorAll("nav.main a")].find(a => a.getAttribute("href").replace(/\.html$/, "") === file);
  if (current) {
    current.setAttribute("aria-current", "page");
    // wait for the web font so the stroke matches the word's width
    (document.fonts ? document.fonts.ready : Promise.resolve()).then(() => current.insertAdjacentHTML("beforeend", pen(current.offsetWidth)));
  }

  // External links open in a new tab
  document.querySelectorAll("a[href^='http']").forEach(a => {
    if (a.host !== location.host) { a.target = "_blank"; a.rel = "noopener"; }
  });

  // Publications: search and filter
  const pl = document.getElementById("pl");
  if (pl) {
    const st = { q: "", k: "all" };
    const draw = () => {
      const q = st.q.trim().toLowerCase();
      let any = false;
      pl.querySelectorAll(".yr").forEach(y => {
        let vis = 0;
        y.querySelectorAll(".pub").forEach(p => {
          const ok = (st.k === "all" || p.dataset.kind === st.k) && (!q || p.dataset.search.includes(q));
          p.hidden = !ok; if (ok) vis++;
        });
        y.hidden = !vis; if (vis) any = true;
      });
      document.getElementById("none").hidden = any;
    };
    document.getElementById("q").addEventListener("input", e => { st.q = e.target.value; draw(); });
    const g = document.getElementById("kind");
    g.addEventListener("click", e => {
      const b = e.target.closest("button"); if (!b) return;
      st.k = b.dataset.v;
      g.querySelectorAll("button").forEach(x => x.setAttribute("aria-pressed", x === b));
      draw();
    });
  }
})();

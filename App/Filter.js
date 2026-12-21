(() => {
  const blocked = path => /^\/(?:reels?|explore|share\/reels?)(?:\/|$)/i.test(path)
    || /^\/[^/]+\/reels\/?$/i.test(path) && !/^\/(stories|direct|p)\//i.test(path);
  if (typeof document === "undefined") { module.exports = blocked; return; }
  const match = href => {
    try {
      const u = new URL(href, location.href);
      return ["www.instagram.com","instagram.com","m.instagram.com"].includes(u.hostname)
        && blocked(u.pathname);
    } catch { return false; }
  };
  function refresh() {
    if (blocked(location.pathname)) { location.replace("/"); return; }
    if (!document.head) return;
    if (!document.getElementById("quietframe-style")) {
      const css = document.createElement("style");
      css.id = "quietframe-style";
      css.textContent = 'a[data-qf],article[data-qf-post]{display:none!important}';
      document.head.append(css);
    }
    document.querySelectorAll("a[href],a[data-qf]").forEach(a =>
      a.toggleAttribute("data-qf", match(a.href)));
    document.querySelectorAll("article").forEach(post =>
      post.toggleAttribute("data-qf-post", location.pathname === "/" &&
        !!post.querySelector("a[data-qf]") && !!post.querySelector("video")));
  }
  document.addEventListener("click", e => {
    const a = e.target.closest?.("a[href]");
    if (a && match(a.href)) { e.preventDefault(); e.stopImmediatePropagation(); }
  }, true);
  for (const key of ["pushState","replaceState"]) {
    const original = history[key];
    history[key] = function(...args) {
      if (args[2] && match(args[2])) return;
      const result = original.apply(this,args);
      schedule();
      return result;
    };
  }
  let pending = false;
  function schedule() {
    if (pending) return;
    pending = true;
    requestAnimationFrame(() => { pending = false; refresh(); });
  }
  new MutationObserver(schedule).observe(document, {
    subtree:true, childList:true, attributes:true, attributeFilter:["href"]
  });
  addEventListener("popstate", schedule);
  addEventListener("pageshow", schedule);
  schedule();
})();

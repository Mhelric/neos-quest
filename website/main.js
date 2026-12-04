// Pixel sprite animator: steps through one row of a sprite sheet.
(() => {
  const reduce = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const sprites = [...document.querySelectorAll(".spr")].map((el) => {
    const cell = +el.dataset.cell, cols = +el.dataset.cols, k = +el.dataset.scale, row = +(el.dataset.row || 0);
    const size = cell * k;
    Object.assign(el.style, {
      width: size + "px", height: size + "px", backgroundImage: `url(${el.dataset.src})`,
      backgroundSize: `${cols * size}px ${3 * size}px`, backgroundPosition: `0 ${-row * size}px`,
    });
    return { el, cols, size, row, fps: +el.dataset.fps, frame: 0, acc: 0 };
  });
  if (reduce) return;
  let last = performance.now();
  const tick = (now) => {
    const dt = (now - last) / 1000; last = now;
    for (const s of sprites) {
      s.acc += dt;
      const step = 1 / s.fps;
      if (s.acc >= step) {
        s.frame = (s.frame + Math.floor(s.acc / step)) % s.cols; s.acc %= step;
        s.el.style.backgroundPosition = `${-s.frame * s.size}px ${-s.row * s.size}px`;
      }
    }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
})();

// Music: try to play on load; browsers usually block sound until the first interaction,
// so we start on the first click/key/touch unless the visitor has turned music off.
(() => {
  const bgm = document.getElementById("bgm");
  const btn = document.getElementById("soundBtn");
  const label = btn.querySelector(".sound-label");
  const press = document.getElementById("pressStart");
  const video = document.getElementById("trailerVideo");
  const KEY = "nq-music";
  bgm.volume = 0.45;
  let wanted = localStorage.getItem(KEY) !== "off";

  const render = () => {
    const on = !bgm.paused;
    btn.setAttribute("aria-pressed", String(on));
    btn.setAttribute("aria-label", on ? "Turn music off" : "Turn music on");
    label.textContent = on ? "Music on" : "Music off";
    if (on || !wanted) press.classList.add("hide");
  };
  const play = () => bgm.play().then(render).catch(render);

  btn.addEventListener("click", (e) => {
    e.stopPropagation();
    if (bgm.paused) { wanted = true; localStorage.setItem(KEY, "on"); play(); }
    else { wanted = false; localStorage.setItem(KEY, "off"); bgm.pause(); render(); }
  });

  const firstTouch = (e) => {
    if (e.target.closest && e.target.closest("#soundBtn, video")) return;
    if (wanted && bgm.paused && !(video && !video.paused)) play();
    ["pointerdown", "keydown", "touchstart"].forEach((t) => removeEventListener(t, firstTouch));
  };
  ["pointerdown", "keydown", "touchstart"].forEach((t) => addEventListener(t, firstTouch, { passive: true }));

  // The trailer has its own soundtrack: pause the site music while it plays.
  let resume = false;
  if (video) {
    video.addEventListener("play", () => { resume = !bgm.paused; bgm.pause(); render(); press.classList.add("hide"); });
    const back = () => { if (resume && wanted) play(); resume = false; };
    video.addEventListener("pause", back);
    video.addEventListener("ended", back);
  }

  bgm.addEventListener("play", render);
  bgm.addEventListener("pause", render);
  if (wanted) play(); else render();
})();

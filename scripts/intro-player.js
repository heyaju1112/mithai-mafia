/* Original HD startup movie. Never wait for a user to begin playback.
   If audible autoplay is blocked, play silently and allow optional unmuting. */
(() => {
  "use strict";
  let overlay, video, startupTimer, stallTimer, deadlineTimer;
  const api = {
    state: "idle",
    start(soundEnabled) {
      if (api.state !== "idle") return api.state !== "error";
      api.state = "loading";
      try {
        overlay = document.createElement("div");
        overlay.id = "mittai-intro";
        Object.assign(overlay.style, {
          position: "fixed", inset: "0", zIndex: "2147483647",
          background: "#000", display: "grid", placeItems: "center",
          overflow: "hidden"
        });
        video = document.createElement("video");
        video.src = "startup-intro.mp4";
        video.playsInline = true;
        video.setAttribute("playsinline", "");
        video.preload = "auto";
        video.controls = false;
        video.disablePictureInPicture = true;
        video.setAttribute("disableRemotePlayback", "");
        video.muted = !soundEnabled;
        video.defaultMuted = !soundEnabled;
        video.volume = 1;
        Object.assign(video.style, {
          width: "100%", height: "100%", position: "absolute", inset: "0",
          objectFit: "contain", background: "#000"
        });
        overlay.append(video);
        document.body.append(overlay);

        // Never let failed media or a missing ended event leave a black
        // overlay over the game. These deadlines are independent of Godot.
        deadlineTimer = setTimeout(() => finish("done"), 30000);
        startupTimer = setTimeout(() => finish("done"), 12000);
        const active = () => api.state === "loading" || api.state === "playing";
        async function autoplay() {
          try {
            await video.play();
          } catch (error) {
            if (!active()) return;
            if (error.name !== "NotAllowedError" || video.muted) {
              finish("error");
              return;
            }
            // Audible autoplay was blocked. Muted autoplay must never
            // render a prompt or delay access to the game.
            video.muted = true;
            video.defaultMuted = true;
            video.setAttribute("muted", "");
            try { await video.play(); }
            catch (_) { finish("error"); }
          }
        }
        // Optional and invisible, never a required playback action.
        if (soundEnabled) {
          overlay.addEventListener("pointerdown", () => {
            if (active() && video.muted) {
              video.muted = false;
              video.defaultMuted = false;
              video.removeAttribute("muted");
              video.play().catch(() => {
                if (active()) { video.muted = true; video.play().catch(() => finish("error")); }
              });
            }
          });
        }
        video.addEventListener("playing", () => {
          if (!active()) return;
          clearTimeout(startupTimer);
          api.state = "playing";
          clearInterval(stallTimer);
          let last = video.currentTime;
          let stagnant = 0;
          stallTimer = setInterval(() => {
            if (!active()) return;
            if (video.ended || (Number.isFinite(video.duration) &&
                video.currentTime >= video.duration - 0.05)) {
              finish("done");
              return;
            }
            if (document.hidden) { stagnant = 0; last = video.currentTime; return; }
            if (video.currentTime > last + 0.01) stagnant = 0;
            else if (++stagnant >= 5) { finish("error"); return; }
            last = video.currentTime;
          }, 1000);
        });
        video.addEventListener("ended", () => finish("done"), {once: true});
        video.addEventListener("error", () => finish("error"), {once: true});
        autoplay();
        return true;
      } catch (_) {
        finish("error");
        return false;
      }
    }
  };
  function finish(state) {
    if (api.state === "done" || api.state === "error") return;
    // Reveal the already rendered game before attempting media cleanup.
    api.state = state;
    if (overlay) { overlay.style.display = "none"; overlay.remove(); }
    clearTimeout(startupTimer);
    clearTimeout(deadlineTimer);
    clearInterval(stallTimer);
    if (video) {
      try { video.pause(); video.removeAttribute("src"); video.load(); }
      catch (_) { /* The overlay has already been removed. */ }
    }
    overlay = null;
    video = null;
  }
  window.MittaiIntro = api;
})();

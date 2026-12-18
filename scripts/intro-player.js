/* Native HTML video: plays the original 720p H.264/AAC intro.
   Audio begins only when unmuted autoplay is permitted or the player taps. */
(() => {
  "use strict";
  let overlay, video, prompt, stallTimer, startupTimer;
  const api = {
    state: "idle",
    start(soundEnabled) {
      if (api.state !== "idle") return api.state !== "error";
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
        prompt = document.createElement("button");
        prompt.type = "button";
        prompt.textContent = "Tap to play intro";
        prompt.setAttribute("aria-label", soundEnabled ? "Play intro with sound" : "Play intro");
        Object.assign(prompt.style, {
          display: "none", position: "relative", zIndex: "1",
          padding: "16px 28px", border: "2px solid #ffe38d", borderRadius: "32px",
          background: "linear-gradient(#f660aa,#ae185b)", color: "#fff",
          font: "bold 18px system-ui,sans-serif", cursor: "pointer",
          boxShadow: "0 6px 24px #0009", touchAction: "manipulation"
        });
        overlay.append(video, prompt);
        document.body.append(overlay);
        api.state = "loading";
        const play = () => {
          if (api.state === "done" || api.state === "error") return;
          api.state = "loading";
          prompt.style.display = "none";
          clearTimeout(startupTimer);
          startupTimer = setTimeout(() => finish("error"), 25000);
          video.play().catch(error => {
            if (api.state === "done" || api.state === "error") return;
            clearTimeout(startupTimer);
            if (error.name === "NotAllowedError") {
              api.state = "gesture";
              prompt.style.display = "block";
              prompt.focus({preventScroll:true});
            } else {
              finish("error");
            }
          });
        };
        prompt.addEventListener("click", play);
        video.addEventListener("playing", () => {
          clearTimeout(startupTimer);
          api.state = "playing";
          prompt.style.display = "none";
          clearInterval(stallTimer);
          let last = video.currentTime;
          let stagnant = 0;
          stallTimer = setInterval(() => {
            if (document.hidden) { stagnant = 0; return; }
            if (video.currentTime > last + 0.01) stagnant = 0;
            else if (++stagnant >= 15) finish("error");
            last = video.currentTime;
          }, 1000);
        });
        video.addEventListener("ended", () => finish("done"), {once: true});
        video.addEventListener("error", () => finish("error"), {once: true});
        play();
        return true;
      } catch (_) {
        finish("error");
        return false;
      }
    }
  };
  function finish(state) {
    clearTimeout(startupTimer);
    clearInterval(stallTimer);
    api.state = state;
    if (video) { video.pause(); video.removeAttribute("src"); video.load(); }
    if (overlay) overlay.remove();
    const canvas = document.querySelector("canvas");
    if (canvas) canvas.focus({preventScroll:true});
  }
  window.MittaiIntro = api;
})();

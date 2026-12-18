/* Original HD video begins while the Godot engine downloads.
   Audible autoplay is attempted first; restricted browsers use muted playback
   rather than blocking startup. A natural first interaction can unlock audio. */
(() => {
  "use strict";
  const SOUND_KEY = "mittai.sound.enabled";
  const gestureEvents = ["pointerdown", "pointerup", "touchend", "click", "keydown"];
  let overlay, video, startupTimer, stallTimer, deadlineTimer, holdTimer;
  let ready = false, wantsSound = true, unlocking = false;
  const active = () => api.state === "loading" || api.state === "playing";
  const readSound = () => {
    try { return localStorage.getItem(SOUND_KEY) !== "false"; }
    catch (_) { return true; }
  };
  const api = {
    state: "idle",
    startEarly() {
      return start(readSound());
    },
    connectGame(soundEnabled) {
      ready = true;
      if (api.state === "idle") start(soundEnabled);
      api.setSoundEnabled(soundEnabled);
      // The game finished loading during the completed video's hold frame.
      if (!active()) removeOverlay();
      return active();
    },
    setSoundEnabled(enabled) {
      wantsSound = Boolean(enabled);
      try { localStorage.setItem(SOUND_KEY, String(wantsSound)); } catch (_) {}
      if (!wantsSound && video) {
        video.muted = true;
        video.defaultMuted = true;
        video.setAttribute("muted", "");
      }
    }
  };
  function start(soundEnabled) {
    if (api.state !== "idle") return active();
    wantsSound = Boolean(soundEnabled);
    api.state = "loading";
    try {
      overlay = document.createElement("div");
      overlay.id = "mittai-intro";
      Object.assign(overlay.style, {
        position: "fixed", inset: "0", zIndex: "2147483647",
        background: "#180c26", display: "grid", placeItems: "center",
        overflow: "hidden"
      });
      video = document.createElement("video");
      video.playsInline = true;
      video.setAttribute("playsinline", "");
      video.preload = "auto";
      video.controls = false;
      video.disablePictureInPicture = true;
      video.setAttribute("disableRemotePlayback", "");
      video.muted = !wantsSound;
      video.defaultMuted = !wantsSound;
      if (!wantsSound) video.setAttribute("muted", "");
      video.volume = 1;
      Object.assign(video.style, {
        width: "100%", height: "100%", position: "absolute", inset: "0",
        objectFit: "contain", background: "#180c26"
      });
      overlay.append(video);
      document.body.append(overlay);

      // Decoding and playback are independent from the engine startup.
      deadlineTimer = setTimeout(() => finish("error"), 30000);
      startupTimer = setTimeout(() => finish("error"), 12000);
      video.addEventListener("playing", () => {
        if (!active()) return;
        clearTimeout(startupTimer);
        api.state = "playing";
        clearInterval(stallTimer);
        let previous = video.currentTime;
        let stagnant = 0;
        stallTimer = setInterval(() => {
          if (!active()) return;
          if (video.ended || (Number.isFinite(video.duration) &&
              video.currentTime >= video.duration - 0.05)) {
            finish("done");
            return;
          }
          if (document.hidden) { stagnant = 0; previous = video.currentTime; return; }
          if (video.currentTime > previous + 0.01) stagnant = 0;
          else if (++stagnant >= 5) { finish("error"); return; }
          previous = video.currentTime;
        }, 1000);
      });
      video.addEventListener("ended", () => finish("done"), {once: true});
      video.addEventListener("error", () => finish("error"), {once: true});
      for (const event of gestureEvents) document.addEventListener(event, unlockAudio, true);
      video.src = "startup-intro.mp4";
      playAutomatically();
      return true;
    } catch (_) {
      finish("error");
      return false;
    }
  }
  async function playAutomatically() {
    try { await video.play(); }
    catch (error) {
      if (!active()) return;
      if (error.name !== "NotAllowedError" || video.muted) { finish("error"); return; }
      // Never create a play button or wait for user input.
      video.muted = true;
      video.defaultMuted = true;
      video.setAttribute("muted", "");
      try { await video.play(); } catch (_) { finish("error"); }
    }
  }
  function unlockAudio() {
    if (!active() || !wantsSound || !video || !video.muted || unlocking) return;
    // The trusted browser interaction, not a synthetic click, unlocks audio
    // where permitted. This executes on the interaction's own call stack.
    unlocking = true;
    const player = video;
    player.muted = false;
    player.defaultMuted = false;
    player.removeAttribute("muted");
    Promise.resolve(player.play()).catch(() => {
      if (!active()) return;
      player.muted = true;
      player.defaultMuted = true;
      player.setAttribute("muted", "");
      Promise.resolve(player.play()).catch(() => finish("error"));
    }).finally(() => { unlocking = false; });
  }
  function removeOverlay() {
    clearTimeout(holdTimer);
    if (overlay) { overlay.style.display = "none"; overlay.remove(); }
    if (video) {
      try { video.pause(); video.removeAttribute("src"); video.load(); } catch (_) {}
    }
    overlay = null;
    video = null;
  }
  function finish(state) {
    if (!active()) return;
    api.state = state;
    clearTimeout(startupTimer);
    clearTimeout(deadlineTimer);
    clearInterval(stallTimer);
    for (const event of gestureEvents) document.removeEventListener(event, unlockAudio, true);
    if (state === "done" && !ready && overlay && video && video.currentTime > 0) {
      // On slow connections retain the final frame briefly, rather than
      // showing a blank splash while the game engine is still loading.
      const status = document.createElement("div");
      status.textContent = "Loading game…";
      status.setAttribute("role", "status");
      Object.assign(status.style, {
        position: "absolute", bottom: "max(24px, env(safe-area-inset-bottom))",
        left: "50%", transform: "translateX(-50%)",
        borderRadius: "24px", padding: "10px 20px",
        background: "rgba(24,12,38,.8)", color: "#fff",
        font: "600 16px system-ui,sans-serif", whiteSpace: "nowrap"
      });
      overlay.append(status);
      // Fail open even if the game engine cannot run in this browser.
      holdTimer = setTimeout(removeOverlay, 8000);
    } else {
      removeOverlay();
    }
  }
  window.MittaiIntro = api;
})();

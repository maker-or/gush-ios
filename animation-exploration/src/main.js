import { Application } from "pixi.js";
import { TOTAL_DURATION } from "./vfx/easing.js";
import { PrismShardStrike } from "./vfx/PrismShardStrike.js";

(async () => {
  const container = document.getElementById("pixi-container");

  const app = new Application();
  await app.init({
    preference: "webgl",
    background: "#0c1033",
    resizeTo: container,
    antialias: true,
    autoDensity: true,
    resolution: window.devicePixelRatio || 1,
  });

  container.appendChild(app.canvas);

  const strike = new PrismShardStrike(app);
  app.stage.addChild(strike.stageRoot);

  // Click anywhere on the canvas stage to replay the strike
  app.stage.eventMode = "static";
  app.stage.hitArea = app.screen;
  app.stage.cursor = "pointer";
  app.stage.on("pointertap", () => {
    strike.replay();
    syncHud();
  });

  // Keep layout & hitArea in sync on resize
  const resizeObserver = new ResizeObserver(() => app.queueResize());
  resizeObserver.observe(container);

  app.renderer.on("resize", (width, height) => {
    strike.resize(width, height);
    app.stage.hitArea = app.screen;
  });

  // HUD wiring
  const hud = document.getElementById("hud");
  const btnPlay = document.getElementById("btn-play");
  const btnReplay = document.getElementById("btn-replay");
  const scrubber = document.getElementById("scrubber");
  const timeReadout = document.getElementById("time-readout");
  const speedButtons = Array.from(document.querySelectorAll(".speed-btn"));

  let scrubbing = false;

  const syncHud = () => {
    btnPlay.textContent = strike.playing ? "Pause" : "Play";
    if (!scrubbing) {
      scrubber.value = strike.rawTime.toFixed(3);
    }
    timeReadout.textContent = `${strike.rawTime.toFixed(2)}s · ${strike.getPhaseLabel()}`;
  };

  btnPlay.addEventListener("click", () => {
    if (!strike.playing && strike.rawTime >= TOTAL_DURATION - 0.001) {
      strike.replay();
    } else {
      strike.playing = !strike.playing;
    }
    syncHud();
  });

  btnReplay.addEventListener("click", () => {
    strike.replay();
    syncHud();
  });

  scrubber.addEventListener("pointerdown", () => {
    scrubbing = true;
    strike.playing = false;
    syncHud();
  });

  scrubber.addEventListener("input", () => {
    strike.setRawTime(parseFloat(scrubber.value));
    syncHud();
  });

  window.addEventListener("pointerup", () => {
    scrubbing = false;
  });

  for (const btn of speedButtons) {
    btn.addEventListener("click", () => {
      strike.speed = parseFloat(btn.dataset.speed);
      for (const b of speedButtons) b.classList.toggle("active", b === btn);
    });
  }

  window.addEventListener("keydown", (e) => {
    if (e.code === "Space") {
      e.preventDefault();
      btnPlay.click();
    } else if (e.key === "r" || e.key === "R") {
      strike.replay();
      syncHud();
    } else if (e.key === "h" || e.key === "H") {
      hud.classList.toggle("hidden");
    }
  });

  app.ticker.add((ticker) => {
    strike.step(ticker.deltaMS);
    syncHud();
  });
})();

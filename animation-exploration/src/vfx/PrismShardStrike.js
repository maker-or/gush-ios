import { BlurFilter, Container, FillGradient, Graphics, Rectangle } from "pixi.js";
import { TOTAL_DURATION, remap, remapWithPeakHolds } from "./easing.js";
import { createPostVfxFilter } from "./filters.js";
import { createCoin } from "./phases/coin.js";
import { createPhase3Bloom } from "./phases/phase3Bloom.js";
import { createPour } from "./phases/pour.js";
import { COIN_LAND, STORY } from "./story.js";

const DESIGN_WIDTH = 1280;
const DESIGN_HEIGHT = 720;

export class PrismShardStrike {
  constructor(app) {
    this.app = app;
    this.rawTime = 0;
    this.ambientTime = 0;
    this.playing = true;
    this.loop = true;
    this.loopPauseTimer = 0;
    this.loopPauseDuration = 1.4; // hold on the coin before replaying
    this.speed = 1.0;
    this._bgGrad = null;

    // Root stage for full-screen post grain & vignette
    this.stageRoot = new Container();
    this.stageRoot.label = "vfx-stage-root";
    this.postFilter = createPostVfxFilter();
    this.stageRoot.filters = [this.postFilter];

    // Background navy fill + subtle deep cobalt atmospheric glow
    this.backdrop = new Graphics();
    this.ambientBgGlow = new Graphics();
    this._rebuildBackdrop(app.screen.width, app.screen.height);
    this.stageRoot.addChild(this.backdrop, this.ambientBgGlow);

    // Centered design-space world container (1280x720)
    this.world = new Container();
    this.world.label = "vfx-world";
    this.stageRoot.addChild(this.world);

    this.mainLayer = new Container();
    this.mainLayer.label = "vfx-main-layer";

    // Additive neon bloom pass over glowing VFX layers
    this.glowLayer = new Container();
    this.glowLayer.label = "vfx-glow-layer";
    const glowBlur = new BlurFilter({
      strength: 22,
      quality: 3,
      resolution: "inherit",
      blendMode: "add",
    });
    glowBlur.repeatEdgePixels = true;
    this.glowLayer.filters = [glowBlur];

    this.world.addChild(this.mainLayer, this.glowLayer);

    // Pour → Splash → Coin
    this.bloom = createPhase3Bloom();
    this.pour = createPour({ targetY: this.bloom.CENTER_Y });
    this.coin = createCoin();

    // Pour sits above the crater but behind the petals
    this.bloom.root.addChildAt(this.pour.root, 1);
    this.bloom.swirlGroup.addChild(this.coin.root);

    this.mainLayer.addChild(this.bloom.root);
    this.glowLayer.addChild(this.bloom.glowRoot, this.coin.glow);

    this.resize(app.screen.width, app.screen.height);
    this.applyTime(0);
  }

  _rebuildBackdrop(width, height) {
    this.backdrop.clear().rect(0, 0, width, height).fill(0x090d29);

    const oldGrad = this._bgGrad;
    const cx = width * 0.5;
    const cy = height * 0.58;
    const radius = Math.max(width, height) * 0.56;
    this._bgGrad = new FillGradient({
      type: "radial",
      center: { x: cx, y: cy },
      outerRadius: radius,
      textureSpace: "global",
      colorStops: [
        { offset: 0, color: 0x13205e },
        { offset: 0.45, color: 0x0d1340 },
        { offset: 1, color: 0x070a21 },
      ],
    });
    this.ambientBgGlow.clear().rect(0, 0, width, height).fill(this._bgGrad);
    if (oldGrad) oldGrad.destroy();
  }

  resize(width, height) {
    this._rebuildBackdrop(width, height);

    const scale = Math.min(width / DESIGN_WIDTH, height / DESIGN_HEIGHT);
    this.baseScale = scale;
    this.centerX = width * 0.5;
    this.centerY = height * 0.5;

    this.world.position.set(this.centerX, this.centerY);
    this.world.scale.set(scale);

    const screenRect = new Rectangle(0, 0, width, height);
    this.stageRoot.filterArea = screenRect;

    // filterArea is in the glow layer's local (world/design) space, so map the
    // visible screen rect back through the world's centre/scale. Using the raw
    // screen rect here clips the blur to the right/bottom half of the screen.
    const visibleWidth = width / scale;
    const visibleHeight = height / scale;
    this.glowLayer.filterArea = new Rectangle(
      -visibleWidth / 2,
      -visibleHeight / 2,
      visibleWidth,
      visibleHeight,
    );
  }

  replay() {
    this.rawTime = 0;
    this.loopPauseTimer = 0;
    this.playing = true;
    this.applyTime(0);
  }

  setRawTime(rawTime) {
    this.rawTime = Math.max(0, Math.min(TOTAL_DURATION, rawTime));
    this.loopPauseTimer = 0;
    this.applyTime(this.rawTime);
  }

  step(deltaMS) {
    const dt = deltaMS / 1000;
    // Keep grain continuously alive even during holds or pause
    this.ambientTime += dt;

    if (this.playing) {
      if (this.loopPauseTimer > 0) {
        this.loopPauseTimer -= dt * this.speed;
        if (this.loopPauseTimer <= 0) {
          this.rawTime = 0;
          this.loopPauseTimer = 0;
        }
      } else {
        this.rawTime += dt * this.speed;
        if (this.rawTime >= TOTAL_DURATION) {
          if (this.loop) {
            this.rawTime = TOTAL_DURATION;
            this.loopPauseTimer = this.loopPauseDuration;
          } else {
            this.rawTime = TOTAL_DURATION;
            this.playing = false;
          }
        }
      }
    }

    this.applyTime(this.rawTime);
  }

  applyTime(rawTime) {
    const t = remapWithPeakHolds(rawTime);

    this.pour.update(t, this.ambientTime);
    this.bloom.update(t - STORY.impact, this.ambientTime);
    this.coin.update(t, this.bloom.CENTER_Y);

    // Shake: a hit on impact, a small bump when the coin lands
    let shakeMag = 0;
    if (t >= STORY.impact && t <= STORY.impact + 0.18) {
      shakeMag = (1 - remap(t, STORY.impact, STORY.impact + 0.18)) * 6;
    } else if (t >= COIN_LAND && t <= COIN_LAND + 0.12) {
      shakeMag = (1 - remap(t, COIN_LAND, COIN_LAND + 0.12)) * 2.5;
    }

    const sx = shakeMag > 0 ? Math.sin(this.ambientTime * 95) * shakeMag * 0.6 : 0;
    const sy = shakeMag > 0 ? Math.cos(this.ambientTime * 118) * shakeMag : 0;
    this.world.position.set(
      (this.centerX ?? 0) + sx * (this.baseScale ?? 1),
      (this.centerY ?? 0) + sy * (this.baseScale ?? 1),
    );

    const postUniforms = this.postFilter.resources.postUniforms.uniforms;
    postUniforms.uTime = this.ambientTime;
    postUniforms.uGrain = 0.062;
    postUniforms.uChroma = 0;
  }

  getPhaseLabel() {
    const t = this.rawTime;
    if (t < STORY.impact) return "Pour";
    if (t < STORY.coinPop) return "Splash";
    if (t < COIN_LAND) return "Coin";
    return "Settled";
  }

  destroy() {
    this._bgGrad?.destroy();
    this.stageRoot.destroy({ children: true, context: true });
  }
}

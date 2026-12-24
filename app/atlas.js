// Adapted from Avneesh-Pratihast/Pets 2.5.3, MIT. See THIRD_PARTY.txt.
export const FRAME_WIDTH = 192;
export const FRAME_HEIGHT = 208;

export const DEFAULT_ANIMATION_DEFS = {
  IDLE: { row: 0, frameCount: 6, fps: 4.5, loop: true },
  RUN_RIGHT: { row: 1, frameCount: 8, fps: 6.0, loop: true },
  RUN_LEFT: { row: 2, frameCount: 8, fps: 6.0, loop: true },
  WAVING: { row: 3, frameCount: 4, fps: 4.0, loop: true },
  PETTED: { row: 3, frameCount: 4, fps: 4.0, loop: true },
  JUMPING: { row: 4, frameCount: 5, fps: 6.0, loop: true },
  SUCCESS: { row: 4, frameCount: 5, fps: 5.8, loop: true },
  FAILED: { row: 5, frameCount: 8, fps: 3.0, loop: true },
  ERROR: { row: 5, frameCount: 8, fps: 3.0, loop: true },
  WAITING: { row: 0, frameCount: 6, fps: 4.5, loop: true },
  FOCUS: { row: 0, frameCount: 6, fps: 3.0, loop: true },
  THINKING: { row: 8, frameCount: 6, fps: 4.0, loop: true },
  RUNNING: { row: 7, frameCount: 6, fps: 6.0, loop: true },
  CODING: { row: 7, frameCount: 6, fps: 6.0, loop: true },
  TYPING: { row: 7, frameCount: 6, fps: 5.0, loop: true },
  REVIEW: { row: 8, frameCount: 6, fps: 4.0, loop: true },
  GROOVE: { row: 4, frameCount: 5, fps: 5.0, loop: true },
  DANCING: { row: 4, frameCount: 5, fps: 5.0, loop: true },
  SNACK: { row: 3, frameCount: 4, fps: 4.0, loop: true }
};

export const PET_ANIMATION_PROFILES = {
  "plush-hug": {
    ...DEFAULT_ANIMATION_DEFS,
    IDLE: { row: 0, frameCount: 6, frameDurations: [2100,90,110,175,200,500] },
    WAITING: { row: 6, frameCount: 6, frameDurations: [500,450,500,400,1400,450] }
  }
};
export class SpriteAtlasRenderer {
  constructor(canvas) {
    this.canvas = canvas;
    this.ctx = canvas.getContext("2d");
    this.ctx.imageSmoothingEnabled = true;
    this.ctx.imageSmoothingQuality = "high";

    this.image = typeof Image !== "undefined" ? new Image() : null;
    this.isLoaded = false;
    this.currentPetId = "jesus";
    this.currentAnim = "IDLE";
    this.currentFrame = 0;
    this.lastFrameTime = performance.now();
    this.scale = 0.88; // Scale from 192x208 to ~169x183 px (crisp, spacious bigger frame)
    this.facing = "right"; // "left" or "right"


  }

  setPet(petId) {
    this.currentPetId = petId || "jesus";
    this.currentFrame = 0;
    this.lastFrameTime = performance.now();
  }

  loadSpritesheet(src) {
    return new Promise((resolve, reject) => {
      this.isLoaded = false;
      let finalSrc = src;
      if (typeof finalSrc === "string") {
        if (finalSrc.startsWith("file://") && !finalSrc.startsWith("file:///")) {
          finalSrc = "file:///" + finalSrc.slice(7);
        }
      }
      this.image.onload = () => {
        this.isLoaded = true;
        this.currentFrame = 0;
        resolve();
      };
      this.image.onerror = (err) => {
        console.error("Failed to load spritesheet:", finalSrc, err);
        reject(err);
      };
      this.image.src = finalSrc;
    });
  }

  getAnimationDef(animName) {
    const profile = PET_ANIMATION_PROFILES[this.currentPetId] || DEFAULT_ANIMATION_DEFS;
    return profile[animName] || DEFAULT_ANIMATION_DEFS[animName] || profile.IDLE || DEFAULT_ANIMATION_DEFS.IDLE;
  }

  setAnimation(animName, facing = null) {
    const targetAnim = animName || "IDLE";
    if (this.currentAnim !== targetAnim) {
      this.currentAnim = targetAnim;
      this.currentFrame = 0;
      this.lastFrameTime = performance.now();
    }
    if (facing) {
      this.facing = facing;
    }
  }

  setScale(scale) {
    this.scale = Math.max(0.3, Math.min(2.0, scale));
  }

  update(now = performance.now()) {
    if (!this.isLoaded) return;

    const currentNow = (typeof now === "number" && Number.isFinite(now)) ? now : performance.now();
    if (typeof this.lastFrameTime !== "number" || !Number.isFinite(this.lastFrameTime) || currentNow < this.lastFrameTime) {
      this.lastFrameTime = currentNow;
    }

    const def = this.getAnimationDef(this.currentAnim);
    const fps = (def && typeof def.fps === "number" && Number.isFinite(def.fps) && def.fps > 0) ? def.fps : 4.5;
    const defaultInterval = 1000 / fps;

    const totalFrames = (def.frames && def.frames.length) ? def.frames.length : (def.frameCount || 1);
    const safeTotal = Math.max(1, totalFrames);
    const safeCurrent = (typeof this.currentFrame === "number" && Number.isFinite(this.currentFrame) && this.currentFrame >= 0)
      ? (Math.floor(this.currentFrame) % safeTotal)
      : 0;
    this.currentFrame = safeCurrent;

    let frameInterval = defaultInterval;
    if (def.frameDurations && Array.isArray(def.frameDurations) && def.frameDurations.length > 0) {
      const customDur = def.frameDurations[safeCurrent % def.frameDurations.length];
      if (typeof customDur === "number" && Number.isFinite(customDur) && customDur > 0) {
        frameInterval = customDur;
      }
    }

    if (currentNow - this.lastFrameTime >= frameInterval) {
      this.currentFrame = (safeCurrent + 1) % safeTotal;
      this.lastFrameTime = currentNow;
    }
  }

  draw(x, y, options = {}) {
    if (!this.ctx) return;

    const dw = Math.round(FRAME_WIDTH * this.scale);
    const dh = Math.round(FRAME_HEIGHT * this.scale);

    if (!this.isLoaded || !this.image) {
      if (typeof this.ctx.fillText === "function") {
        this.ctx.save();
        this.ctx.font = "40px sans-serif";
        this.ctx.textAlign = "center";
        this.ctx.textBaseline = "middle";
        this.ctx.fillText("🐾", x + dw / 2, y + dh / 2);
        this.ctx.restore();
      }
      return { x, y, width: dw, height: dh };
    }

    const def = this.getAnimationDef(this.currentAnim);
    const totalFrames = (def.frames && def.frames.length) ? def.frames.length : (def.frameCount || 1);
    const safeTotal = Math.max(1, totalFrames);
    const safeFrame = (typeof this.currentFrame === "number" && Number.isFinite(this.currentFrame) && this.currentFrame >= 0)
      ? Math.floor(this.currentFrame)
      : 0;
    const rawIndex = (def.frames && def.frames.length)
      ? def.frames[safeFrame % def.frames.length]
      : (safeFrame % safeTotal);
    const maxIndex = Math.max(0, (def.frameCount || (typeof rawIndex === "number" ? rawIndex + 1 : 1)) - 1);
    const safeIndex = (typeof rawIndex === "number" && Number.isFinite(rawIndex))
      ? Math.max(0, Math.min(Math.floor(rawIndex), maxIndex))
      : 0;
    const sx = safeIndex * FRAME_WIDTH;
    const sy = (def.row || 0) * FRAME_HEIGHT;

    const scaleX = options.scaleX !== undefined ? options.scaleX : 1.0;
    const scaleY = options.scaleY !== undefined ? options.scaleY : 1.0;
    const tilt = options.tilt || 0;
    const alpha = options.alpha !== undefined ? options.alpha : 1.0;

    this.ctx.save();
    this.ctx.imageSmoothingEnabled = true;
    this.ctx.imageSmoothingQuality = "high";
    this.ctx.globalAlpha = Math.max(0, Math.min(1, alpha));

    // Subtle soft character aura glow
    if (options.glowColor) {
      this.ctx.shadowColor = options.glowColor;
      this.ctx.shadowBlur = 10;
    }

    const shouldFlip = (this.facing === "left" && this.currentAnim !== "RUN_LEFT");

    // Pivot at bottom-center of the character for organic grounding, squash, and tilt
    const pivotX = x + dw / 2;
    const pivotY = y + dh;

    this.ctx.translate(pivotX, pivotY);
    if (tilt) {
      this.ctx.rotate(tilt);
    }
    this.ctx.scale(shouldFlip ? -scaleX : scaleX, scaleY);

    if (this.image) {
      this.ctx.drawImage(
        this.image,
        sx,
        sy,
        FRAME_WIDTH,
        FRAME_HEIGHT,
        -dw / 2,
        -dh,
        dw,
        dh
      );
    }

    this.ctx.restore();

    return { x, y, width: dw, height: dh };
  }


  getDimensions() {
    return {
      width: Math.round(FRAME_WIDTH * this.scale),
      height: Math.round(FRAME_HEIGHT * this.scale)
    };
  }
}

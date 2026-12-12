// Soft chimes synthesised with Web Audio, so no sound files need bundling or licensing.
"use strict";

const Sounds = (() => {
  let context;

  function audio() {
    context = context || new AudioContext();
    if (context.state === "suspended") context.resume();
    return context;
  }

  /** One bell-like note: a sine with a quieter octave partial and an exponential decay. */
  function bell(ctx, frequency, start, length, volume) {
    for (const [multiple, gainScale] of [[1, 1], [2, 0.35], [3, 0.12]]) {
      const oscillator = ctx.createOscillator();
      const gain = ctx.createGain();
      oscillator.type = "sine";
      oscillator.frequency.value = frequency * multiple;
      gain.gain.setValueAtTime(0.0001, start);
      gain.gain.exponentialRampToValueAtTime(volume * gainScale, start + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.0001, start + length / multiple);
      oscillator.connect(gain).connect(ctx.destination);
      oscillator.start(start);
      oscillator.stop(start + length);
    }
  }

  function play(notes) {
    try {
      const ctx = audio();
      const now = ctx.currentTime + 0.05;
      for (const [frequency, offset, length] of notes) bell(ctx, frequency, now + offset, length, 0.18);
    } catch (error) {
      console.warn("SaaWaSaa: sound unavailable", error);
    }
  }

  return {
    // Rising pair: E6 then B6.
    breakStart: () => play([[1318.5, 0, 1.6], [1975.5, 0.14, 1.8]]),
    // Gentle falling pair: B5 then E5.
    breakEnd: () => play([[987.8, 0, 1.2], [659.3, 0.18, 1.6]]),
  };
})();

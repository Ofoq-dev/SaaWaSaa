// Break overlay. The backend owns the break: it tells us when it ends ("break-ending"),
// so this page only displays the countdown and forwards skip / snooze.
"use strict";

const { invoke } = window.__TAURI__.core;
const { listen } = window.__TAURI__.event;

const $ = (id) => document.getElementById(id);

function scaleForHeight(height) {
  return Math.min(1.5, Math.max(0.85, height / 1080));
}

function applyScale() {
  document.documentElement.style.setProperty("--s", scaleForHeight(window.innerHeight));
}

function formatCountdown(ms) {
  const total = Math.max(0, Math.ceil(ms / 1000));
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")}`;
}

function startCountdown(info) {
  const ring = $("ring");
  const time = $("time");
  const update = () => {
    const remaining = Math.max(0, info.endsAtMs - Date.now());
    time.textContent = formatCountdown(remaining);
    const progress = info.durationMs > 0 ? Math.min(1, remaining / info.durationMs) : 0;
    ring.style.strokeDashoffset = String(1 - progress);
    if (remaining === 0) closeConfirm();
  };
  update();
  setInterval(update, 1000);
}

// MARK: - Emergency confirmation

function openConfirm() {
  $("confirm").hidden = false;
  $("confirm-cancel").focus();
}

function closeConfirm() {
  $("confirm").hidden = true;
}

// MARK: - Actions

let acted = false;

function act(command) {
  if (acted) return;
  acted = true;
  invoke(command);
}

async function init() {
  applyScale();
  window.addEventListener("resize", applyScale);

  const info = await invoke("get_break_info");
  if (!info) return; // The break already ended; this window is about to close.

  document.body.dataset.theme = info.theme;

  const { message } = info;
  $("emoji").textContent = message.emoji;
  $("text").textContent = message.text;
  if (message.source) {
    $("source").textContent = message.source;
    $("source").hidden = false;
  }

  $("snooze").hidden = !info.allowSnooze;
  $("skip").hidden = !info.allowSkip;
  $("snooze").addEventListener("click", () => act("snooze_break"));
  $("skip").addEventListener("click", () => act("skip_break"));

  $("confirm-body").textContent = `سيتم تأجيل الاستراحة ${info.snoozeMinutes} دقائق.`;
  $("emergency").addEventListener("click", openConfirm);
  $("confirm-cancel").addEventListener("click", closeConfirm);
  $("confirm-ok").addEventListener("click", () => act("snooze_break"));
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") closeConfirm();
  });

  await listen("break-ending", (event) => {
    closeConfirm();
    document.body.classList.add("ending");
    if (info.playSound && event.payload.playSound) Sounds.breakEnd();
  });

  startCountdown(info);
  if (info.playSound) Sounds.breakStart();

  // Wait for the bundled font so the message doesn't reflow while fading in.
  await document.fonts.ready;
  requestAnimationFrame(() => document.body.classList.add("visible"));
}

init();

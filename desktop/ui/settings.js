// Settings window: every change is saved immediately, like the macOS app.
"use strict";

const { invoke } = window.__TAURI__.core;

const form = document.getElementById("form");

function fillOptions(select, minutes) {
  select.replaceChildren(
    ...minutes.map((value) => new Option(`${value} دقيقة`, String(value)))
  );
}

function render(config) {
  for (const element of form.elements) {
    if (!(element.name in config)) continue;
    if (element.type === "checkbox") element.checked = config[element.name];
    else if (element.type === "radio") element.checked = element.value === config[element.name];
    else element.value = String(config[element.name]);
  }
  const theme = form.querySelector('input[name="overlayTheme"]:checked');
  document.getElementById("theme-name").textContent = theme ? theme.title : "";
}

function readForm() {
  const config = {};
  for (const element of form.elements) {
    if (!element.name) continue;
    if (element.type === "checkbox") config[element.name] = element.checked;
    else if (element.type === "radio") { if (element.checked) config[element.name] = element.value; }
    else if (element.dataset.kind === "number") config[element.name] = Number(element.value);
  }
  return config;
}

async function init() {
  const info = await invoke("get_settings");
  fillOptions(form.elements.breakIntervalMinutes, info.intervals);
  fillOptions(form.elements.breakDurationMinutes, info.durations);
  document.getElementById("snooze-description").textContent = `تأجيل الاستراحة ${info.snoozeMinutes} دقائق`;
  document.getElementById("warning-description").textContent = `إشعار قبل الاستراحة بـ${info.warningMinutes} دقائق`;
  document.getElementById("version").textContent = `الإصدار ${info.version}`;
  render(info.config);

  form.addEventListener("change", async () => {
    // The backend may refuse a change (e.g. launch at login); show what was actually saved.
    render(await invoke("update_settings", { config: readForm() }));
  });

  document.getElementById("website").addEventListener("click", (event) => {
    event.preventDefault();
    invoke("open_website");
  });
}

init();

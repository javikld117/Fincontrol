(() => {
  if ("serviceWorker" in navigator) {
    window.addEventListener("load", () => navigator.serviceWorker.register("/service-worker.js").catch(() => {}));
  }
  const install = document.createElement("button");
  install.type = "button";
  install.className = "pwa-install";
  install.textContent = "Instalar";
  install.setAttribute("aria-label", "Instalar FinControl en este dispositivo");
  install.hidden = true;
  document.body.appendChild(install);
  let promptEvent;
  window.addEventListener("beforeinstallprompt", event => {
    event.preventDefault();
    promptEvent = event;
    install.hidden = false;
  });
  install.addEventListener("click", async () => {
    if (promptEvent) {
      promptEvent.prompt();
      await promptEvent.userChoice;
      promptEvent = null;
      install.hidden = true;
    } else {
      install.textContent = "Añadir desde Compartir";
      window.setTimeout(() => { install.textContent = "Instalar"; }, 3500);
    }
  });
})();

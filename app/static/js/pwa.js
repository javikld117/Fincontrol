(() => {
  if ("serviceWorker" in navigator) {
    window.addEventListener("load", () => navigator.serviceWorker.register("/service-worker.js").catch(() => {}));
  }
  const install = document.createElement("button");
  install.type = "button";
  install.className = "pwa-install";
  install.textContent = "Instalar";
  install.setAttribute("aria-label", "Instalar FinControl en este dispositivo");
  const ios = /iphone|ipad|ipod/i.test(navigator.userAgent) && !window.navigator.standalone;
  install.hidden = !ios;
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
    } else if (/iphone|ipad|ipod/i.test(navigator.userAgent)) {
      window.alert("Para instalar FinControl, pulsa Compartir y elige «Añadir a pantalla de inicio».");
    }
  });
})();

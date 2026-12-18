/* The install offer.
 *
 * The <install /> tag and the landing page render a hidden .install-app
 * button. The browser fires beforeinstallprompt only when the PWA can
 * actually be installed, and that is when the button appears; once it is
 * installed (or the prompt is used) it goes away again.
 *
 * Two cases still need saying no explicitly: the installed window itself
 * (display-mode standalone), where the offer makes no sense even if a
 * browser fires the event, and a normal browser tab on a machine where the
 * app is already installed, which getInstalledRelatedApps reports.
 */
(function () {
	'use strict';

	var deferred = null;
	var buttons = document.querySelectorAll('[data-install]');

	function show(on) {
		for (var i = 0; i < buttons.length; i++) buttons[i].hidden = !on;
	}

	function installedWindow() {
		return window.matchMedia('(display-mode: standalone)').matches ||
			window.matchMedia('(display-mode: window-controls-overlay)').matches ||
			window.navigator.standalone === true;
	}

	// hideIfInstalled closes the offer when this window is the installed app.
	function hideIfInstalled() {
		if (!installedWindow()) return false;
		deferred = null;
		show(false);
		return true;
	}

	window.addEventListener('beforeinstallprompt', function (e) {
		if (hideIfInstalled()) return;
		e.preventDefault();
		deferred = e;
		show(true);
	});

	window.addEventListener('appinstalled', function () {
		deferred = null;
		show(false);
	});

	var modes = ['standalone', 'window-controls-overlay', 'minimal-ui', 'fullscreen'];
	for (var m = 0; m < modes.length; m++) {
		var query = window.matchMedia('(display-mode: ' + modes[m] + ')');
		if (query.addEventListener) query.addEventListener('change', hideIfInstalled);
	}

	if (navigator.getInstalledRelatedApps) {
		navigator.getInstalledRelatedApps().then(function (apps) {
			if (apps && apps.length > 0) {
				deferred = null;
				show(false);
			}
		}).catch(function () { /* not available for this origin: ignore */ });
	}

	for (var i = 0; i < buttons.length; i++) {
		buttons[i].addEventListener('click', function () {
			if (!deferred) return;
			deferred.prompt();
			deferred.userChoice.then(function () {
				deferred = null;
				show(false);
			});
		});
	}
})();

/* The install offer.
 *
 * The <install /> tag and the landing page render a hidden .install-app
 * button. The browser fires beforeinstallprompt only when the PWA can
 * actually be installed, and that is when the button appears; once it is
 * installed (or the prompt is used) it goes away again.
 */
(function () {
	'use strict';

	var deferred = null;
	var buttons = document.querySelectorAll('[data-install]');

	function show(on) {
		for (var i = 0; i < buttons.length; i++) buttons[i].hidden = !on;
	}

	window.addEventListener('beforeinstallprompt', function (e) {
		e.preventDefault();
		deferred = e;
		show(true);
	});

	window.addEventListener('appinstalled', function () {
		deferred = null;
		show(false);
	});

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

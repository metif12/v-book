/* The theme bootstrap, loaded in the head before the stylesheets.
 *
 * It applies the remembered choice before the first paint, so a reader who
 * picked sepia or dark never sees the light page flash first. app.js owns the
 * menu and re-applies the same choice once the page is interactive.
 */
(function () {
	'use strict';
	var KNOWN = ['auto', 'light', 'sepia', 'dim', 'dark'];
	try {
		var pref = window.localStorage.getItem('vbook-theme') || 'auto';
		if (KNOWN.indexOf(pref) === -1) pref = 'auto';
		var dark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
		var resolved = pref === 'auto' ? (dark ? 'dark' : 'light') : pref;
		document.documentElement.setAttribute('data-theme', resolved);
	} catch (e) { /* storage blocked: the default light theme stands */ }
})();

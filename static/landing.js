/* The landing page: speak the reader's language, then offer the two doors.
 *
 * The language is picked from the browser's own list; everything a language
 * has no translation for stays English, which the JSON already contains.
 * ?lang=xx forces one, for sharing or checking a translation.
 */
(function () {
	'use strict';

	var KEY = 'vbook-progress';
	var root = document.documentElement;
	var data = window.VBOOK_LANDING || null;

	function pickLocale() {
		if (!data || !data.locales) return 'en';
		try {
			var forced = new URLSearchParams(window.location.search).get('lang');
			if (forced && data.locales[forced]) {
				window.localStorage.setItem('vbook-lang', forced);
				return forced;
			}
		} catch (e) { /* no URLSearchParams: fall through to the browser's list */ }
		try {
			var saved = window.localStorage.getItem('vbook-lang');
			if (saved && data.locales[saved]) return saved;
		} catch (e) { /* storage blocked */ }
		var langs = navigator.languages && navigator.languages.length > 0
			? navigator.languages
			: [navigator.language || 'en'];
		for (var i = 0; i < langs.length; i++) {
			var code = String(langs[i]).toLowerCase().split('-')[0];
			if (data.locales[code]) return code;
		}
		return data.fallback || 'en';
	}

	function setText(id, value) {
		var el = document.getElementById(id);
		if (el && value) el.textContent = value;
	}

	var code = pickLocale();
	var copy = data && data.locales ? data.locales[code] : null;
	if (copy) {
		root.setAttribute('lang', code);
		root.setAttribute('dir', copy.dir || 'ltr');
		setText('landing-title', copy.book);
		if (code !== 'en') document.title = copy.book;
		setText('landing-lead', copy.lead);
		setText('landing-start-label', copy.start);
		setText('landing-restart', copy.from_beginning);
		setText('landing-label', copy.read_in);
		setText('landing-license', copy.license);
		setText('landing-install-label', copy.install);
	}

	function lastPage() {
		try {
			var saved = JSON.parse(window.localStorage.getItem(KEY));
			return saved && saved.last && saved.last.url ? saved.last : null;
		} catch (e) {
			return null;
		}
	}

	function shortTitle(title) {
		if (!title) return '';
		var at = title.indexOf(' · ');
		return at === -1 ? title : title.slice(0, at);
	}

	var start = document.getElementById('landing-start');
	var restart = document.getElementById('landing-restart');
	var label = document.getElementById('landing-start-label');
	var title = document.getElementById('landing-start-title');
	var last = lastPage();
	if (!start || !last) return;

	var first = start.getAttribute('href');
	start.href = last.url;
	if (label && copy) label.textContent = copy.continue_at;
	if (title) {
		title.hidden = false;
		title.textContent = shortTitle(last.title) + (last.percent > 0 ? ' · ' + last.percent + '%' : '');
	}
	if (restart) {
		restart.href = first;
		restart.hidden = false;
	}
	start.addEventListener('click', function () {
		try {
			window.sessionStorage.setItem('vbook-resume', last.url);
		} catch (e) { /* ignore */ }
	});
})();

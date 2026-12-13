/* The landing page's one decision: continue where the reader stopped, or
 * redirect to the first page as before.
 *
 * The meta refresh stays in the HTML so a browser without storage still gets
 * the book; it is removed only when there is saved progress to offer.
 */
(function () {
	'use strict';

	var KEY = 'vbook-progress';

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

	function render(last) {
		var refresh = document.querySelector('meta[http-equiv="refresh"]');
		if (refresh) refresh.parentNode.removeChild(refresh);

		var text = document.querySelector('.landing-text');
		if (!text) return;

		var box = document.createElement('div');
		box.className = 'landing-continue';

		var go = document.createElement('a');
		go.className = 'landing-continue-link';
		go.href = last.url;
		go.textContent = 'Continue reading: ' + shortTitle(last.title) +
			(last.percent > 0 ? ' · ' + last.percent + '%' : '');
		go.addEventListener('click', function () {
			try { window.sessionStorage.setItem('vbook-resume', last.url); } catch (e) { /* ignore */ }
		});

		var restart = document.createElement('a');
		restart.className = 'landing-restart';
		var canonical = document.querySelector('link[rel="canonical"]');
		restart.href = canonical ? canonical.href : last.url;
		restart.textContent = 'Start from the beginning';

		box.appendChild(go);
		box.appendChild(restart);
		text.parentNode.insertBefore(box, text.nextSibling);
		// "The book opens in a moment" is no longer true once it waits here.
		text.hidden = true;
	}

	var last = lastPage();
	if (!last) {
		// No progress: open the first page, as the old meta refresh did.
		var canonical = document.querySelector('link[rel="canonical"]');
		if (canonical && canonical.href) window.location.replace(canonical.href);
		return;
	}
	if (document.readyState === 'loading') {
		document.addEventListener('DOMContentLoaded', function () { render(last); });
	} else {
		render(last);
	}
})();

/* The V Book — browser behaviour.
 *
 * The tour's behaviour, kept where a book needs it: a resolved theme, a table of
 * contents that becomes a drawer on a narrow screen, a language menu, keyboard
 * navigation between pages, and a full text search over the index that ships
 * with the page. No network calls, so the book works from any static host.
 */
(function () {
	'use strict';

	var doc = document;
	var root = doc.documentElement;
	var THEME_KEY = 'vbook-theme';

	// The chrome strings the page's own script builds at run time. The server
	// writes them in window.VBOOK_UI; English is the fallback.
	var UI = window.VBOOK_UI || {};

	function uiText(key, fallback) {
		return UI[key] || fallback;
	}

	// Elements the templates left with a data-ui key take their label from the
	// same catalog.
	function localizeDom() {
		var nodes = doc.querySelectorAll('[data-ui]');
		for (var n = 0; n < nodes.length; n++) {
			var text = UI[nodes[n].getAttribute('data-ui')];
			if (text) nodes[n].textContent = text;
		}
	}

	// Remember the language the reader is actually in, so the landing page
	// opens in it rather than in the browser's own language.
	var pageLang = root.getAttribute('lang') || '';
	if (pageLang) {
		try {
			window.localStorage.setItem('vbook-lang', pageLang);
		} catch (e) { /* storage blocked */ }
	}

	/* Theme ------------------------------------------------------------- */

	// The reading themes, in the menu's order. "auto" follows the system.
	var THEMES = ['auto', 'light', 'sepia', 'dim', 'dark'];

	function storedTheme() {
		try {
			var t = window.localStorage.getItem(THEME_KEY);
			if (t && THEMES.indexOf(t) !== -1) return t;
		} catch (e) { /* storage blocked, fall through to the system setting */ }
		return null;
	}

	function systemDark() {
		return !!(window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches);
	}

	// The stylesheet is keyed on the resolved value, so "auto" is resolved here
	// and written to the document element. The choice itself is what is stored,
	// so a reader keeps sepia or dim across pages and visits.
	function applyTheme(choice) {
		if (THEMES.indexOf(choice) === -1) choice = 'auto';
		var resolved = choice === 'auto' ? (systemDark() ? 'dark' : 'light') : choice;
		root.setAttribute('data-theme', resolved);
		try {
			window.localStorage.setItem(THEME_KEY, choice);
		} catch (e) { /* ignore */ }
		var items = doc.querySelectorAll('.theme-item[data-theme-choice]');
		for (var i = 0; i < items.length; i++) {
			items[i].setAttribute('aria-checked', String(items[i].getAttribute('data-theme-choice') === choice));
		}
	}

	/* Panels ------------------------------------------------------------ */

	function show(el, on) {
		if (!el) return;
		el.hidden = !on;
	}

	function setExpanded(el, open) {
		if (el) el.setAttribute('aria-expanded', String(open));
	}

	var toc = doc.getElementById('toc');
	var catcher = doc.getElementById('toc-catcher');
	var langMenu = doc.getElementById('lang-menu');
	var langToggle = doc.getElementById('lang-toggle');
	var tocToggle = doc.getElementById('toc-toggle');

	function closeMenus() {
		show(langMenu, false);
		setExpanded(langToggle, false);
		closeThemeMenu();
		closeSearch();
	}

	if (tocToggle) {
		tocToggle.addEventListener('click', function () {
			var open = toc.classList.toggle('open');
			show(catcher, open);
			setExpanded(tocToggle, open);
		});
	}

	if (catcher) {
		catcher.addEventListener('click', function () {
			toc.classList.remove('open');
			show(catcher, false);
			setExpanded(tocToggle, false);
		});
	}

	// Bring the current page's entry into view in the sidebar. The table of
	// contents is taller than the window, and after a page change the reader
	// should see where they are without hunting for it. The position is set on
	// the sidebar itself: scrollIntoView would also move the page.
	var currentTocLink = toc && toc.querySelector('.toc-link.current');
	if (currentTocLink) {
		var tocBox = toc.getBoundingClientRect();
		var linkBox = currentTocLink.getBoundingClientRect();
		var centred = linkBox.top - tocBox.top + toc.scrollTop - (toc.clientHeight - linkBox.height) / 2;
		toc.scrollTop = Math.max(0, centred);
	}

	if (langToggle) {
		langToggle.addEventListener('click', function (e) {
			e.stopPropagation();
			var open = langMenu.hidden;
			show(langMenu, open);
			setExpanded(langToggle, open);
		});
	}

	doc.addEventListener('click', function (e) {
		if (langMenu.hidden) return;
		if (langMenu.contains(e.target) || e.target === langToggle) return;
		show(langMenu, false);
		setExpanded(langToggle, false);
	});

	var themeToggle = doc.getElementById('theme-toggle');
	var themeMenu = doc.getElementById('theme-menu');

	function closeThemeMenu() {
		show(themeMenu, false);
		setExpanded(themeToggle, false);
	}

	if (themeToggle) {
		themeToggle.addEventListener('click', function (e) {
			e.stopPropagation();
			var open = themeMenu.hidden;
			show(themeMenu, open);
			setExpanded(themeToggle, open);
		});
	}

	if (themeMenu) {
		themeMenu.addEventListener('click', function (e) {
			var target = e.target;
			while (target && target !== themeMenu && !target.getAttribute('data-theme-choice')) {
				target = target.parentNode;
			}
			if (!target || target === themeMenu) return;
			applyTheme(target.getAttribute('data-theme-choice'));
			closeThemeMenu();
		});
	}

	doc.addEventListener('click', function (e) {
		if (!themeMenu || themeMenu.hidden) return;
		if (themeMenu.contains(e.target) || e.target === themeToggle) return;
		closeThemeMenu();
	});

	doc.addEventListener('keydown', function (e) {
		if (e.key !== 'Escape') return;
		closeThemeMenu();
		show(langMenu, false);
		setExpanded(langToggle, false);
	});

	if (window.matchMedia) {
		var mq = window.matchMedia('(prefers-color-scheme: dark)');
		var onSystemChange = function () {
			if ((storedTheme() || 'auto') === 'auto') applyTheme('auto');
		};
		if (mq.addEventListener) mq.addEventListener('change', onSystemChange);
		else if (mq.addListener) mq.addListener(onSystemChange);
	}

	/* Keyboard navigation ---------------------------------------------- */

	var prevLink = doc.querySelector('.pager a.prev-page');
	var nextLink = doc.querySelector('.pager a.next-page');

	// ArrowLeft/ArrowRight turn the page; PageUp/PageDown are left to the
	// browser, which scrolls the content. In a right-to-left language the
	// pager is mirrored, so the arrows are too: left goes forward.
	doc.addEventListener('keydown', function (e) {
		if (e.defaultPrevented || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return;
		var target = e.target;
		if (target && (target.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(target.tagName))) return;
		if (doc.querySelector('#search-form.open, .roadmap-drawer:not([hidden])')) return;
		var rtl = getComputedStyle(doc.body).direction === 'rtl';
		var forward = rtl ? 'ArrowLeft' : 'ArrowRight';
		var back = rtl ? 'ArrowRight' : 'ArrowLeft';
		var link = e.key === forward ? nextLink : e.key === back ? prevLink : null;
		if (!link) return;
		e.preventDefault();
		window.location.href = link.href;
	});

	/* Search ------------------------------------------------------------ */

	var input = doc.getElementById('search-input');
	var panel = doc.getElementById('search-panel');
	var form = doc.getElementById('search-form');
	var searchToggle = doc.getElementById('search-toggle');
	var scrim = doc.getElementById('search-scrim');
	var searchClose = doc.getElementById('search-close');
	var index = null;
	var results = [];
	var active = -1;
	var timer = 0;

	// The index is the largest file the book ships, so it is fetched only when
	// the reader actually opens the palette, not on every page.
	function ensureIndex(done) {
		if (index) {
			done();
			return;
		}
		if (window.SEARCH_INDEX) {
			index = window.SEARCH_INDEX;
			done();
			return;
		}
		var src = root.getAttribute('data-search-index');
		if (!src) {
			index = [];
			done();
			return;
		}
		var script = doc.createElement('script');
		script.src = src;
		script.onload = function () {
			index = window.SEARCH_INDEX || [];
			done();
		};
		script.onerror = function () {
			// Offline and never cached: the palette still opens, with nothing.
			index = [];
			done();
		};
		doc.head.appendChild(script);
	}

	// The palette is one overlay: the trigger opens it, the scrim covers the
	// page, and the card holds the field and the results.
	function openPalette() {
		if (!form) return;
		form.classList.add('open');
		if (scrim) scrim.hidden = false;
		if (searchToggle) searchToggle.setAttribute('aria-expanded', 'true');
		ensureIndex(function () {});
		if (input) {
			input.focus();
			input.select();
			if (input.value.trim() !== '') render();
		}
	}

	function closePalette(focusBack) {
		if (form) form.classList.remove('open');
		if (scrim) scrim.hidden = true;
		if (searchToggle) searchToggle.setAttribute('aria-expanded', 'false');
		closeSearch();
		if (focusBack && searchToggle) searchToggle.focus();
	}

	if (searchToggle) searchToggle.addEventListener('click', openPalette);

	// The close button takes the palette away, and the focus goes back to the
	// button that opened it.
	if (searchClose) {
		searchClose.addEventListener('click', function () { closePalette(true); });
	}

	if (form) {
		// The form has no action: a stray Enter should never reload the page.
		form.addEventListener('submit', function (e) { e.preventDefault(); });
		// Focus stays inside the palette while it is open.
		form.addEventListener('keydown', function (e) {
			if (e.key !== 'Tab') return;
			var nodes = form.querySelectorAll('input, button, a[href]');
			var list = [];
			for (var n = 0; n < nodes.length; n++) {
				if (nodes[n].getClientRects().length > 0) list.push(nodes[n]);
			}
			if (list.length === 0) return;
			var first = list[0];
			var last = list[list.length - 1];
			if (e.shiftKey && doc.activeElement === first) { e.preventDefault(); last.focus(); }
			else if (!e.shiftKey && doc.activeElement === last) { e.preventDefault(); first.focus(); }
		});
	}

	function escapeHtml(s) {
		return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
			.replace(/"/g, '&quot;');
	}

	// fuzzyPositions finds every character of the needle in the haystack, in
	// order, and scores how tight and how word-aligned the match is. It tries
	// every place the first letter occurs and keeps the best window, so a tight
	// "option" late in a section beats a scattered o…p…t…i…n at the start. A
	// term with too many skipped letters is not a match at all.
	function fuzzyPositions(hay, needle) {
		var best = null;
		var from = 0;
		var at;
		var tries = 0;
		while ((at = hay.indexOf(needle.charAt(0), from)) !== -1 && tries < 16) {
			var candidate = fuzzyAt(hay, needle, at);
			if (candidate && (!best || candidate.score > best.score)) best = candidate;
			from = at + 1;
			tries++;
		}
		return best;
	}

	function fuzzyAt(hay, needle, start) {
		var hi = start;
		var prev = -1;
		var gaps = 0;
		var positions = [];
		for (var i = 0; i < needle.length; i++) {
			var at = hay.indexOf(needle.charAt(i), hi);
			if (at === -1) return null;
			if (prev !== -1) {
				var gap = at - prev - 1;
				gaps += gap;
				if (gap > 8) return null;
			}
			positions.push(at);
			prev = at;
			if (at - positions[0] + 1 > needle.length * 2 + 6) return null;
			hi = at + 1;
		}
		if (gaps > Math.max(1, Math.floor(needle.length / 3))) return null;
		if (prev - positions[0] + 1 > needle.length * 2 + 6) return null;
		var s = 0;
		for (var j = 0; j < positions.length; j++) {
			var p = positions[j];
			s += (p === 0 || /[^a-z0-9]/.test(hay.charAt(p - 1))) ? 2 : 1;
		}
		return { score: s - gaps * 0.5, start: positions[0], positions: positions };
	}

	// markRanges escapes the text and wraps every matched letter in one mark,
	// so exact and fuzzy hits are highlighted the same way and a term is never
	// treated as markup.
	function markRanges(text, terms) {
		var mask = [];
		var lower = text.toLowerCase();
		for (var i = 0; i < text.length; i++) mask[i] = false;
		for (var t = 0; t < terms.length; t++) {
			var term = terms[t];
			if (!term) continue;
			var from = 0;
			var at;
			var any = false;
			while ((at = lower.indexOf(term, from)) !== -1) {
				for (var k = at; k < at + term.length; k++) mask[k] = true;
				any = true;
				from = at + term.length;
			}
			if (any || term.length < 4) continue;
			var f = fuzzyPositions(lower, term);
			if (!f) continue;
			for (var m = 0; m < f.positions.length; m++) mask[f.positions[m]] = true;
		}
		var out = '';
		var open = false;
		for (var p = 0; p < text.length; p++) {
			if (mask[p] && !open) { out += '<mark>'; open = true; }
			else if (!mask[p] && open) { out += '</mark>'; open = false; }
			out += escapeHtml(text.charAt(p));
		}
		return open ? out + '</mark>' : out;
	}

	// score ranks a document: a hit in the title outweighs any number of hits in
	// the body, a phrase hit outweighs the sum of its words, and an early word
	// boundary hit outweighs a hit inside a longer word. A term with no exact
	// hit falls back to a fuzzy one, which scores lower than any exact hit.
	function score(doc, terms, phrase) {
		var title = doc.title.toLowerCase();
		var text = doc.text.toLowerCase();
		var part = (doc.part || '').toLowerCase();
		var s = 0;
		for (var i = 0; i < terms.length; i++) {
			var t = terms[i];
			if (!t) continue;
			if (title === t) { s += 26; continue; }
			var at = title.indexOf(t);
			if (at !== -1) {
				s += 14;
				if (at === 0 || /[^a-z0-9]/.test(title.charAt(at - 1))) s += 6;
			} else if (t.length >= 4) {
				var titleMatch = fuzzyPositions(title, t);
				if (titleMatch) s += Math.max(2, Math.min(8, titleMatch.score));
			}
			var first = text.indexOf(t);
			if (first === -1) {
				var fz = t.length >= 4 ? fuzzyPositions(text, t) : null;
				if (!fz) return -1;
				s += Math.max(1, Math.min(10, fz.score));
				if (fz.start === 0 || /[^a-z0-9]/.test(text.charAt(fz.start - 1))) s += 2;
				continue;
			}
			var count = 0;
			var from = 0;
			for (;;) {
				var at2 = text.indexOf(t, from);
				if (at2 === -1) break;
				count++;
				from = at2 + t.length;
				if (count > 40) break;
			}
			s += Math.min(count, 20);
			var before = text.charAt(first - 1);
			if (first === 0 || /[^a-z0-9]/.test(before)) s += 4;
		}
		if (phrase.length > 1 && text.indexOf(phrase) !== -1) s += 18;
		if (part && phrase && part.indexOf(phrase) !== -1) s += 6;
		return s;
	}

	function snippet(text, terms) {
		var lower = text.toLowerCase();
		var at = -1;
		for (var i = 0; i < terms.length; i++) {
			if (!terms[i]) continue;
			at = lower.indexOf(terms[i]);
			if (at !== -1) break;
		}
		if (at === -1) {
			for (var j = 0; j < terms.length && at === -1; j++) {
				if (terms[j].length < 4) continue;
				var f = fuzzyPositions(lower, terms[j]);
				if (f) at = f.start;
			}
		}
		var from = at === -1 ? 0 : Math.max(0, at - 60);
		var raw = text.substr(from, 260);
		if (raw.length === 260) raw = raw.replace(/\s+\S*$/, '') + '…';
		return (from > 0 ? '…' : '') + markRanges(raw, terms);
	}

	function render() {
		if (index === null) {
			ensureIndex(render);
			return;
		}
		var q = input.value.trim().toLowerCase();
		var terms = q.split(/\s+/).filter(Boolean);
		results = [];
		if (terms.length === 0) { closeSearch(); return; }
		for (var i = 0; i < index.length; i++) {
			var s = score(index[i], terms, q);
			if (s > 0) results.push({ doc: index[i], score: s });
		}
		results.sort(function (a, b) { return b.score - a.score; });
		results = results.slice(0, 25);
		active = -1;
		if (input) input.removeAttribute('aria-activedescendant');

		if (results.length === 0) {
			panel.innerHTML = '<div class="search-empty">' + escapeHtml(uiText('no_results', 'No pages match')) + '</div>';
			show(panel, true);
			if (input) input.setAttribute('aria-expanded', 'true');
			return;
		}
		var countLabel = results.length === 1
			? uiText('result_count', 'result')
			: uiText('result_count_many', 'results');
		var html = '<div class="search-head"><span class="search-count">' +
			results.length + ' ' + escapeHtml(countLabel) +
			'</span><span class="search-hint">' + escapeHtml(uiText('search_hint', '↑↓ move · Enter open · Esc close')) + '</span></div>';
		for (var k = 0; k < results.length; k++) {
			var d = results[k].doc;
			html += '<a class="search-result" id="search-opt-' + k + '" role="option" href="' + d.url + '">';
			html += '<span class="search-result-part">' + escapeHtml(d.part || 'Book') + '</span>';
			html += '<span class="search-result-title">' + markRanges(d.title, terms) + '</span>';
			html += '<span class="search-result-snippet">' + snippet(d.text, terms) + '</span>';
			html += '</a>';
		}
		panel.innerHTML = html;
		show(panel, true);
		if (input) input.setAttribute('aria-expanded', 'true');
	}

	function closeSearch() {
		show(panel, false);
		if (input) input.setAttribute('aria-expanded', 'false');
		active = -1;
		results = [];
	}

	function focusSearch() {
		openPalette();
	}

	if (input) {
		input.addEventListener('input', function () {
			window.clearTimeout(timer);
			var self = this;
			timer = window.setTimeout(function () {
				if (form && form.classList.contains('open')) render.call(self);
			}, 60);
		});
		input.addEventListener('keydown', function (e) {
			var items = panel.querySelectorAll('.search-result');
			if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
				e.preventDefault();
				if (items.length === 0) return;
				active = e.key === 'ArrowDown'
					? Math.min(active + 1, items.length - 1)
					: Math.max(active - 1, 0);
				for (var i = 0; i < items.length; i++) items[i].classList.toggle('active', i === active);
				items[active].scrollIntoView({ block: 'nearest' });
				this.setAttribute('aria-activedescendant', 'search-opt-' + active);
			} else if (e.key === 'Enter') {
				e.preventDefault();
				if (active >= 0 && results[active]) window.location.href = results[active].doc.url;
			}
		});
	}

	// A click outside the card lands on the scrim, and takes the palette away.
	doc.addEventListener('click', function (e) {
		if (!form || !form.classList.contains('open')) return;
		if (form.contains(e.target) || (searchToggle && searchToggle.contains(e.target))) return;
		closePalette(false);
	});

	// Ctrl+K (or Cmd+K) is the shortcut the header advertises; "/" is the one
	// people reach for anyway. Escape closes the palette from anywhere in it.
	doc.addEventListener('keydown', function (e) {
		if (!input) return;
		var isFind = (e.ctrlKey || e.metaKey) && (e.key === 'k' || e.key === 'K');
		if (isFind) { e.preventDefault(); focusSearch(); return; }
		if (e.key === 'Escape' && form && form.classList.contains('open')) {
			e.preventDefault();
			closePalette(true);
			return;
		}
		var tag = doc.activeElement ? doc.activeElement.tagName : '';
		if (e.key === '/' && doc.activeElement !== input && tag !== 'INPUT' && tag !== 'TEXTAREA' && tag !== 'SELECT') {
			e.preventDefault();
			focusSearch();
		}
	});

	/* The page's own table of contents ---------------------------------- */

	// The sidebar lists the headings of this page; this marks the one the
	// reader is at, so the list doubles as a position indicator.
	var pageTocLinks = doc.querySelectorAll('.page-toc-link[href^="#"]');
	if (pageTocLinks.length > 0) {
		var tocTick = false;
		var markHeading = function () {
			tocTick = false;
			var current = null;
			for (var i = 0; i < pageTocLinks.length; i++) {
				var id = pageTocLinks[i].getAttribute('href').slice(1);
				var heading = doc.getElementById(id);
				if (heading && heading.getBoundingClientRect().top <= 96) current = pageTocLinks[i];
			}
			for (var j = 0; j < pageTocLinks.length; j++) {
				var on = pageTocLinks[j] === current;
				pageTocLinks[j].classList.toggle('current', on);
				if (on) pageTocLinks[j].setAttribute('aria-current', 'location');
				else pageTocLinks[j].removeAttribute('aria-current');
			}
		};
		window.addEventListener('scroll', function () {
			if (tocTick) return;
			tocTick = true;
			window.requestAnimationFrame(markHeading);
		}, { passive: true });
		markHeading();
	}

	/* Code blocks ------------------------------------------------------- */

	// A toast confirms an action the reader cannot see the outcome of: a
	// copied code block, a shared link. It stays for a moment, then goes away.
	var pageToast = doc.createElement('div');
	pageToast.className = 'page-toast';
	pageToast.setAttribute('role', 'status');
	pageToast.setAttribute('aria-live', 'polite');
	pageToast.hidden = true;
	doc.body.appendChild(pageToast);
	var toastTimer = 0;
	function showToast(message) {
		pageToast.textContent = message;
		pageToast.hidden = false;
		window.clearTimeout(toastTimer);
		toastTimer = window.setTimeout(function () { pageToast.hidden = true; }, 2000);
	}

	var blocks = doc.querySelectorAll('textarea.code-source');
	for (var i = 0; i < blocks.length; i++) {
		var ta = blocks[i];
		var shell = ta.parentNode;
		var code = ta.value;
		if (typeof CodeMirror === 'undefined') {
			// Without CodeMirror the block still has to be readable, so the
			// textarea becomes a plain pre rather than staying invisible.
			var pre = doc.createElement('pre');
			pre.className = 'code-fallback';
			pre.textContent = code;
			shell.replaceChild(pre, ta);
			continue;
		}
		var copy = doc.createElement('button');
		copy.type = 'button';
		copy.className = 'code-copy';
		copy.textContent = 'copy';
		// CodeMirror replaces the textarea, so the source is captured before
		// the conversion and the button copies what it captured.
		copy.addEventListener('click', function () {
			var done = function () { showToast(uiText('copied', 'Copied')); };
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(code).then(done, function () {});
			} else {
				var scratch = doc.createElement('textarea');
				scratch.value = code;
				doc.body.appendChild(scratch);
				scratch.select();
				try { doc.execCommand('copy'); done(); } catch (e) { /* ignore */ }
				doc.body.removeChild(scratch);
			}
		});
		shell.appendChild(copy);
		CodeMirror.fromTextArea(ta, {
			mode: 'vlang',
			readOnly: true,
			lineNumbers: true,
			viewportMargin: Infinity,
			lineWrapping: true
		});
	}

	/* Sharing ------------------------------------------------------------ */

	// Every share control carries data-share: '' for the page itself, '#id'
	// for one section. The share sheet is used when the browser has one, and
	// the link is copied otherwise.
	doc.addEventListener('click', function (e) {
		var target = e.target && e.target.closest ? e.target.closest('[data-share]') : null;
		if (!target) return;
		var url = new URL(target.getAttribute('data-share') || '', window.location.origin + window.location.pathname).href;
		if (navigator.share) {
			navigator.share({ title: doc.title, url: url }).catch(function () { /* dismissed */ });
			return;
		}
		if (navigator.clipboard && navigator.clipboard.writeText) {
			navigator.clipboard.writeText(url).then(function () {
				showToast(uiText('link_copied', 'Link copied'));
			}, function () {});
		}
	});

	/* Reading progress -------------------------------------------------- */

	// Where the reader is in each page, in percent, and the page they were on
	// last. It lives in the browser only, so it survives a reload and works
	// offline, and never leaves the device.
	var PROGRESS_KEY = 'vbook-progress';
	var RESUME_KEY = 'vbook-resume';

	function loadProgress() {
		try {
			var saved = JSON.parse(window.localStorage.getItem(PROGRESS_KEY));
			if (saved && typeof saved === 'object' && saved.pages) return saved;
		} catch (e) { /* storage blocked, or bad JSON */ }
		return { last: null, pages: {} };
	}

	function saveProgress(progress) {
		// Keep the map bounded: a book has a few hundred pages, but a reader
		// who wanders through every language should not grow it without end.
		var keys = Object.keys(progress.pages);
		if (keys.length > 400) {
			keys.sort(function (a, b) { return (progress.pages[a].at || 0) - (progress.pages[b].at || 0); });
			for (var i = 0; i < keys.length - 400; i++) delete progress.pages[keys[i]];
		}
		try { window.localStorage.setItem(PROGRESS_KEY, JSON.stringify(progress)); } catch (e) { /* ignore */ }
	}

	function pagePercent() {
		var max = doc.documentElement.scrollHeight - window.innerHeight;
		if (max <= 0) return 100;
		return Math.max(0, Math.min(100, Math.round((window.scrollY / max) * 100)));
	}

	function shortTitle(title) {
		if (!title) return '';
		var at = title.indexOf(' · ');
		return at === -1 ? title : title.slice(0, at);
	}

	var progressTimer = 0;

	function recordProgress() {
		if (!doc.getElementById('prose')) return;
		var progress = loadProgress();
		var url = window.location.pathname;
		var title = shortTitle(doc.title);
		var entry = { percent: pagePercent(), title: title, at: Date.now() };
		progress.pages[url] = entry;
		// The chip points at the page the reader last read. Scrolling a
		// different page must not retarget it, or it would vanish as soon as
		// they start reading; it moves on only once they return to that page.
		if (!progress.last || !progress.last.url || progress.last.url === url) {
			progress.last = { url: url, title: title, percent: entry.percent, at: entry.at };
		}
		saveProgress(progress);
		// Reaching the end is what makes a page read; opening it is not enough.
		if (entry.percent >= 95) markRead(url);
	}

	// Clicking the roadmap's continue arms a one-shot resume: the target page
	// reads the flag and scrolls back to the saved spot.
	function armResume() {
		var last = loadProgress().last;
		if (!last) return;
		try { window.sessionStorage.setItem(RESUME_KEY, last.url); } catch (e) { /* ignore */ }
	}

	if (doc.getElementById('prose')) {
		window.addEventListener('scroll', function () {
			window.clearTimeout(progressTimer);
			progressTimer = window.setTimeout(recordProgress, 400);
		}, { passive: true });
		window.addEventListener('pagehide', recordProgress);
		doc.addEventListener('visibilitychange', function () {
			if (doc.visibilityState === 'hidden') recordProgress();
		});

		var resume = null;
		try { resume = window.sessionStorage.getItem(RESUME_KEY); } catch (e) { /* ignore */ }
		if (resume && resume === window.location.pathname) {
			try { window.sessionStorage.removeItem(RESUME_KEY); } catch (e) { /* ignore */ }
			var saved = loadProgress().pages[window.location.pathname];
			if (saved && saved.percent > 2 && saved.percent < 98) {
				window.requestAnimationFrame(function () {
					var max = doc.documentElement.scrollHeight - window.innerHeight;
					window.scrollTo(0, Math.round((saved.percent / 100) * max));
				});
			}
		}
	}

	/* The roadmap ------------------------------------------------------- */

	// Each node links to a chapter, so the diagram doubles as a progress map:
	// the reader's browser remembers which chapters have been opened, and this
	// page marks them. Nothing leaves the browser.
	var READ_KEY = 'vbook-read';

	function readPages() {
		try {
			var raw = window.localStorage.getItem(READ_KEY);
			var list = raw ? JSON.parse(raw) : [];
			return Array.isArray(list) ? list : [];
		} catch (e) {
			return [];
		}
	}

	function markRead(href) {
		var pages = readPages();
		var base = root.getAttribute('data-base') || '/';
		if (href.indexOf(base) !== 0) return; // another language, or a link off-site
		if (pages.indexOf(href) !== -1) return;
		pages.push(href);
		try {
			window.localStorage.setItem(READ_KEY, JSON.stringify(pages));
		} catch (e) { /* storage blocked, the map just stays empty */ }
	}

	// toggleRead is the manual switch on a roadmap step. Unmarking also drops
	// the saved position, or the next scroll would mark the page read again.
	function toggleRead(path) {
		var pages = readPages();
		var at = pages.indexOf(path);
		if (at === -1) {
			pages.push(path);
		} else {
			pages.splice(at, 1);
			var progress = loadProgress();
			if (progress.pages[path]) delete progress.pages[path];
			if (progress.last && progress.last.url === path) progress.last.percent = 0;
			saveProgress(progress);
		}
		try {
			window.localStorage.setItem(READ_KEY, JSON.stringify(pages));
		} catch (e) { /* ignore */ }
	}

	// The tracks the reader added to their own roadmap.
	var TRACK_KEY = 'vbook-track';

	function loadTracks() {
		try {
			var list = JSON.parse(window.localStorage.getItem(TRACK_KEY));
			return Array.isArray(list) ? list : [];
		} catch (e) {
			return [];
		}
	}

	function toggleTrack(key) {
		if (!key) return;
		var list = loadTracks();
		var at = list.indexOf(key);
		if (at === -1) {
			list.push(key);
		} else {
			list.splice(at, 1);
		}
		try {
			window.localStorage.setItem(TRACK_KEY, JSON.stringify(list));
		} catch (e) { /* ignore */ }
	}

	function relFromAbs(href) {
		var a = document.createElement('a');
		a.href = href;
		return a.pathname;
	}

	// initRoadmap marks one rendered roadmap against the reader's history. It
	// runs on the roadmap page and again inside the drawer every time it opens,
	// so the map always reflects the latest progress. The injected copy has its
	// ids stripped, so everything is looked up by class within scope.
	function initRoadmap(scope) {
		var roadmap = scope.querySelector('.roadmap-path');
		if (!roadmap) return;
		// The reader's selected tracks are drawn into the map before it is
		// marked, so their nodes get the same progress classes.
		renderMyRoadmap(scope);
		var progress = scope.querySelector('.roadmap-progress');
		var reset = scope.querySelector('.roadmap-reset');
		var roadmapContinue = scope.querySelector('.roadmap-continue');
		var pages = readPages();
		var savedProgress = loadProgress();
		var total = 0;
		var done = 0;
		var percentSum = 0;
		var nodes = roadmap.querySelectorAll('.roadmap-step-link[href]');
		for (var i = 0; i < nodes.length; i++) {
			var rel = relFromAbs(nodes[i].getAttribute('href'));
			var node = nodes[i].parentNode;
			total++;
			var savedPage = savedProgress.pages[rel];
			var current = window.location.pathname === rel;
			var read = pages.indexOf(rel) !== -1;
			node.classList.toggle('is-read', read);
			node.classList.toggle('is-current', current);
			node.classList.toggle('is-progress', !!(savedPage && savedPage.percent > 2 && savedPage.percent < 95));
			if (read) done++;
			percentSum += savedPage ? savedPage.percent : 0;
		}
		// The dot on each step is the manual switch: pressed means read, and
		// pressing it again forgets the page.
		var marks = roadmap.querySelectorAll('.roadmap-step-mark');
		for (var k = 0; k < marks.length; k++) {
			var mark = marks[k];
			var markLink = mark.parentNode.querySelector('.roadmap-step-link[href]');
			if (!markLink) continue;
			var markRel = relFromAbs(markLink.getAttribute('href'));
			var markRead = pages.indexOf(markRel) !== -1;
			mark.setAttribute('aria-pressed', String(markRead));
			mark.setAttribute('aria-label', markRead ? uiText('mark_unread', 'Mark unread') : uiText('mark_read', 'Mark read'));
			mark.title = mark.getAttribute('aria-label');
			if (!mark.getAttribute('data-bound')) {
				mark.setAttribute('data-bound', '1');
				mark.addEventListener('click', function () {
					var link = this.parentNode.querySelector('.roadmap-step-link[href]');
					if (link) toggleRead(relFromAbs(link.getAttribute('href')));
					initRoadmap(scope);
				});
			}
		}
		var overall = total > 0 ? Math.round(percentSum / total) : 0;
		if (progress) {
			progress.hidden = false;
			var readText = uiText('read_progress', '{done} of {total} read')
				.replace('{done}', done)
				.replace('{total}', total);
			progress.textContent = readText + (overall > 0 ? ' · ' + overall + '%' : '');
		}
		// The branch cards use the same history: a dot per chapter, a percent
		// per track, and a Continue that points at the first unfinished step.
		var cards = scope.querySelectorAll('.roadmap-track');
		var selectedTracks = loadTracks();
		var chosen = [];
		for (var c = 0; c < cards.length; c++) {
			var card = cards[c];
			var links = card.querySelectorAll('.roadmap-track-link[href]');
			var cardSum = 0;
			var next = null;
			for (var l = 0; l < links.length; l++) {
				var lrel = relFromAbs(links[l].getAttribute('href'));
				var step = links[l].parentNode;
				var lentry = savedProgress.pages[lrel];
				var lcurrent = window.location.pathname === lrel;
				var lpct = lcurrent ? 100 : (lentry ? lentry.percent : 0);
				step.classList.toggle('is-read', pages.indexOf(lrel) !== -1);
				step.classList.toggle('is-progress', !!(lentry && lentry.percent > 2 && lentry.percent < 95));
				cardSum += lpct;
				if (lpct < 95 && !next) next = links[l];
			}
			var average = links.length > 0 ? Math.round(cardSum / links.length) : 0;
			var bar = card.querySelector('.roadmap-track-progress');
			if (bar) {
				bar.hidden = average === 0;
				bar.textContent = average + '%';
			}
			var go = card.querySelector('.roadmap-track-continue');
			if (go) {
				if (next) {
					go.href = next.getAttribute('href');
					go.hidden = false;
				} else {
					go.hidden = true;
				}
			}
			// A track the reader adds to their roadmap is kept in the
			// browser and shown again above the cards.
			var key = card.getAttribute('data-track') || '';
			var mine = selectedTracks.indexOf(key) !== -1;
			card.classList.toggle('selected', mine);
			var pick = card.querySelector('.roadmap-track-pick');
			if (pick) {
				pick.setAttribute('aria-pressed', String(mine));
				pick.textContent = mine
					? uiText('remove_track', 'Remove from my roadmap')
					: uiText('add_track', 'Add to my roadmap');
				if (!pick.getAttribute('data-bound')) {
					pick.setAttribute('data-bound', '1');
					pick.addEventListener('click', function () {
						toggleTrack(this.getAttribute('data-track') || '');
						initRoadmap(scope);
					});
				}
			}
			if (mine) {
				chosen.push({
					title:   card.querySelector('.roadmap-track-name').textContent,
					percent: average,
					href:    next ? next.getAttribute('href') : ''
				});
			}
		}
		var mineBox = scope.querySelector('.roadmap-mine');
		var mineList = scope.querySelector('.roadmap-mine-list');
		if (mineBox && mineList) {
			mineList.innerHTML = '';
			for (var m = 0; m < chosen.length; m++) {
				var item = doc.createElement('div');
				item.className = 'roadmap-mine-item';
				var name = doc.createElement('span');
				name.className = 'roadmap-mine-name';
				name.textContent = chosen[m].title;
				var pct = doc.createElement('span');
				pct.className = 'roadmap-mine-percent';
				pct.textContent = chosen[m].percent + '%';
				item.appendChild(name);
				item.appendChild(pct);
				if (chosen[m].href) {
					var mineGo = doc.createElement('a');
					mineGo.className = 'roadmap-mine-go';
					mineGo.href = chosen[m].href;
					mineGo.textContent = uiText('continue_reading', 'Continue');
					item.appendChild(mineGo);
				}
				mineList.appendChild(item);
			}
			mineBox.hidden = chosen.length === 0;
		}
		if (roadmapContinue && savedProgress.last) {
			roadmapContinue.href = savedProgress.last.url;
			roadmapContinue.textContent = uiText('continue_reading', 'Continue') + ' · ' + savedProgress.last.percent + '%';
			roadmapContinue.hidden = false;
			if (!roadmapContinue.getAttribute('data-bound')) {
				roadmapContinue.setAttribute('data-bound', '1');
				roadmapContinue.addEventListener('click', armResume);
			}
		} else if (roadmapContinue) {
			roadmapContinue.hidden = true;
		}
		if (reset) {
			reset.hidden = false;
			if (!reset.getAttribute('data-bound')) {
				reset.setAttribute('data-bound', '1');
				reset.addEventListener('click', function () {
					try {
						window.localStorage.removeItem(READ_KEY);
						window.localStorage.removeItem(PROGRESS_KEY);
						window.localStorage.removeItem(TRACK_KEY);
					} catch (e) { /* ignore */ }
					initRoadmap(scope);
				});
			}
		}
	}

	initRoadmap(doc);

	// A page shorter than the screen is already at its end; a longer one is
	// marked read when the reader scrolls to it.
	if (doc.getElementById('prose') && pagePercent() >= 95) markRead(window.location.pathname);

	/* The roadmap drawer ----------------------------------------------- */

	var roadmapToggle = doc.getElementById('roadmap-toggle');
	var roadmapDrawer = doc.getElementById('roadmap-drawer');
	var roadmapBody = doc.getElementById('roadmap-drawer-body');
	var roadmapScrim = doc.getElementById('roadmap-scrim');
	var roadmapClose = doc.getElementById('roadmap-close');
	var roadmapLoaded = false;

	// On the roadmap page the diagram is already there; the drawer would only
	// repeat it.
	if (doc.querySelector('.roadmap-path') && roadmapToggle) roadmapToggle.hidden = true;

	function closeRoadmap(focusBack) {
		if (!roadmapDrawer) return;
		roadmapDrawer.hidden = true;
		if (roadmapScrim) roadmapScrim.hidden = true;
		if (roadmapToggle) {
			roadmapToggle.setAttribute('aria-expanded', 'false');
			if (focusBack) roadmapToggle.focus();
		}
	}

	function roadmapFallback(url) {
		var label = roadmapDrawer ? roadmapDrawer.getAttribute('aria-label') || 'Roadmap' : 'Roadmap';
		roadmapBody.innerHTML = '<p class="roadmap-drawer-note"><a href="' + url + '">' + escapeHtml(label) + '</a></p>';
	}

	/* The map the reader builds ------------------------------------------ */

	// A selected track is added to the path as one more stage, after the
	// printed ones. It is the same list markup, so it reads and wraps like the
	// rest of the path.

	// renderMyRoadmap redraws the extra stages from the saved tracks. It is
	// idempotent: every stage it made is removed first, then the selected
	// tracks are added back in the order the cards have.
	function renderMyRoadmap(scope) {
		var list = scope.querySelector('.roadmap-stages');
		if (!list) return;
		var added = list.querySelectorAll('.roadmap-stage[data-added]');
		for (var i = 0; i < added.length; i++) added[i].parentNode.removeChild(added[i]);
		var selected = loadTracks();
		if (selected.length === 0) return;
		var cards = scope.querySelectorAll('.roadmap-track');
		for (var c = 0; c < cards.length; c++) {
			var key = cards[c].getAttribute('data-track');
			if (selected.indexOf(key) === -1) continue;
			var stage = doc.createElement('li');
			stage.className = 'roadmap-stage';
			stage.setAttribute('data-added', '1');
			var head = doc.createElement('p');
			head.className = 'roadmap-stage-name';
			var num = doc.createElement('span');
			num.className = 'roadmap-stage-num';
			num.setAttribute('aria-hidden', 'true');
			num.textContent = '+';
			var name = doc.createElement('span');
			name.textContent = cards[c].querySelector('.roadmap-track-name').textContent;
			head.appendChild(num);
			head.appendChild(name);
			stage.appendChild(head);
			var steps = doc.createElement('ol');
			steps.className = 'roadmap-steps';
			var links = cards[c].querySelectorAll('.roadmap-track-link');
			for (var l = 0; l < links.length; l++) {
				var step = doc.createElement('li');
				step.className = 'roadmap-step';
				var mark = doc.createElement('button');
				mark.className = 'roadmap-step-mark';
				mark.type = 'button';
				mark.setAttribute('aria-pressed', 'false');
				var dot = doc.createElement('span');
				dot.className = 'roadmap-step-dot';
				dot.setAttribute('aria-hidden', 'true');
				mark.appendChild(dot);
				var link = doc.createElement('a');
				link.className = 'roadmap-step-link';
				link.href = links[l].getAttribute('href');
				var label = doc.createElement('span');
				label.className = 'roadmap-step-label';
				label.textContent = links[l].textContent;
				link.appendChild(label);
				step.appendChild(mark);
				step.appendChild(link);
				steps.appendChild(step);
			}
			stage.appendChild(steps);
			list.appendChild(stage);
		}
	}

	// The drawer shows the same roadmap page the book has, fetched once and
	// marked against the saved progress on every open.
	function openRoadmap() {
		if (!roadmapDrawer) return;
		roadmapDrawer.hidden = false;
		if (roadmapScrim) roadmapScrim.hidden = false;
		if (roadmapToggle) roadmapToggle.setAttribute('aria-expanded', 'true');
		if (roadmapClose) roadmapClose.focus();
		if (roadmapLoaded) {
			initRoadmap(roadmapBody);
			return;
		}
		var url = root.getAttribute('data-roadmap') || '';
		if (!url) {
			roadmapFallback('#');
			return;
		}
		fetch(url, { credentials: 'same-origin' })
			.then(function (response) {
				if (!response.ok) throw new Error('roadmap: ' + response.status);
				return response.text();
			})
			.then(function (html) {
				var parsed = new DOMParser().parseFromString(html, 'text/html');
				var figure = parsed.querySelector('.roadmap-path');
				if (!figure) throw new Error('roadmap: no path');
				var copy = doc.importNode(figure, true);
				// The map in the drawer is a second copy on the roadmap page:
				// ids would collide, and every lookup is scoped by class.
				var ids = copy.querySelectorAll('[id]');
				for (var i = 0; i < ids.length; i++) ids[i].removeAttribute('id');
				roadmapBody.appendChild(copy);
				var tracks = parsed.querySelector('.roadmap-tracks');
				if (tracks) {
					var tcopy = doc.importNode(tracks, true);
					var tids = tcopy.querySelectorAll('[id]');
					for (var j = 0; j < tids.length; j++) tids[j].removeAttribute('id');
					roadmapBody.appendChild(tcopy);
				}
				roadmapLoaded = true;
				initRoadmap(roadmapBody);
				localizeDom();
			})
			.catch(function () {
				roadmapFallback(url);
			});
	}

	if (roadmapToggle) roadmapToggle.addEventListener('click', openRoadmap);
	if (roadmapClose) roadmapClose.addEventListener('click', function () { closeRoadmap(true); });
	if (roadmapScrim) roadmapScrim.addEventListener('click', function () { closeRoadmap(false); });

	doc.addEventListener('keydown', function (e) {
		if (e.key === 'Escape' && roadmapDrawer && !roadmapDrawer.hidden) closeRoadmap(true);
	});

	// Focus stays in the drawer while it is open, like the search palette.
	if (roadmapDrawer) {
		roadmapDrawer.addEventListener('keydown', function (e) {
			if (e.key !== 'Tab') return;
			var nodes = roadmapDrawer.querySelectorAll('button, a[href], summary');
			var list = [];
			for (var n = 0; n < nodes.length; n++) {
				if (nodes[n].getClientRects().length > 0) list.push(nodes[n]);
			}
			if (list.length === 0) return;
			var first = list[0];
			var last = list[list.length - 1];
			if (e.shiftKey && doc.activeElement === first) { e.preventDefault(); last.focus(); }
			else if (!e.shiftKey && doc.activeElement === last) { e.preventDefault(); first.focus(); }
		});
	}

	/* Start ------------------------------------------------------------- */

	applyTheme(storedTheme() || 'auto');

	/* Offline and updates ----------------------------------------------- */

	// A book is read on a train, so the shell is cached and the pages the
	// reader opened stay readable without a connection. The worker is
	// registered from the page's base path, which the shell writes on <html>.

	var updateToast = doc.getElementById('update-toast');
	var updateButton = doc.getElementById('update-reload');
	var updateDismiss = doc.getElementById('update-dismiss');
	var pendingWorker = null;
	var wantReload = false;
	var reloading = false;

	if (updateButton) {
		updateButton.addEventListener('click', function () {
			if (!pendingWorker) return;
			wantReload = true;
			pendingWorker.postMessage('skipWaiting');
			show(updateToast, false);
		});
	}
	if (updateDismiss) {
		updateDismiss.addEventListener('click', function () { show(updateToast, false); });
	}
	if (updateToast) {
		// Do not take the offer away while it is being read or reached for.
		updateToast.addEventListener('mouseenter', function () { window.clearTimeout(updateTimer); });
		updateToast.addEventListener('focusin', function () { window.clearTimeout(updateTimer); });
	}

	var updateTimer = 0;

	// A new worker is installed but waits: offer it instead of taking the page
	// out from under the reader.
	function offerUpdate(worker) {
		if (!worker || !navigator.serviceWorker.controller) return;
		pendingWorker = worker;
		show(updateToast, true);
		// The offer closes itself after a while; the reader can also dismiss it.
		window.clearTimeout(updateTimer);
		updateTimer = window.setTimeout(function () { show(updateToast, false); }, 15000);
	}

	function watchUpdates(registration) {
		if (registration.waiting) offerUpdate(registration.waiting);
		registration.addEventListener('updatefound', function () {
			var installing = registration.installing;
			if (!installing) return;
			installing.addEventListener('statechange', function () {
				if (installing.state === 'installed') offerUpdate(registration.waiting || installing);
			});
		});
		var lastCheck = 0;
		function check() {
			if (doc.visibilityState !== 'visible') return;
			var now = Date.now();
			if (now - lastCheck < 60 * 1000) return;
			lastCheck = now;
			registration.update().catch(function () { /* offline, or no network */ });
		}
		doc.addEventListener('visibilitychange', check);
		window.setInterval(check, 15 * 60 * 1000);
	}

	// The reader asked for the update: reload once the new worker controls the
	// page, and not after the first install, which also claims the page.
	if ('serviceWorker' in navigator) {
		navigator.serviceWorker.addEventListener('controllerchange', function () {
			if (!wantReload || reloading) return;
			reloading = true;
			window.location.reload();
		});
	}

	// The language's pages are cached in the background once the worker is
	// active, so the installed book opens without a connection.
	function warmOffline(manifest) {
		if (!manifest) return;
		var key = 'vbook-offline:' + manifest;
		try {
			if (window.sessionStorage.getItem(key)) return;
		} catch (e) { /* ignore */ }
		navigator.serviceWorker.ready.then(function (ready) {
			var worker = ready.active || ready.waiting;
			if (!worker) return;
			worker.postMessage({ type: 'cache-offline', manifest: manifest });
			// Marked only once the request is out: a page that navigates
			// before the worker is ready leaves the next page to try again.
			try {
				window.sessionStorage.setItem(key, '1');
			} catch (e) { /* ignore */ }
		});
	}

	if ('serviceWorker' in navigator && location.protocol !== 'file:') {
		var pwaBase = root.getAttribute('data-base') || '/';
		var offlineManifest = root.getAttribute('data-offline') || '';
		window.addEventListener('load', function () {
			navigator.serviceWorker.register(pwaBase + 'sw.js', { updateViaCache: 'none' }).then(function (registration) {
				watchUpdates(registration);
				warmOffline(offlineManifest);
			}).catch(function () {
				// No worker, no offline mode, nothing else changes.
			});
		});
	}
})();

module main

import os
import json2
import strings
import veb

// base_path is where the book is published, including the leading slash. It is
// the project subdirectory GitHub Pages serves the book under.
const base_path = '/v-book/'

// site_name is what the header shows next to the logo.
const site_name = 'The V Book'

// site_origin is the host the book is published on, including the scheme. Every
// absolute URL in the head, the sitemap and the search index is built from it,
// so a canonical link never points at a preview.
const site_origin = 'https://metif12.github.io'

// site_tagline sits under the name in the header, the way the tour labels its
// edition.
const site_tagline = 'V 0.5.3+'

// repo_url is where the sources live.
const repo_url = 'https://github.com/metif12/v-book'

// NavEntry is one link in the table of contents.
struct NavEntry {
	title string
	href  string // 'ch01-getting-started.md', or '' for a part heading
	part  string // the part heading this entry sits under, '' for the front matter
	depth int
}

// Locale describes one language the book is published in.
struct Locale {
	code    string // 'en', 'de', ...
	name    string // native name
	english string // English name
	dir     string // 'ltr' or 'rtl'
}

// locales is every published language, English first.
const locales = [
	Locale{'en', 'English', 'English', 'ltr'},
	Locale{'de', 'Deutsch', 'German', 'ltr'},
	Locale{'es', 'Español', 'Spanish', 'ltr'},
	Locale{'fr', 'Français', 'French', 'ltr'},
	Locale{'zh', '简体中文', 'Chinese', 'ltr'},
	Locale{'ru', 'Русский', 'Russian', 'ltr'},
	Locale{'ja', '日本語', 'Japanese', 'ltr'},
	Locale{'ko', '한국어', 'Korean', 'ltr'},
	Locale{'pt', 'Português', 'Portuguese', 'ltr'},
	Locale{'it', 'Italiano', 'Italian', 'ltr'},
	Locale{'ar', 'العربية', 'Arabic', 'rtl'},
	Locale{'fa', 'فارسی', 'Persian', 'rtl'},
	Locale{'hi', 'हिन्दी', 'Hindi', 'ltr'},
	Locale{'bn', 'বাংলা', 'Bengali', 'ltr'},
	Locale{'ur', 'اردو', 'Urdu', 'rtl'},
	Locale{'id', 'Bahasa Indonesia', 'Indonesian', 'ltr'},
	Locale{'tr', 'Türkçe', 'Turkish', 'ltr'},
]

// parse_summary reads SUMMARY.md into navigation entries.
//
// Part headings become entries with an empty href, so the table of contents can
// group the chapters under them.
pub fn parse_summary(src string) []NavEntry {
	mut out := []NavEntry{}
	mut part := ''
	for line in src.replace('\r\n', '\n').split('\n') {
		mut s := line.trim_space()
		if s == '' {
			continue
		}
		// The indentation is what nests an entry under the one above it, so
		// it is counted on the raw line, before trimming.
		mut indent := 0
		for indent < line.len && line[indent] == ` ` {
			indent++
		}
		mut depth := 0
		// A list marker ('-' or '*') followed by a space.
		if s.len > 1 && (s[0] == `-` || s[0] == `*`) && s[1] == ` ` {
			s = s[2..].trim_space()
			depth = (indent / 2) + 1
		} else if s.starts_with('#') {
			title := s.trim_string_left('#').trim_space()
			if title == '' || title == 'Summary' {
				continue
			}
			part = title
			out << NavEntry{
				title: title
				href:  ''
				part:  ''
				depth: 0
			}
			continue
		} else {
			depth = 1
		}
		if !s.starts_with('[') {
			continue
		}
		// The link text may itself contain parentheses — several translations
		// put the English term in brackets after the translated one — so the
		// href is taken between the *last* bracket pair on the line.
		rb := s.last_index(']') or { continue }
		if !s[rb..].starts_with('](') {
			continue
		}
		rp := s.last_index(')') or { continue }
		title := s[..rb].trim_string_left('[').trim_space()
		href := s[rb + 2..rp]
		out << NavEntry{
			title: title
			href:  href
			part:  part
			depth: depth
		}
	}
	return out
}

// pages_only drops the part headings from the navigation.
fn pages_only(entries []NavEntry) []NavEntry {
	mut out := []NavEntry{}
	for e in entries {
		if e.href != '' {
			out << e
		}
	}
	return out
}

// page_url is the address of one page in one language.
pub fn page_url(locale Locale, href string) string {
	file := href.replace('.md', '.html')
	if locale.code == 'en' {
		return base_path + file
	}
	return base_path + locale.code + '/' + file
}

// locale_dir is the directory a language is published in, '' for English.
pub fn locale_dir(locale Locale) string {
	return if locale.code == 'en' { '' } else { locale.code + '/' }
}

// locale_root is the first page of a language.
pub fn locale_root(locale Locale, entries []NavEntry) string {
	for e in entries {
		if e.href != '' {
			return page_url(locale, e.href)
		}
	}
	return base_path
}

// build_toc renders the sidebar for one page.
pub fn build_toc(entries []NavEntry, locale Locale, current string) string {
	mut sb := strings.new_builder(4096)
	sb.write_string('<nav class="toc" id="toc" aria-label="${escape_attr(ui_for(locale).contents)}">\n')
	// The bar carries the book's name at every width, so the sidebar starts
	// with the book's contents.
	sb.write_string('<div class="toc-scroll">\n')
	for i, e in entries {
		if e.href == '' {
			sb.write_string('<p class="toc-part">${escape_text(e.title)}</p>\n')
			continue
		}
		mut cls := if e.href == current { 'toc-link current' } else { 'toc-link' }
		if e.depth > 1 {
			cls += ' toc-nested'
		}
		// A chapter that owns the entries below it is marked, so its title
		// stands apart from them.
		if i + 1 < entries.len && entries[i + 1].depth > e.depth {
			cls += ' toc-parent'
		}
		mark := if e.href == current { ' aria-current="page"' } else { '' }
		sb.write_string('<a class="${cls}" href="${page_url(locale, e.href)}"${mark}>${escape_text(e.title)}</a>\n')
	}
	sb.write_string('</div>\n')
	sb.write_string('</nav>\n')
	return sb.str()
}

// page_toc renders the "on this page" list, from the headings the page itself
// already carries. The scroll spy in app.js marks the one being read.
fn page_toc(headings []PageHeading, title string, share string) string {
	if headings.len == 0 {
		return ''
	}
	mut sb := strings.new_builder(512)
	sb.write_string('<nav class="page-toc" aria-label="${escape_attr(title)}">\n')
	sb.write_string('<p class="page-toc-title">${escape_text(title)}</p>\n')
	for h in headings {
		cls := if h.level >= 3 { 'page-toc-link page-toc-nested' } else { 'page-toc-link' }
		id := escape_attr(h.id)
		label := escape_attr('${share}: ${h.text}')
		sb.write_string('<div class="page-toc-row">')
		sb.write_string('<a class="${cls}" href="#${id}">${escape_text(h.text)}</a>')
		sb.write_string('<button class="page-toc-share" type="button" data-share="#${id}" aria-label="${label}" title="${label}">')
		sb.write_string('<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><path d="M8.6 10.6l6.8-4.2M8.6 13.4l6.8 4.2"/></svg>')
		sb.write_string('</button></div>\n')
	}
	sb.write_string('</nav>\n')
	return sb.str()
}

// lang_menu renders the language switcher.
//
// Switching language keeps the reader on the same page, which is the behaviour
// the selector in the header promises.
pub fn lang_menu(current string, href string, label string) string {
	mut sb := strings.new_builder(2048)
	sb.write_string('<div class="lang-menu" id="lang-menu" hidden>\n')
	sb.write_string('<p class="lang-menu-title">${escape_text(label)}</p>\n')
	file := href.replace('.md', '.html')
	for l in locales {
		target := if l.code == 'en' { base_path + file } else { base_path + l.code + '/' + file }
		mark := if l.code == current { ' aria-current="true"' } else { '' }
		cls := if l.code == current { 'lang-item current' } else { 'lang-item' }
		sb.write_string('<a class="${cls}" href="${target}"${mark} lang="${l.code}" dir="${l.dir}">\n')
		sb.write_string('<span class="lang-native">${escape_text(l.name)}</span>\n')
		sb.write_string('<span class="lang-english">${escape_text(l.english)}</span>\n')
		sb.write_string('</a>\n')
	}
	sb.write_string('</div>\n')
	return sb.str()
}

// ui holds the chrome labels, which change with the language. Every field is
// mutable so a locale's ui.json can replace them one at a time.
struct Ui {
mut:
	book_title        string
	search            string
	close_search      string
	contents          string
	language          string
	theme             string
	edit              string
	source            string
	previous          string
	next              string
	no_results        string
	result_count      string
	result_count_many string
	roadmap           string
	update            string
	update_action     string
	on_this_page      string
	theme_menu        string
	theme_auto        string
	theme_light       string
	theme_sepia       string
	theme_dim         string
	theme_dark        string
	start_over        string
	continue_reading  string
	your_roadmap      string
	add_track         string
	remove_track      string
	path_as_text      string
	skip_to_content   string
	last_edited       string
	built             string
	install_app       string
	search_hint       string
	mark_read         string
	mark_unread       string
	read_progress     string
	copied            string
	footer_note       string
	license           string
	share             string
	link_copied       string
	v_language        string
	documentation     string
	this_book         string
}

// ui_en is the English chrome copy, and the fallback for every other language.
fn ui_en() Ui {
	return Ui{
		book_title:        'The V Book'
		search:            'Search the book'
		close_search:      'Close search'
		contents:          'Contents'
		language:          'Language'
		theme:             'Toggle theme'
		edit:              'Edit this page on GitHub'
		source:            'Source on GitHub'
		previous:          'Previous'
		next:              'Next'
		no_results:        'No pages match'
		result_count:      'result'
		result_count_many: 'results'
		roadmap:           'Roadmap'
		update:            'A new version of the book is ready.'
		update_action:     'Update'
		on_this_page:      'On this page'
		theme_menu:        'Theme'
		theme_auto:        'System'
		theme_light:       'Light'
		theme_sepia:       'Sepia'
		theme_dim:         'Dim'
		theme_dark:        'Dark'
		start_over:        'Start over'
		continue_reading:  'Continue'
		your_roadmap:      'Your roadmap'
		add_track:         'Add to my roadmap'
		remove_track:      'Remove from my roadmap'
		path_as_text:      'The path as text'
		skip_to_content:   'Skip to content'
		last_edited:       'Last edited'
		built:             'Built'
		install_app:       'Install app'
		search_hint:       '↑↓ move · Enter open · Esc close'
		mark_read:         'Mark read'
		mark_unread:       'Mark unread'
		read_progress:     '{done} of {total} read'
		copied:            'Copied'
		footer_note:       'A practical, example-first guide to the V programming language.'
		license:           'Released under the MIT license'
		share:             'Share'
		link_copied:       'Link copied'
		v_language:        'The V language'
		documentation:     'Documentation'
		this_book:         'This book'
	}
}

// ui_for picks the chrome copy for a locale. Every language shows the English
// label until a translation ships, and a translation is one JSON file of
// overrides: translations/<code>/ui.json.
fn ui_for(locale Locale) Ui {
	mut ui := ui_en()
	path := 'translations/${locale.code}/ui.json'
	if !os.exists(path) {
		return ui
	}
	raw := os.read_file(path) or { return ui }
	overrides := json2.decode[map[string]string](raw) or {
		eprintln('ui: ${path}: ${err.msg()}')
		return ui
	}
	for key, value in overrides {
		if value == '' {
			continue
		}
		match key {
			'book_title' { ui.book_title = value }
			'search' { ui.search = value }
			'close_search' { ui.close_search = value }
			'contents' { ui.contents = value }
			'language' { ui.language = value }
			'theme' { ui.theme = value }
			'edit' { ui.edit = value }
			'source' { ui.source = value }
			'previous' { ui.previous = value }
			'next' { ui.next = value }
			'no_results' { ui.no_results = value }
			'result_count' { ui.result_count = value }
			'result_count_many' { ui.result_count_many = value }
			'roadmap' { ui.roadmap = value }
			'update' { ui.update = value }
			'update_action' { ui.update_action = value }
			'on_this_page' { ui.on_this_page = value }
			'theme_menu' { ui.theme_menu = value }
			'theme_auto' { ui.theme_auto = value }
			'theme_light' { ui.theme_light = value }
			'theme_sepia' { ui.theme_sepia = value }
			'theme_dim' { ui.theme_dim = value }
			'theme_dark' { ui.theme_dark = value }
			'start_over' { ui.start_over = value }
			'continue_reading' { ui.continue_reading = value }
			'your_roadmap' { ui.your_roadmap = value }
			'add_track' { ui.add_track = value }
			'remove_track' { ui.remove_track = value }
			'path_as_text' { ui.path_as_text = value }
			'skip_to_content' { ui.skip_to_content = value }
			'last_edited' { ui.last_edited = value }
			'built' { ui.built = value }
			'install_app' { ui.install_app = value }
			'search_hint' { ui.search_hint = value }
			'mark_read' { ui.mark_read = value }
			'mark_unread' { ui.mark_unread = value }
			'read_progress' { ui.read_progress = value }
			'copied' { ui.copied = value }
			'footer_note' { ui.footer_note = value }
			'license' { ui.license = value }
			'share' { ui.share = value }
			'link_copied' { ui.link_copied = value }
			'v_language' { ui.v_language = value }
			'documentation' { ui.documentation = value }
			'this_book' { ui.this_book = value }
			else { eprintln('ui: unknown key "${key}" in ${path}') }
		}
	}
	return ui
}

// PageData is what the page shell template receives. Every string that carries
// HTML is a veb.RawHtml, so the template emits it verbatim, and everything the
// reader can write — a title, a label — is escaped in V before it lands here.
struct PageData {
	lang                  string
	lang_name             string
	dir                   string
	title                 string
	og_title              string
	description           string
	base                  string
	site_name             string
	site_tagline          string
	repo_url              string
	repo_label            string
	license               string
	edit_url              string
	canonical             string
	og_image              string
	hreflang              veb.RawHtml
	json_ld               veb.RawHtml
	search_placeholder    string
	search_close          string
	search_index_path     string
	offline_manifest_path string
	roadmap_path          string
	ui_contents           string
	ui_language           string
	ui_theme              string
	ui_source             string
	ui_edit               string
	ui_share              string
	ui_footer_note        string
	ui_v_language         string
	ui_docs               string
	ui_this_book          string
	commit_hash           string
	ui_roadmap            string
	ui_install            string
	ui_update             string
	ui_update_action      string
	ui_previous           string
	ui_next               string
	ui_on_this_page       string
	ui_theme_menu         string
	ui_theme_auto         string
	ui_theme_light        string
	ui_theme_sepia        string
	ui_theme_dim          string
	ui_theme_dark         string
	ui_start_over         string
	ui_continue           string
	ui_your_roadmap       string
	ui_path_as_text       string
	ui_skip               string
	ui_last_edited        string
	ui_built              string
	ui_json               veb.RawHtml
	built_at              string
	edit_date             string
	robots                string
	toc                   veb.RawHtml
	page_toc              veb.RawHtml
	body                  veb.RawHtml
	lang_menu             veb.RawHtml
	pager                 veb.RawHtml
}

// canonical_url is the published address of one page, which every absolute URL
// in the head and the sitemap is built from.
fn canonical_url(locale Locale, href string) string {
	return site_origin + page_url(locale, href)
}

// hreflang_links tells a search engine which language edition a page has, in
// the format it reads: one alternate per language, plus the default.
fn hreflang_links(href string) veb.RawHtml {
	file := href.replace('.md', '.html')
	mut sb := strings.new_builder(1024)
	for l in locales {
		target := if l.code == 'en' { base_path + file } else { base_path + l.code + '/' + file }
		sb.write_string('<link rel="alternate" hreflang="${escape_attr(l.code)}" href="${site_origin}${target}">\n')
	}
	sb.write_string('<link rel="alternate" hreflang="x-default" href="${site_origin}${base_path}${file}">\n')
	return veb.RawHtml(sb.str())
}

// json_ld describes a page to a crawler as one chapter of one book, which is
// what it is: a titled section of a published work.
fn json_ld(opts PageOpts) veb.RawHtml {
	url := canonical_url(opts.locale, opts.page_href)
	mut sb := strings.new_builder(768)
	sb.write_string('<script type="application/ld+json">')
	sb.write_string('{"@context":"https://schema.org","@type":"Article",')
	sb.write_string('"headline":')
	sb.write_string(json_string(escape_text(opts.title)))
	sb.write_string(',"description":')
	sb.write_string(json_string(escape_text(opts.description)))
	sb.write_string(',"url":${json_string(escape_attr(url))},')
	sb.write_string('"mainEntityOfPage":${json_string(escape_attr(url))},')
	sb.write_string('"image":${json_string(escape_attr(site_origin + base_path + 'og-image.png'))},')
	sb.write_string('"inLanguage":"${escape_attr(opts.locale.code)}",')
	sb.write_string('"author":{"@type":"Organization","name":"The V Book contributors"},')
	if opts.edit_date != '' {
		sb.write_string('"dateModified":${json_string(opts.edit_date)},')
	}
	sb.write_string('"isPartOf":{"@type":"Book","name":${json_string(escape_text(ui_for(opts.locale).book_title))},"url":${json_string(site_origin + base_path)}},')
	sb.write_string('"license":"https://opensource.org/licenses/MIT"')
	sb.write_string('}</script>\n')
	return veb.RawHtml(sb.str())
}

// ui_script hands the strings app.js builds at run time to the page, so the
// search and the roadmap speak the reader's language too.
fn ui_script(ui Ui) veb.RawHtml {
	labels := {
		'no_results':        ui.no_results
		'result_count':      ui.result_count
		'result_count_many': ui.result_count_many
		'search_hint':       ui.search_hint
		'add_track':         ui.add_track
		'remove_track':      ui.remove_track
		'continue_reading':  ui.continue_reading
		'install_app':       ui.install_app
		'start_over':        ui.start_over
		'your_roadmap':      ui.your_roadmap
		'path_as_text':      ui.path_as_text
		'mark_read':         ui.mark_read
		'mark_unread':       ui.mark_unread
		'read_progress':     ui.read_progress
		'copied':            ui.copied
		'share':             ui.share
		'link_copied':       ui.link_copied
	}
	body := json2.encode(labels, escape_unicode: false).replace('</', '<\\/')
	return veb.RawHtml('window.VBOOK_UI = ' + body + ';')
}

// render_page wraps rendered content in the shared page shell.
//
// The shell lives in site/templates/page.html, so the markup can be edited as
// HTML instead of as V string concatenation.
pub fn render_page(opts PageOpts) string {
	locale := opts.locale
	ui := ui_for(locale)
	prev_link := pager_link(opts.prev_url, opts.prev_text, 'prev-page', ui.previous, 'prev')
	next_link := pager_link(opts.next_url, opts.next_text, 'next-page', ui.next, 'next')
	page := PageData{
		lang:                  escape_attr(locale.code)
		lang_name:             escape_text(locale.name)
		dir:                   escape_attr(locale.dir)
		title:                 escape_attr('${opts.title} · ${ui.book_title}')
		og_title:              escape_attr(opts.title)
		description:           escape_attr(opts.description)
		base:                  base_path.trim_right('/')
		site_name:             escape_text(ui.book_title)
		site_tagline:          escape_text(site_tagline)
		repo_url:              escape_attr(repo_url)
		repo_label:            escape_text(repo_url.replace('https://', ''))
		license:               escape_text(ui.license)
		edit_url:              escape_attr(opts.edit_url)
		canonical:             escape_attr(canonical_url(locale, opts.page_href))
		og_image:              escape_attr(site_origin + base_path + 'og-image.png')
		hreflang:              hreflang_links(opts.page_href)
		json_ld:               json_ld(opts)
		search_placeholder:    escape_attr(ui.search)
		search_close:          escape_attr(ui.close_search)
		search_index_path:     '${locale_dir(locale)}search-index.js'
		offline_manifest_path: '${locale_dir(locale)}offline-manifest.json'
		roadmap_path:          '${locale_dir(locale)}roadmap.html'
		ui_contents:           escape_attr(ui.contents)
		ui_language:           escape_attr(ui.language)
		ui_theme:              escape_attr(ui.theme)
		ui_source:             escape_attr(ui.source)
		ui_edit:               escape_attr(ui.edit)
		ui_share:              escape_attr(ui.share)
		ui_v_language:         escape_text(ui.v_language)
		ui_docs:               escape_text(ui.documentation)
		ui_this_book:          escape_text(ui.this_book)
		commit_hash:           escape_text(opts.commit)
		ui_roadmap:            escape_attr(ui.roadmap)
		ui_install:            escape_attr(ui.install_app)
		ui_update:             escape_attr(ui.update)
		ui_update_action:      escape_attr(ui.update_action)
		ui_previous:           escape_attr(ui.previous)
		ui_next:               escape_attr(ui.next)
		ui_on_this_page:       escape_text(ui.on_this_page)
		ui_theme_menu:         escape_text(ui.theme_menu)
		ui_theme_auto:         escape_text(ui.theme_auto)
		ui_theme_light:        escape_text(ui.theme_light)
		ui_theme_sepia:        escape_text(ui.theme_sepia)
		ui_theme_dim:          escape_text(ui.theme_dim)
		ui_theme_dark:         escape_text(ui.theme_dark)
		ui_start_over:         escape_text(ui.start_over)
		ui_continue:           escape_text(ui.continue_reading)
		ui_your_roadmap:       escape_text(ui.your_roadmap)
		ui_path_as_text:       escape_text(ui.path_as_text)
		ui_skip:               escape_text(ui.skip_to_content)
		ui_last_edited:        escape_text(ui.last_edited)
		ui_built:              escape_text(ui.built)
		ui_footer_note:        escape_text(ui.footer_note)
		ui_json:               ui_script(ui)
		built_at:              escape_text(opts.built_at)
		edit_date:             escape_text(opts.edit_date)
		robots:                if opts.noindex {
			'noindex, follow'
		} else {
			'index, follow, max-image-preview:large'
		}
		toc:                   veb.RawHtml(opts.toc)
		page_toc:              veb.RawHtml(page_toc(opts.headings, ui.on_this_page, ui.share))
		body:                  veb.RawHtml(opts.body)
		lang_menu:             veb.RawHtml(lang_menu(locale.code, opts.page_href, ui.language))
		pager:                 veb.RawHtml(prev_link + '<span class="counter">${escape_text(opts.counter)}</span>' +
			next_link)
	}
	return $tmpl('templates/page.html', page)
}

// PageOpts is everything a rendered page needs.
pub struct PageOpts {
	locale      Locale = Locale{'en', 'English', 'English', 'ltr'}
	title       string
	description string
	body        string
	toc         string
	prev_url    string
	prev_text   string
	next_url    string
	next_text   string
	counter     string
	edit_url    string
	page_href   string
	headings    []PageHeading = []
	built_at    string
	commit      string
	edit_date   string
	noindex     bool
}

fn pager_link(url string, text string, cls string, label string, dir string) string {
	if url == '' {
		return '<span class="pager-link ${cls} disabled" aria-disabled="true"></span>'
	}
	arrow := if dir == 'prev' { '←' } else { '→' }
	return '<a class="pager-link ${cls}" rel="${cls}" href="${url}" aria-label="${escape_attr(label)}">' +
		'<span class="pager-dir">${arrow}</span>' +
		'<span class="pager-text"><span class="pager-label">${escape_attr(label)}</span>' +
		'<span class="pager-title">${escape_text(text)}</span></span></a>'
}

// escape_text escapes text content.
pub fn escape_text(s string) string {
	return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
}

// escape_attr escapes a double quoted attribute value.
pub fn escape_attr(s string) string {
	return escape_text(s).replace('"', '&quot;')
}

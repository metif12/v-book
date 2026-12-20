module main

import os
import time
import json2
import strings
import veb

// out_dir is where the static site is written.
const out_dir = 'dist'

// en_source is the canonical Markdown directory.
const en_source = 'src'

// serve_port is the local preview port.
const serve_port = 8090

// App serves the built book for local preview.
//
// The book is published under a subdirectory, so the static handler is mounted
// at that subdirectory rather than at the root, and the preview behaves like
// the deployed site.
struct App {
	veb.StaticHandler
}

// Context is the per-request state the veb router requires.
struct Context {
	veb.Context
}

// main builds the book, and previews it when asked to.
fn main() {
	mut args := os.args.clone()
	args.delete(0)
	mut target := out_dir
	mut serve_mode := false
	for arg in args {
		if arg == 'serve' {
			serve_mode = true
		} else if !arg.starts_with('-') {
			target = arg
		}
	}
	build(target)
	if serve_mode {
		serve(target)
	}
}

// build renders every locale into target.
fn build(target string) {
	start := time.ticks()
	if os.is_dir(target) {
		os.rmdir_all(target) or {}
	}
	os.mkdir_all(target) or { panic(err) }
	copy_dir('static', target) or { panic('copying static assets: ${err}') }
	// The service worker is version stamped after the copy: its bytes must
	// change on every deploy, or a browser that already installed it has no
	// way to notice that the book moved.
	stamp_service_worker(target) or { panic('stamping the service worker: ${err}') }
	built_at := time.now().local_to_utc().format() + ' UTC'
	commit := build_commit()
	edits := last_edit_dates()
	mut total_pages := 0
	mut sitemap := []string{}
	for locale in locales {
		src_dir := if locale.code == 'en' { en_source } else { 'translations/${locale.code}/src' }
		if !os.is_dir(src_dir) {
			eprintln('site: no source for ${locale.code}, skipped')
			continue
		}
		n := build_locale(locale, src_dir, target, built_at, commit, edits) or {
			eprintln('site: ${locale.code}: ${err.msg()}')
			continue
		}
		total_pages += n
		sitemap << index_urls(locale, src_dir, edits)
		println('site: ${locale.code}: ${n} pages')
	}
	write_root_index(target) or { panic(err) }
	write_seo(target, sitemap) or { panic(err) }
	elapsed := (time.ticks() - start) / 1000
	println('site: ${total_pages} pages written to ${target}/ in ${elapsed} ms')
}

// serve previews the built site at the same subdirectory it is published under.
//
// veb's static handler compresses what it serves, and the book's heaviest asset
// is a search index per language, so the preview asks for automatic zstd/gzip
// rather than sending a megabyte of JSON down the wire on every page.
fn serve(target string) {
	mut app := &App{
		enable_static_compression:     true
		// veb does not know the web app manifest by default, and a browser
		// refuses to read one it was served without a type.
		static_mime_types:             {
			'.webmanifest': 'application/manifest+json'
		}
		static_compression_mime_types: [
			'text/html',
			'text/css',
			'text/javascript',
			'application/manifest+json',
			'application/json',
			'text/plain',
			'image/svg+xml',
		]
	}
	app.mount_static_folder_at(target, '/v-book') or {
		eprintln('serve: ${err.msg()}')
		return
	}
	println('serving ${base_path} on http://localhost:${serve_port}${base_path}')
	veb.run[App, Context](mut app, serve_port)
}

// build_locale renders one language into its own directory.
fn build_locale(locale Locale, src_dir string, target string, built_at string, commit string, edits map[string]string) !int {
	summary := os.read_file(os.join_path(src_dir, 'SUMMARY.md'))!
	entries := parse_summary(summary)
	pages := pages_only(entries)
	sub := if locale.code == 'en' { target } else { os.join_path(target, locale.code) }
	os.mkdir_all(sub)!
	mut docs := [][]SearchDoc{}
	mut offline_urls := []string{}
	mut part := ''
	for i, page in pages {
		if page.part != '' {
			part = page.part
		}
		path := os.join_path(src_dir, page.href)
		raw := os.read_file(path) or {
			eprintln('site: ${locale.code}: missing ${page.href}')
			continue
		}
		body := render_markdown(raw, page_url(locale, ''))
		title := extract_title(raw, page.title)
		prev := if i > 0 { pages[i - 1] } else { NavEntry{} }
		next := if i < pages.len - 1 { pages[i + 1] } else { NavEntry{} }
		headings := page_headings(raw)
		opts := PageOpts{
			locale:      locale
			title:       title
			description: page_description(raw, 'The V Programming Language Book: a practical, example first guide to V.')
			body:        body
			toc:         build_toc(entries, locale, page.href)
			headings:    headings
			prev_url:    if prev.href != '' { page_url(locale, prev.href) } else { '' }
			prev_text:   prev.title
			next_url:    if next.href != '' { page_url(locale, next.href) } else { '' }
			next_text:   next.title
			counter:     '${i + 1} / ${pages.len}'
			edit_url:    edit_target(locale, page.href)
			page_href:   page.href
			built_at:    built_at
			commit:      commit
			edit_date:   edit_date_for(path, edits)
		}
		out := render_page(opts)
		file := os.join_path(sub, page.href.replace('.md', '.html'))
		os.write_file(file, out)!
		offline_urls << page_url(locale, page.href.replace('.md', '.html'))
		docs << build_search_docs(title, page_url(locale, page.href), part, raw)
	}
	write_not_found(locale, src_dir, sub, built_at, commit, edits) or { eprintln('site: ${locale.code}: ${err.msg()}') }
	// The search index is language specific and sits beside the pages, so the
	// client fetches it with one relative request.
	os.write_file(os.join_path(sub, 'search-index.js'), build_search_index(flatten(docs)))!
	// The offline manifest lists what an installed reader needs for this
	// language: every page and the search index. The service worker caches it
	// in the background, so the book stays readable without a connection.
	offline_urls << page_url(locale, 'search-index.js')
	os.write_file(os.join_path(sub, 'offline-manifest.json'), offline_manifest(offline_urls))!
	return pages.len
}

// flatten turns the per page document lists into one index.
fn flatten(groups [][]SearchDoc) []SearchDoc {
	mut out := []SearchDoc{}
	for g in groups {
		out << g
	}
	return out
}

// write_not_found renders the 404 page from the locale's not_found.md.
fn write_not_found(locale Locale, src_dir string, sub string, built_at string, commit string, edits map[string]string) ! {
	path := os.join_path(src_dir, 'not_found.md')
	if !os.exists(path) {
		return
	}
	raw := os.read_file(path)!
	title := strip_inline_marks(extract_title(raw, 'Page not found'))
	body := render_markdown(raw, base_path)
	opts := PageOpts{
		locale:      locale
		title:       title
		description: 'That page does not exist.'
		body:        body
		toc:         '<nav class="toc" id="toc" aria-label="Contents"></nav>'
		counter:     ''
		edit_url:    edit_target(locale, 'not_found.md')
		// The 404 page is named 404.html in every locale, so the language
		// menu and the hreflang links point at a page that exists.
		page_href:   '404.html'
		built_at:    built_at
		commit:      commit
		edit_date:   edit_date_for(path, edits)
		// A not-found page should never sit in an index.
		noindex:     true
	}
	os.write_file(os.join_path(sub, '404.html'), render_page(opts))!
}

// write_root_index sends the site root to the first page of the English book.
//
// The card itself is site/templates/landing.html, so the landing page is HTML
// in the same place as the rest of the shell.
fn write_root_index(target string) ! {
	first := locales[0]
	content := os.read_file(os.join_path(en_source, 'SUMMARY.md'))!
	entries := parse_summary(content)
	root := locale_root(first, entries)
	landing := LandingData{
		first:     escape_attr(root)
		canonical: escape_attr(site_origin + base_path)
		json_ld:   veb.RawHtml(landing_json_ld(site_origin + base_path))
		base:      base_path.trim_right('/')
		site_name: escape_text(site_name)
		tagline:   escape_text(site_tagline)
		repo_url:  escape_attr(repo_url)
		langs:     veb.RawHtml(language_links(entries))
		i18n:      veb.RawHtml(landing_i18n())
	}
	os.write_file(os.join_path(target, 'index.html'), $tmpl('templates/landing.html', landing))!
}

// LandingData is what the landing template receives.
struct LandingData {
	first     string
	canonical string
	json_ld   veb.RawHtml
	base      string
	site_name string
	tagline   string
	repo_url  string
	langs     veb.RawHtml
	i18n      veb.RawHtml
}

// LandingCopy is the landing page's text in one language.
struct LandingCopy {
	dir            string
	book           string
	lead           string
	start          string
	continue_at    string
	from_beginning string
	read_in        string
	license        string
	install        string
}

// LandingI18n is everything landing.js needs to speak the reader's language.
struct LandingI18n {
	fallback string
	locales  map[string]LandingCopy
}

// landing_json_ld describes the front page as the book it belongs to.
fn landing_json_ld(url string) string {
	mut sb := strings.new_builder(512)
	sb.write_string('<script type="application/ld+json">')
	sb.write_string('{"@context":"https://schema.org","@type":"Book",')
	sb.write_string('"name":${json_string(escape_text(site_name))},')
	sb.write_string('"url":${json_string(escape_attr(url))},')
	sb.write_string('"inLanguage":"en",')
	sb.write_string('"description":"A complete guide to the V programming language, with every code example compiled and run.",')
	sb.write_string('"license":"https://opensource.org/licenses/MIT",')
	sb.write_string('"author":{"@type":"Organization","name":"The V Book contributors"}')
	sb.write_string('}</script>\n')
	return sb.str()
}

// landing_copy is the short UI text per language. A language without a
// translation keeps the English, which is the book's rule everywhere.
fn landing_copy(locale Locale, lead string) LandingCopy {
	match locale.code {
		'fa' {
			return LandingCopy{
				dir:            locale.dir
				book:           'کتاب V'
				lead:           lead
				start:          'شروع مطالعه'
				continue_at:    'ادامهٔ مطالعه'
				from_beginning: 'از ابتدا'
				read_in:        'به زبان خودتان بخوانید'
				license:        'منتشرشده با لایسنس MIT'
				install:        'نصب برنامه'
			}
		}
		else {
			return LandingCopy{
				dir:            locale.dir
				book:           'The V Book'
				lead:           lead
				start:          'Start reading'
				continue_at:    'Continue reading'
				from_beginning: 'From the beginning'
				read_in:        'Read in your language'
				license:        'Released under the MIT license'
				install:        'Install app'
			}
		}
	}
}

// landing_i18n builds the per language text the landing page switches to.
//
// The lead is the opening paragraph of each language's own introduction, so a
// translated book already has a translated welcome. The short labels fall back
// to English until a translation exists.
fn landing_i18n() string {
	english_lead := os.read_file(os.join_path(en_source, 'ch00-introduction.md')) or { '' }
	fallback := page_description(english_lead, 'A complete guide to the V programming language.')
	mut copies := map[string]LandingCopy{}
	for l in locales {
		src_dir := if l.code == 'en' { en_source } else { 'translations/${l.code}/src' }
		raw := os.read_file(os.join_path(src_dir, 'ch00-introduction.md')) or { '' }
		lead := if raw != '' { page_description(raw, fallback) } else { fallback }
		copies[l.code] = landing_copy(l, lead)
	}
	data := LandingI18n{
		fallback: 'en'
		locales:  copies
	}
	// The JSON goes inside a script element, where a literal </ would end it.
	return 'window.VBOOK_LANDING = ' + json2.encode(data, escape_unicode: false).replace('</', '<\\/') + ';'
}

// language_links renders the landing page language list.
//
// Each link goes to the first page of that language, not to the bare
// directory: there is no index file under a locale, so /v-book/fa/ would 404.
fn language_links(entries []NavEntry) string {
	mut sb := '<ul>'
	for l in locales {
		root := locale_root(l, entries)
		sb += '<li><a href="${root}" lang="${l.code}" dir="${l.dir}">${escape_text(l.name)}</a></li>'
	}
	sb += '</ul>'
	return sb
}

// index_urls lists every page of a locale as a sitemap entry.
//
// Each entry carries its language alternates and the page's own modification
// time, so a crawler knows which edition to serve and when a page last moved.
fn index_urls(locale Locale, src_dir string, edits map[string]string) string {
	content := os.read_file(os.join_path(src_dir, 'SUMMARY.md')) or { return '' }
	mut sb := ''
	for p in pages_only(parse_summary(content)) {
		file := p.href.replace('.md', '.html')
		path := os.join_path(src_dir, p.href)
		mut lastmod := ''
		if os.is_file(path) {
			// The last commit, not the checkout time a fresh clone stamps on
			// every file.
			lastmod = '\n    <lastmod>${edit_date_for(path, edits)}</lastmod>'
		}
		sb += '  <url>\n    <loc>${canonical_url(locale, p.href)}</loc>${lastmod}\n'
		for l in locales {
			target := if l.code == 'en' {
				base_path + file
			} else {
				base_path + l.code + '/' + file
			}
			sb += '    <xhtml:link rel="alternate" hreflang="${l.code}" href="${site_origin}${target}"/>\n'
		}
		sb += '  </url>\n'
	}
	return sb
}

// write_seo writes robots.txt and a sitemap covering every published page.
fn write_seo(target string, sitemap []string) ! {
	os.write_file(os.join_path(target, 'robots.txt'), 'User-agent: *\nAllow: /\n\nSitemap: ${site_origin}${base_path}sitemap.xml\n')!
	mut xml := '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'
	for part in sitemap {
		xml += part
	}
	xml += '</urlset>\n'
	os.write_file(os.join_path(target, 'sitemap.xml'), xml)!
}

// edit_target is the GitHub edit URL for one page.
fn edit_target(locale Locale, href string) string {
	prefix := if locale.code == 'en' {
		'src/'
	} else {
		'translations/${locale.code}/src/'
	}
	return '${repo_url}/edit/main/${prefix}${href}'
}

// extract_title finds the first heading of a page, falling back to the summary
// entry when the page has no heading of its own.
fn extract_title(markdown string, fallback string) string {
	for line in markdown.replace('\r\n', '\n').split('\n') {
		t := line.trim_space()
		if t.starts_with('# ') {
			return strip_inline_marks(t[2..].trim_space())
		}
	}
	return strip_inline_marks(fallback)
}

// copy_dir copies a directory tree, creating destination parents as needed.
fn copy_dir(src string, dst string) ! {
	if !os.is_dir(src) {
		return error('not a directory: ${src}')
	}
	entries := os.ls(src)!
	for entry in entries {
		from := os.join_path(src, entry)
		to := os.join_path(dst, entry)
		if os.is_dir(from) {
			os.mkdir_all(to)!
			copy_dir(from, to)!
			continue
		}
		os.mkdir_all(os.dir(to))!
		os.cp(from, to)!
	}
}

// stamp_service_worker writes a unique version into the copied sw.js.
//
// A browser only installs a new service worker when the script's bytes change.
// Content can be redeployed without touching static/sw.js, so the build puts
// its own timestamp in the file: every deploy is a new worker, and the page can
// offer the reader an update button.
fn stamp_service_worker(target string) ! {
	path := os.join_path(target, 'sw.js')
	body := os.read_file(path)!
	stamp := time.now().unix().str()
	os.write_file(path, body.replace('__VBOOK_VERSION__', stamp))!
}

// build_commit is the commit the site was built from, shown in the footer.
// A CI checkout can have no git history, so the GitHub Actions SHA is the
// fallback.
fn build_commit() string {
	res := os.exec(['git', 'rev-parse', '--short', 'HEAD'])
	if res.exit_code == 0 {
		return res.output.trim_space()
	}
	sha := os.getenv('GITHUB_SHA')
	if sha.len > 7 {
		return sha[..7]
	}
	return sha
}

// last_edit_dates maps every tracked file to the date of its last commit.
//
// A fresh checkout gives every file the checkout time, so a file's own
// timestamp is only the fallback: it is not an edit date in CI.
fn last_edit_dates() map[string]string {
	mut dates := map[string]string{}
	res := os.exec(['git', 'log', '--format=%cs', '--name-only'])
	if res.exit_code != 0 {
		return dates
	}
	mut date := ''
	for line in res.output.split_into_lines() {
		t := line.trim_space()
		if t == '' {
			continue
		}
		if t.len == 10 && t[4] == `-` && t[7] == `-` {
			date = t
			continue
		}
		// git prints the newest commit first, so the first date for a file is
		// its last edit.
		if date != '' && t !in dates {
			dates[t] = date
		}
	}
	return dates
}

// edit_date_for is one page's last edit: the git date when there is one, the
// file's own timestamp otherwise.
fn edit_date_for(path string, edits map[string]string) string {
	key := path.replace(os.path_separator, '/')
	if key in edits {
		return edits[key]
	}
	if os.is_file(path) {
		return time.unix(os.file_last_mod_unix(path)).ymmdd()
	}
	return ''
}

// offline_manifest renders the list of URLs one language caches for offline
// reading as JSON.
fn offline_manifest(urls []string) string {
	mut quoted := []string{cap: urls.len}
	for url in urls {
		quoted << json_string(url)
	}
	return '{"urls":[' + quoted.join(',') + ']}\n'
}

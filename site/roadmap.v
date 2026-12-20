module main

import veb

// roadmap generator.
//
// A `roadmap` fence holds the core path through the book as compact lines - a
// stage name at the left margin, then one node per line under it, with the
// label and the chapter it links to:
//
//	```roadmap
//	Stage 1 — The language
//	  Install V and run your first program | ch01-01-installation
//	```
//
// A `tracks` fence holds the branches after the core, one track per line with
// its chapters indented under it:
//
//	```tracks
//	Web and APIs | Services, APIs and data-backed apps
//	  Routes and JSON | ch21-veb-web-framework
//	```
//
// The path is drawn as a semantic list (site/templates/roadmap-path.html) and
// the tracks as cards (site/templates/roadmap-track.html), so both wrap, read
// in either direction and stay readable on a phone. A node whose chapter has
// been opened is marked, and the browser keeps that between visits, so the
// path doubles as a progress map.

// roadmap_fence is the fence language that triggers the path.
const roadmap_fence = 'roadmap'

// tracks_fence is the fence language that triggers the branch cards.
const tracks_fence = 'tracks'

// RoadmapNode is one step as written in the fence.
struct RoadmapNode {
	label string
	href  string
}

// RoadmapStage is one stage as written in the fence.
struct RoadmapStage {
mut:
	name  string
	nodes []RoadmapNode
}

// RoadmapPathView is what the path template reads.
struct RoadmapPathView {
mut:
	stages []RoadmapStageView
	source []RoadmapSourceView
}

// RoadmapStageView is one numbered stage.
struct RoadmapStageView {
	number int
	name   string
mut:
	nodes []RoadmapNodeView
}

// RoadmapNodeView is one step, already resolved to its page.
struct RoadmapNodeView {
	label  string
	target string
}

// RoadmapSourceView is one line of the fence shown as plain text.
struct RoadmapSourceView {
	text string
	cls  string
}

// parse_roadmap reads the fence body into stages.
fn parse_roadmap(lines []string) []RoadmapStage {
	mut stages := []RoadmapStage{}
	mut inside := false
	for line in lines {
		if line.trim_space() == '' {
			continue
		}
		if line.starts_with(' ') || line.starts_with('\t') {
			if !inside {
				continue
			}
			row := line.trim_space()
			mut label := row
			mut href := ''
			if row.contains('|') {
				bar := row.index('|') or { -1 }
				label = row[..bar].trim_space()
				href = row[bar + 1..].trim_space()
			}
			mut stage := stages[stages.len - 1]
			stage.nodes << RoadmapNode{
				label: label
				href:  href
			}
			stages[stages.len - 1] = stage
			continue
		}
		inside = true
		stages << RoadmapStage{
			name:  line.trim_space()
			nodes: []RoadmapNode{}
		}
	}
	return stages
}

// stage_number reads the number out of "Stage 2 — Data and errors".
fn stage_number(name string, fallback int) int {
	if !name.starts_with('Stage ') {
		return fallback
	}
	word := name[6..].split(' ')[0]
	return word.int()
}

// stage_title drops the "Stage N — " prefix, when there is one.
fn stage_title(name string) string {
	dash := name.index('—') or { return name }
	return name[dash + '—'.len..].trim_space()
}

// chapter_target turns a SUMMARY style href into the URL of the page,
// optionally under one language's prefix.
fn chapter_target(href string, prefix string) string {
	if href == '' {
		return ''
	}
	file := if href.ends_with('.html') {
		href
	} else if href.ends_with('.md') {
		href.replace('.md', '.html')
	} else {
		href + '.html'
	}
	return prefix + file
}

// render_roadmap draws the core path: one list of numbered stages, each a
// list of chapters, plus the text form of the fence.
fn render_roadmap(lines []string, link_prefix string) string {
	mut view := RoadmapPathView{}
	stages := parse_roadmap(lines)
	for s, stage in stages {
		mut sv := RoadmapStageView{
			number: stage_number(stage.name, s + 1)
			name:   stage_title(stage.name)
		}
		for node in stage.nodes {
			sv.nodes << RoadmapNodeView{
				label:  node.label
				target: chapter_target(node.href, link_prefix)
			}
		}
		view.stages << sv
	}
	for line in lines {
		t := line.trim_space()
		if t == '' {
			continue
		}
		view.source << RoadmapSourceView{
			text: t
			cls:  if line.starts_with(' ') || line.starts_with('\t') { ' is-node' } else { '' }
		}
	}
	return $tmpl('templates/roadmap-path.html', view)
}

// RoadmapTrack is one branch after the core path, as written in a `tracks`
// fence: a title, a one line description, and the chapters to read in order.
struct RoadmapTrack {
	title string
	desc  string
mut:
	nodes []RoadmapNode
}

// RoadmapTracksView is what the track template reads.
struct RoadmapTracksView {
mut:
	tracks []RoadmapTrackView
}

struct RoadmapTrackView {
	title string
	desc  string
	key   string
	icon  veb.RawHtml
mut:
	nodes []RoadmapTrackNodeView
}

struct RoadmapTrackNodeView {
	label  string
	target string
}

// track_icon is the small drawing at the top of a track card.
fn track_icon(key string) string {
	open := '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'
	if key.contains('web') {
		return open + '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.6 2.8 2.6 15.2 0 18M12 3c-2.6 2.8-2.6 15.2 0 18"/></svg>'
	}
	if key.contains('cli') {
		return open + '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 9l3 3-3 3M13 15h4"/></svg>'
	}
	if key.contains('systems') {
		return open + '<rect x="6" y="6" width="12" height="12" rx="2"/><rect x="10" y="10" width="4" height="4"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/></svg>'
	}
	if key.contains('games') {
		return open + '<path d="M6 9h4M8 7v4M15 8h.01M18 11h.01"/><rect x="2" y="6" width="20" height="12" rx="5"/>'
	}
	return open + '<path d="M8 3H6a2 2 0 0 0-2 2v3M16 3h2a2 2 0 0 1 2 2v3M8 21H6a2 2 0 0 1-2-2v-3M16 21h2a2 2 0 0 0 2-2v-3"/><path d="M9 9h6v6H9z"/></svg>'
}

// parse_tracks reads a `tracks` fence: a title line (with an optional
// description after a pipe), then one indented chapter per line.
fn parse_tracks(lines []string) []RoadmapTrack {
	mut tracks := []RoadmapTrack{}
	for line in lines {
		if line.trim_space() == '' {
			continue
		}
		if line.starts_with(' ') || line.starts_with('\t') {
			if tracks.len == 0 {
				continue
			}
			row := line.trim_space()
			mut label := row
			mut href := ''
			if row.contains('|') {
				bar := row.index('|') or { -1 }
				label = row[..bar].trim_space()
				href = row[bar + 1..].trim_space()
			}
			mut track := tracks[tracks.len - 1]
			track.nodes << RoadmapNode{
				label: label
				href:  href
			}
			tracks[tracks.len - 1] = track
			continue
		}
		mut title := line.trim_space()
		mut desc := ''
		if title.contains('|') {
			bar := title.index('|') or { -1 }
			desc = title[bar + 1..].trim_space()
			title = title[..bar].trim_space()
		}
		tracks << RoadmapTrack{
			title: title
			desc:  desc
			nodes: []RoadmapNode{}
		}
	}
	return tracks
}

// render_tracks draws the branches that follow the core path.
fn render_tracks(lines []string, link_prefix string) string {
	mut view := RoadmapTracksView{}
	for track in parse_tracks(lines) {
		key := track.title.to_lower().replace(' ', '-')
		mut t := RoadmapTrackView{
			title: track.title
			desc:  track.desc
			key:   key
			icon:  veb.RawHtml(track_icon(key))
		}
		for node in track.nodes {
			t.nodes << RoadmapTrackNodeView{
				label:  node.label
				target: chapter_target(node.href, link_prefix)
			}
		}
		view.tracks << t
	}
	return $tmpl('templates/roadmap-track.html', view)
}

module main

import os

// Write the output of every `v` code block into the book.
//
// Usage: v run tools/show_outputs.v [--clean] [file.md | directory ...]
//
// --clean rewrites the existing `output` fences only: compiler excerpts are
// dropped and a fence left with nothing is removed. It compiles nothing.
//
// A lesson that shows a program but not what it prints leaves the reader to run
// it and hope. This tool runs each `v` block, and when the output is something a
// reader can rely on — the same on two runs, and not empty — it writes an
// `output` fence under the block, so the book shows the answer.
//
// Blocks whose output depends on time, the network, a memory address or a
// map's iteration order are left alone, because two runs disagree.

// Fenced is one code block, kept with the lines it occupies so the source can
// be rebuilt around it.
struct Fenced {
mut:
	lang  string
	body  []string
	start int
	end   int
}

// find_blocks reads every fenced block in a Markdown source.
fn find_blocks(lines []string) []Fenced {
	mut out := []Fenced{}
	mut inside := false
	mut lang := ''
	mut body := []string{}
	mut start := 0
	for i in 0 .. lines.len {
		t := lines[i].trim_space()
		if t.starts_with('```') {
			if !inside {
				inside = true
				lang = t[3..].trim_space()
				body = []string{}
				start = i
			} else {
				inside = false
				out << Fenced{
					lang:  lang
					body:  body.clone()
					start: start
					end:   i
				}
			}
			continue
		}
		if inside {
			body << lines[i]
		}
	}
	return out
}

// run_block runs one V block in its own directory and returns its stdout.
fn run_block(code string) !string {
	// One directory per process: several agents may generate output at once.
	work := os.join_path(os.vtmp_dir(), 'vbook-outputs-${os.getpid()}')
	os.mkdir_all(work) or { return error('cannot make a work directory') }
	file := os.join_path(work, 'main.v')
	os.write_file(file, code) or { return error('cannot write the block') }
	mut cmd := []string{}
	if os.user_os() == 'windows' {
		cmd = ['cmd', '/c', 'cd /d ${work} && v run main.v']
	} else {
		cmd = ['sh', '-c', 'cd ${work} && v run main.v']
	}
	res := os.exec(cmd)
	if res.exit_code != 0 {
		return error('the block did not run: ${res.output}')
	}
	return res.output
}

// is_diagnostic_frame tells a compiler source excerpt from real output: V
// prints "  12 | code" for a source line and "     | ^^^" under it.
fn is_diagnostic_frame(line string) bool {
	t := line.trim_space()
	if t.starts_with('|') {
		return true
	}
	if idx := t.index(' | ') {
		head := t[..idx]
		return head != '' && head.trim_left('0123456789') == ''
	}
	// A numbered line with an empty source line after it: "4 |".
	if t.ends_with(' |') {
		head := t[..t.len - 2]
		return head != '' && head.trim_left('0123456789') == ''
	}
	return false
}

// clean_output drops the compiler's diagnostics and the source excerpts that
// come with them, so a fence holds what the program printed and nothing else.
fn clean_output(s string) string {
	mut kept := []string{}
	for line in s.split('\n') {
		t := line.trim_space()
		if t == '' {
			continue
		}
		if t.contains('warning:') || t.contains('notice:') || t.contains('details:')
			|| t.contains('is imported but never used')
			|| t.contains('Compiler output from the default V compiler') {
			continue
		}
		if t.starts_with('~~~') || is_diagnostic_frame(line) {
			continue
		}
		kept << line
	}
	return kept.join('\n')
}

// looks_like_an_address tells a printed pointer from a value a reader could
// reproduce. A bare run of hex digits is a memory address, and the address
// changes with the machine, the build and the run, so it is never shown.
fn looks_like_an_address(s string) bool {
	for line in s.split('\n') {
		t := line.trim_space()
		if t.len < 5 {
			continue
		}
		mut hex := true
		for c in t {
			if !(c >= `0` && c <= `9`) && !(c >= `a` && c <= `f`) {
				hex = false
				break
			}
		}
		if hex {
			return true
		}
	}
	return false
}

// may_be_concurrent is true for a block that starts goroutines: their order,
// and whether they print at all before main returns, changes between runs.
fn may_be_concurrent(code string) bool {
	for line in code.split('\n') {
		t := line.trim_space()
		if t.starts_with('go ') || t.starts_with('spawn ') {
			return true
		}
	}
	return false
}

// drop_last_newline takes the trailing newline a program always prints, so the
// fenced output block holds exactly the lines.
fn drop_last_newline(s string) string {
	if s.ends_with('\n') {
		return s[..s.len - 1]
	}
	if s.ends_with('\r\n') {
		return s[..s.len - 2]
	}
	return s
}

// collect_markdown gathers the Markdown pages under a path: a directory is
// walked, a file is taken as given.
fn collect_markdown(path string, mut files []string) {
	if os.is_dir(path) {
		for entry in os.ls(path) or { []string{} } {
			collect_markdown(os.join_path(path, entry), mut files)
		}
		return
	}
	if path.ends_with('.md') && !path.ends_with('SUMMARY.md') {
		files << path
	}
}

// stable_output is what a reader would see under the block, or '' when there
// is nothing worth showing: no output, an error, or output that moves between
// runs.
fn stable_output(code string, path string, mut skipped []string) string {
	if may_be_concurrent(code) {
		skipped << '${path}: the block starts goroutines'
		return ''
	}
	first := clean_output(run_block(code) or {
		skipped << '${path}: ${err.msg()}'
		return ''
	})
	if first.trim_space() == '' {
		return ''
	}
	if looks_like_an_address(first) {
		skipped << '${path}: output looks like a memory address'
		return ''
	}
	second := clean_output(run_block(code) or { return '' })
	// A block whose output moves between runs is not one a book can show, so
	// it is left to the reader.
	if first.trim_space() != second.trim_space() {
		skipped << '${path}: output is not stable'
		return ''
	}
	return first
}

fn main() {
	mut args := os.args[1..].clone()
	// --clean only rewrites existing fences; it compiles nothing.
	mut generate := true
	if args.len > 0 && args[0] == '--clean' {
		generate = false
		args = args[1..]
	}
	if args.len == 0 {
		args = ['src']
	}
	mut files := []string{}
	for arg in args {
		collect_markdown(arg, mut files)
	}
	mut added := 0
	mut skipped := []string{}
	// The output of a block depends on its code and nothing else, so an
	// identical block in another language is answered from the first run.
	mut cache := map[string]string{}
	for path in files {
		text := os.read_file(path) or { continue }
		lines := text.replace('\r\n', '\n').split('\n')
		blocks := find_blocks(lines)
		mut out := []string{}
		mut at := 0
		for b := 0; b < blocks.len; b++ {
			block := blocks[b]
			out << lines[at..block.start]
			at = block.end + 1
			if block.lang == 'output' {
				// An `output` fence from an earlier run can still hold compiler
				// diagnostics; keep only the lines a reader should see, and
				// drop the fence when nothing is left.
				cleaned := clean_output(block.body.join('\n')).trim_space()
				if cleaned != '' {
					out << lines[block.start]
					out << cleaned.split('\n')
					out << lines[block.end]
				}
				continue
			}
			for l in block.start .. block.end + 1 {
				out << lines[l]
			}
			if block.lang != 'v' || !generate {
				continue
			}
			if b + 1 < blocks.len && blocks[b + 1].lang == 'output'
				&& clean_output(blocks[b + 1].body.join('\n')).trim_space() != '' {
				continue
			}
			code := block.body.join('\n')
			mut shown := ''
			if code in cache {
				shown = cache[code]
			} else {
				shown = stable_output(code, path, mut skipped)
				cache[code] = shown
			}
			if shown == '' {
				continue
			}
			out << '```output'
			out << drop_last_newline(shown).split('\n')
			out << '```'
			added++
		}
		out << lines[at..]
		os.write_file(path, out.join('\n')) or {
			eprintln('cannot write ${path}: ${err}')
			continue
		}
	}
	println('show_outputs: wrote ${added} output blocks')
	for s in skipped {
		println('SKIP ${s}')
	}
}

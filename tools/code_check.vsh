#!/usr/bin/env v run

// Compile and run every V code block in the book.
//
// Usage: v run tools/code_check.vsh [dir ...]
//
// Without arguments the English src/ is checked, because every translation
// reuses the same code blocks. Pass a directory to check a translation:
// `v run tools/code_check.vsh translations/zh/src`.
//
// Each block is written to its own temporary main.v and compiled in isolation,
// which is why every example in the book has to be self contained.
import os

struct CodeBlock {
	lang string
	code string
	line int
	file string
mut:
	// expected is what the following `output` fence promises; empty when the
	// lesson does not show what the block prints.
	expected string
}

struct Failure {
	file    string
	line    int
	message string
}

// RunResult is one block's answer. A block's result depends only on its code
// and mode, so an identical block in another language reuses it instead of
// being compiled again.
struct RunResult {
	ok  bool
	msg string
	out string
}

fn collect_md_files(dir string, mut files []string) {
	entries := os.ls(dir) or { return }
	for entry in entries {
		if entry.starts_with('.') {
			continue
		}
		path := os.join_path(dir, entry)
		if os.is_dir(path) {
			collect_md_files(path, mut files)
		} else if entry.ends_with('.md') && entry != 'SUMMARY.md' {
			files << path
		}
	}
}

fn extract_v_code_blocks(content string, file string) []CodeBlock {
	mut blocks := []CodeBlock{}
	lines := content.replace('\r\n', '\n').split('\n')
	mut in_block := false
	mut lang := ''
	mut code := []string{}
	mut start := 0
	// The index of the `v` block an `output` fence would belong to, or -1 when
	// the fence above is not a `v` block waiting for its output. The fence
	// follows the block it describes, so it is attached backwards, never
	// carried forward to the next block.
	mut open_v := -1
	for i, line in lines {
		trimmed := line.trim_space()
		if trimmed.starts_with('```') {
			if !in_block {
				in_block = true
				lang = trimmed[3..].trim_space()
				code = []string{}
				start = i + 1
			} else {
				in_block = false
				match lang {
					'v', 'v no_run' {
						blocks << CodeBlock{
							lang: lang
							code: code.join('\n') + '\n'
							line: start
							file: file
						}
						open_v = if lang == 'v' { blocks.len - 1 } else { -1 }
					}
					'output' {
						if open_v >= 0 {
							blocks[open_v].expected = code.join('\n')
						}
						open_v = -1
					}
					else {
						open_v = -1
					}
				}
			}
			continue
		}
		if in_block {
			code << line
		}
	}
	return blocks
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
// come with them, so a comparison is between two runs of the program rather
// than between a run and a warning.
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

fn run_block(block CodeBlock) (bool, string, string) {
	if block.lang == 'v ignore' {
		return true, 'skipped', ''
	}
	tmp_dir := os.join_path(os.vtmp_dir(), 'vbook-code-${os.getpid()}')
	os.mkdir_all(tmp_dir) or {}
	tmp_file := os.join_path(tmp_dir, 'main.v')
	os.write_file(tmp_file, block.code) or { return false, 'cannot write temp file', '' }
	// The block runs with its own directory as the working directory, so an
	// example that writes a file does not drop it into the repository.
	tool := if block.lang == 'v no_run' { '-check' } else { 'run' }
	mut res := os.Result{}
	if os.user_os() == 'windows' {
		res = os.exec(['cmd', '/c', 'cd /d ${tmp_dir} && v ${tool} main.v'])
	} else {
		res = os.exec(['sh', '-c', 'cd ${tmp_dir} && v ${tool} main.v'])
	}
	if res.exit_code != 0 {
		return false, res.output, ''
	}
	// `v -check` only compiles, so it prints nothing to compare an output fence
	// against.
	if block.lang == 'v no_run' {
		return true, 'ok', ''
	}
	return true, 'ok', res.output
}

fn main() {
	// With no arguments the English source is checked, because every
	// translation reuses the same code blocks. Pass a translation's src
	// directory to check that language on its own.
	args := os.args[1..]
	dirs := if args.len == 0 { ['src'] } else { args }
	mut total := 0
	mut passed := 0
	mut skipped := 0
	mut failures := []Failure{}
	mut cache := map[string]RunResult{}
	for dir in dirs {
		if !os.is_dir(dir) {
			eprintln('code_check: no such directory: ${dir}')
			continue
		}
		mut files := []string{}
		collect_md_files(dir, mut files)
		for file in files.sorted() {
			content := os.read_file(file) or { continue }
			seen := total
			for block in extract_v_code_blocks(content, file) {
				total++
				key := '${block.lang}\n${block.code}'
				if key !in cache {
					ok, msg, out := run_block(block)
					cache[key] = RunResult{
						ok:  ok
						msg: msg
						out: out
					}
				}
				res := cache[key]
				ok := res.ok
				msg := res.msg
				out := res.out
				if ok {
					passed++
					if msg == 'skipped' {
						skipped++
					}
				} else {
					failures << Failure{
						file:    file
						line:    block.line
						message: msg
					}
				}
				// A block with an `output` fence under it has promised what V
				// prints. A lesson that shows a program and a stale answer is
				// worse than one showing neither.
				if block.lang == 'v' && block.expected != '' && ok {
					total++
					printed := clean_output(out).trim_space()
					promised := clean_output(block.expected).trim_space()
					if printed == promised {
						passed++
					} else {
						failures << Failure{
							file:    file
							line:    block.line
							message: 'the lesson promises this output:\n${promised}\nbut the block printed:\n${printed}'
						}
					}
				}
			}
			// Progress per page, so a hang or a slow block has a name.
			if total > seen {
				println('code_check: ${file}: ${total} blocks checked')
			}
		}
		println('code_check: ${dir}: ${total} blocks seen so far')
	}
	println('')
	println('V code blocks: ${passed}/${total} passed (${skipped} skipped, ${failures.len} failed)')
	for f in failures {
		eprintln('FAIL ${f.file}:${f.line}')
		eprintln('${f.message}')
	}
	if failures.len > 0 {
		exit(1)
	}
}

# Testing the Tool

`assert` is the whole testing framework for a small function:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

In a project, each `test_` function lives in a `_test.v` file and `v test .`
runs them:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Two details matter here. The test file must declare `module main` to see
functions from the sibling files in this V version - without the declaration
`v test .` reports `unknown function: word_count`. And a test file has no
`fn main`; `v test` supplies the runner.

```bash
v test .
```

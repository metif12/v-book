#!/usr/bin/env v run

if os.args.len < 4 {
	println('Usage: v run scripts/new_locale.vsh <code> <english-name> <native-name> [--rtl]')
	exit(1)
}

code := os.args[1]
name := os.args[2]
native := os.args[3]
rtl := '--rtl' in os.args

locale_src := os.join_path('translations', code, 'src')
os.mkdir_all(locale_src) or { panic(err) }

mut copied := 0
for page in os.ls('src') or { panic(err) } {
	if !page.ends_with('.md') {
		continue
	}
	content := os.read_file(os.join_path('src', page)) or { panic(err) }
	os.write_file(os.join_path(locale_src, page), content) or { panic(err) }
	copied++
}

println('Created ${locale_src} with ${copied} pages copied from the English source')
println('Language: ${name} (${native})')
println('')
println('Next steps:')
println('1. Translate ${locale_src}/SUMMARY.md')
println('2. Translate the chapters progressively - code blocks stay in English')
if rtl {
	println("3. Add '${code}' to the locales list in site/site.v with dir 'rtl'")
} else {
	println("3. Add '${code}' to the locales list in site/site.v")
}
println('4. Build and check: v run site')

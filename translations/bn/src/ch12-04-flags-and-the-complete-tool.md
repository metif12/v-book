# Flags and the Complete Tool

আসল টুল পাথের পাশাপাশি option-ও পড়ে। ছোট টুলের জন্য প্রতিটি আর্গুমেন্টের উপর একটি `match` যথেষ্ট:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

স্ট্যান্ডার্ড লাইব্রেরিতে GNU-ধাঁচের পার্সারের জন্য `flag` module-ও আছে; option তালিকা এক মুঠোর বেশি বড় হলে এটি ব্যবহার করা ভালো।

## ধাপ ৭: সম্পূর্ণ টুল

টুকরোগুলো একসাথে জোড়া লাগিয়ে - আর্গুমেন্ট, ফাইল বা stdin, এরর রিপোর্টিং আর একটি exit কোড:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

এই ব্লকটি `v no_run` কারণ আর্গুমেন্ট ছাড়া শুরু করলে এটি stdin পড়ে - টেস্ট হারনেসে চালালে ইনপুটের জন্য অনন্তকাল অপেক্ষা করত। CI তবুও এটিকে কম্পাইল করে, আর আপনি নিজে চালাতে পারেন:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` স্ট্যান্ডার্ড এররে লেখে, তাই এররের লাইন কখনো স্ট্যান্ডার্ড আউটপুটের সংখ্যাগুলোর সাথে মেশে না - সংখ্যাগুলো পাইপযোগ্য থাকে।

# ডিবাগিং ও স্ক্রিপ্ট

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### নির্ণয়: v doctor আর v env

`v doctor` একটি বাগ রিপোর্টের দরকারি বিবরণ প্রিন্ট করে: কম্পাইলারের সংস্করণ, git অবস্থা, পরিবেশ, আর খুঁজে পাওয়া C টুলচেইন। এটি `v` এক্সিকিউটেবলের নয় এমন `vlib`, বা যে চেকআউট V যেই commit থেকে বিল্ড হয়েছিল সেখানে নেই তাও চিহ্নিত করে।

```bash
v doctor
```

`v env` কম্পাইলারের ব্যবহৃত সেটিংস এক লাইনে একটি করে প্রিন্ট করে, ভেরিয়েবল সেট না থাকলে V যে মানে ফিরে যেত তা সহ - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`। একটি নাম দিলে শুধু তার মান পাবেন, যা শেল substitution চায়, আর `-json` সবগুলোকে এক অবজেক্টে দেয়:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Coverage

Coverage দুই ধাপের প্রক্রিয়া: `-coverage` দিয়ে কম্পাইল করুন, চালান, তারপর কাউন্টার পড়ুন।

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

প্রতি রানের মাঝে coverage ডিরেক্টরি মুছে দিন: কাউন্টার যোগ হয়, তাই পুরনোটি আর না থাকা coverage রিপোর্ট করে। শুধু reflection দিয়ে পৌঁছানো ফাংশন কম্পাইল ও গোনার জন্য মাঝেমধ্যে `-no-skip-unused` দরকার।

## কম্পাইলারের এরর ছোট করা

`v reduce` ব্যর্থ প্রোগ্রামকে ক্ষুদ্রতম সোর্সে নামায় যা এখনো এররটি পুনরুৎপাদন করে:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` ছাড়া এটি শুধু C কম্পাইলেশন এরর খোঁজে, তাই চেকারের এরর হলে তার টেক্সট দিতে হয়। ফলাফল বর্তমান ফোল্ডারে `rpdc_<file>.v`-এ আসে। এটিকে `v bug`-এর সাথে জোড়া দিন, যা GitHub-এ আগে থেকে ভরা ইস্যু খোলে, ফলে রিপোর্টে আপনি যে ফাইল সম্পাদনা করছিলেন তার বদলে ন্যূনতম পুনরুৎপাদক থাকে।

## সময় মাপা আর পুনরাবৃত্তি

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

দুটি কমান্ডের মধ্যে কোনটি আসলে সস্তা তা ভাবলে `v time` উত্তর। `v repeat` একটি কমান্ড কয়েকবার চালিয়ে গড় ও বিস্তার রিপোর্ট করে, `-w` ওয়ার্মআপ রান, `-s` সিরিজ আর CI-র জন্য `-m`/`-f` রিগ্রেশন সীমা সহ। `v retry` অস্থির নেটওয়ার্ক কল বা ব্যস্ত পোর্টের জন্য; `-r` আর `-t` তার সীমা বদলায়, আর কমান্ডের আগে `--` তার নিজের ফ্ল্যাগ V-এর পার্সার থেকে দূরে রাখে।

## প্রোফাইলিং

প্রোফাইলিং কমান্ড নয়, বিল্ড ফ্ল্যাগ। `-profile` প্রোগ্রামে ইন্সট্রুমেন্ট বসায়, বেরোনোর সময় প্রোফাইল লেখে, আর `-prof` ছোট বানান:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

রিপোর্টে পাঁচটি কলাম: কল সংখ্যা, মোট সময়, একচেটিয়া সময়, গড় সময়, আর ফাংশনের নাম। একচেটিয়া সময়ের কলামই দেখায় প্রোগ্রাম আসলে সময় কোথায় কাটায়, আর যার উপর সাজানো দরকার:

```bash
sort -n -k3 profile.txt | tail
```

উপকারী সঙ্গী:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

দ্রুত পরিমাপের জন্য প্রোগ্রামের ভিতরের একটি স্টপওয়াচ প্রায়ই যথেষ্ট - [পারফরম্যান্স এবং বেঞ্চমার্কিং](ch19-performance-and-benchmarking.md)-এ প্যাটার্নটি আছে।


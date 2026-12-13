# অধ্যায় 19: টুলিং

`v` কমান্ড শুধু কম্পাইলার নয়, একটি টুলচেইন। এই অধ্যায়ে সেই কমান্ডগুলো যা আসলে ব্যবহার করবেন, প্রতিটি কী করে, আর কী প্রিন্ট করে।

## মূল বিষয়

### v fmt

V সোর্স কোড ফরম্যাট করে। `v fmt` ফরম্যাট করা সোর্স স্ট্যান্ডার্ড আউটপুটে লেখে, তাই ফাইল বদলায় `-w`:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` আর `-c` দুটোই যাচাই করে, `-c` দুটির মধ্যে দ্রুত আর `-verify` বেশি নির্ভুল। সেভে `-w`-ই চান। কোডের একটি ব্লক যেমন লেখা তেমন রাখতে `// vfmt off` আর `// vfmt on`-এ মোড়ান।

ডিফল্টভাবে `v fmt` সরানো `json` module-কেও `json2`-তে মাইগ্রেট করে; import অক্ষত রাখতে `-no-migrate-json2` দিন।

### v vet

সন্দেহজনক কোড গঠন রিপোর্ট করে। এটি সঠিকতা আর আকৃতি নিয়ে, কম্পাইলেশন নয়, তাই `v test`-এর আগে চালান:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

এটি স্পেস ইনডেন্টেশনের মতো স্টাইলের গাফিলতিও ধরে, ফলে `v fmt`-এর মধ্য দিয়ে না যাওয়া ফাইলের উপর এটি সস্তা দ্বিতীয় জোড়া চোখ।

### v test

একটি ডিরেক্টরি বা ফাইলের `_test.v` ফাইল চালায়:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` ফাংশনগুলো স্বয়ংক্রিয়ভাবে কল হয়, আর তাদের ভিতরের `assert` ব্যর্থতা তার লোকেশনসহ লিপিবদ্ধ করে।

#### নির্দিষ্ট টেস্ট চালানো

`-run-only` glob প্যাটার্ন নেয়, আর শুধু মেলা `test_` ফাংশনগুলো চলে। মেলা ফাংশনহীন ফাইল বাদ পড়ে:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob `*` আর `?` সমর্থন করে - এরা রেগুলার এক্সপ্রেশন নয়। প্যাটার্নে টাইপো থাকলে কিছুই মেলে না, আর V তবুও সাফল্য রিপোর্ট করে, তাই মোট সংখ্যা দেখুন।

#### আরও টেস্ট option

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

ডক কমেন্ট থেকে module-এর ডকুমেন্টেশন তৈরি করে। module পয়েন্ট না করে নাম দেওয়া হয়:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` একসাথে প্রতিটি স্ট্যান্ডার্ড লাইব্রেরি module-এর ডকুমেন্টেশন রেন্ডার করে। `-all` প্রাইভেট ঘোষণাও যোগ করে, `-os cross` প্রতিটি প্ল্যাটফর্মের symbol ডকুমেন্ট করে, আর `-check-examples` ডক কমেন্টের উদাহরণ রান না করে কম্পাইল করে।

## আরও গভীরে

### কম্পাইলারের মধ্য দিয়ে কোড পড়া

তিনটি কমান্ড প্রতিটি ফাইল না পড়েই কোডবেস সম্পর্কে প্রশ্নের উত্তর দেয়:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` ছাড়া `v ast` প্রিন্ট না করে `site/main.json` লেখে। `v where` একটি kind (`fn`, `struct`, `method`, `enum`, `const`, ...) আর নাম নেয়, এবং `-mod main` প্রজেক্টে সীমিত না রাখলে vlib-ও খোঁজে। `v mod why` প্রতি লাইনে একটি module প্রিন্ট করে, প্রজেক্ট থেকে শুরু করে যে module-টি জিজ্ঞেস করলেন সেটি পর্যন্ত; কোনো module কেউ import না করলে তা বলে দেয়, আর সেই ক্ষেত্রটিই কাজ করার মতো।

### Coverage

Coverage দুই ধাপের প্রক্রিয়া: `-coverage` দিয়ে কম্পাইল করুন, চালান, তারপর কাউন্টার পড়ুন।

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

প্রতি রানের মাঝে coverage ডিরেক্টরি মুছে দিন: কাউন্টার যোগ হয়, তাই পুরনোটি আর না থাকা coverage রিপোর্ট করে। শুধু reflection দিয়ে পৌঁছানো ফাংশন কম্পাইল ও গোনার জন্য মাঝেমধ্যে `-no-skip-unused` দরকার।

### কম্পাইলারের এরর ছোট করা

`v reduce` ব্যর্থ প্রোগ্রামকে ক্ষুদ্রতম সোর্সে নামায় যা এখনো এররটি পুনরুৎপাদন করে:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` ছাড়া এটি শুধু C কম্পাইলেশন এরর খোঁজে, তাই চেকারের এরর হলে তার টেক্সট দিতে হয়। ফলাফল বর্তমান ফোল্ডারে `rpdc_<file>.v`-এ আসে। এটিকে `v bug`-এর সাথে জোড়া দিন, যা GitHub-এ আগে থেকে ভরা ইস্যু খোলে, ফলে রিপোর্টে আপনি যে ফাইল সম্পাদনা করছিলেন তার বদলে ন্যূনতম পুনরুৎপাদক থাকে।

### প্রজেক্ট পরিচ্ছন্নতা

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

ডকুমেন্টেশন না থাকলে `v missdoc --verify` non-zero হয়ে বেরোয়, যা CI রূপ। `v check-md` markdown ফাইলের V উদাহরণ কম্পাইল করে - এই বইয়ের নিজের `tools/code_check.vsh`-এর মতোই ধারণা - আর ভাঙা বা অফরম্যাট ব্লক রিপোর্ট করে। `v bump` `v.mod`-এ (বা আপনার নাম দেওয়া ফাইলে) প্রথম সংস্করণের মতো দেখতে লাইন খুঁজে তা এক বাড়ায়।

### ফাইল এমবেড করা

`v bin2v` যেকোনো ফাইলকে V কনস্ট্যান্টে বদলায়, ফলে প্রোগ্রাম ডিস্ক থেকে পড়ার বদলে তার ইমেজ আর ফন্ট সাথে বহন করতে পারে:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

জেনারেট হওয়া ফাইলে `logo_png` আর `logo_png_len` থাকে (প্রাইভেট কনস্ট্যান্ট, তাই যে module ব্যবহার করে সেখানেই জেনারেট করুন)। `-w` ছাড়া সোর্স stdout-এ যায়। এক ফাইলের জন্য `$embed_file('logo.png')` কম্পাইল টাইমে একই কাজ করে।

### সময় মাপা আর পুনরাবৃত্তি

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

দুটি কমান্ডের মধ্যে কোনটি আসলে সস্তা তা ভাবলে `v time` উত্তর। `v repeat` একটি কমান্ড কয়েকবার চালিয়ে গড় ও বিস্তার রিপোর্ট করে, `-w` ওয়ার্মআপ রান, `-s` সিরিজ আর CI-র জন্য `-m`/`-f` রিগ্রেশন সীমা সহ। `v retry` অস্থির নেটওয়ার্ক কল বা ব্যস্ত পোর্টের জন্য; `-r` আর `-t` তার সীমা বদলায়, আর কমান্ডের আগে `--` তার নিজের ফ্ল্যাগ V-এর পার্সার থেকে দূরে রাখে।

### কোডিং এজেন্টদের সাথে কথা: v mcp

V একটি Model Context Protocol সার্ভার দেয় যা কম্পাইলারকেই টুল হিসেবে প্রকাশ করে:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

টুলগুলো এমন প্রশ্নের উত্তর দেয় যা শুধু কম্পাইলার দিতে পারে: ফাইল কী ঘোষণা করে (`v_symbols`), symbol কোথায় ব্যবহার হয় (`v_references`), কোড টাইপ-চেক হয় কি না (`v_check`), stdlib ফাংশনের সিগনেচার কী (`v_stdlib_doc`), সাথে ফরম্যাটার, rename আর guarded-edit টুল। `v mcp serve --read-only` কোনো লেখার টুল রেজিস্টার করে না, আর `v mcp install --print` এন্ট্রি না লিখেই দেখায়। যে ক্লায়েন্টগুলো জানে: opencode, claude-code, cursor, vscode, zed আর gemini।

### কম্পাইলারের সাথে আসা skill

কম্পাইলার এজেন্ট skill-ও বহন করে - সাধারণ কাজের জন্য ছোট নির্দেশনা সেট:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### বিল্ড যাচাই

`-check` একটি বিল্ড ফ্ল্যাগ: বাইনারি না বানিয়ে প্রতিটি ফাংশন স্ক্যান, parse আর check করে।

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"এটা এখনো কম্পাইল হয় কি" এর দ্রুত উত্তর এটিই, আর এডিটর সেভে এটিই চালায়। শুধু C কম্পাইলেশন বা লিংকের সময় দেখা দেওয়া এরর এটি ধরে না - তার জন্য আসল বিল্ড দরকার।

### ক্রস-কম্পাইলেশন

V এক মেশিন থেকেই অন্য অপারেটিং সিস্টেম ও আর্কিটেকচারের জন্য কোড কম্পাইল করতে পারে:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[ক্রস-কম্পাইলেশন এবং ডেপ্লয়মেন্ট](ch21-cross-compilation-and-deployment.md) প্রোডাকশন বিল্ড আর রিলিজ পাইপলাইন কভার করে।

### প্রোফাইলিং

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

দ্রুত পরিমাপের জন্য প্রোগ্রামের ভিতরের একটি স্টপওয়াচ প্রায়ই যথেষ্ট - [পারফরম্যান্স এবং বেঞ্চমার্কিং](ch22-performance-and-benchmarking.md)-এ প্যাটার্নটি আছে।

### নির্ণয়: v doctor আর v env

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

### হালনাগাদ: v up আর v clean

`v up` GitHub থেকে V কম্পাইলার আপডেট করে, তারপর সাথে থাকা TinyCC-র আপডেট খুঁজে দেখে আর কিছু বদলালে পুরনো ক্যাশ পরিষ্কার করে:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

বিল্ড তার এক্সিকিউটেবল সোর্সের পাশে রাখে, সোর্সের নামে। `v clean` ঠিক সেই নামটিই সরায়, আর কিছুই না:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

## প্যাকেজ আর টুল

Module ইনস্টল হয় [VPM](https://vpm.url4e.com) থেকে `~/.vmodules`-এ:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

প্রজেক্টের জন্য রিজলভ হওয়া ডিপেন্ডেন্সি `v.mod.lock`-এ লেখা থাকে, আর `v install --locked` সেগুলো ভিন্নভাবে রিজলভ করতে অস্বীকার করে।

`v link` বর্তমান প্রজেক্টকে `~/.vmodules`-এ symlink করে, এভাবেই module ডেভেলপ করে একইসাথে ব্যবহার করেন। `v unlink` তা ফিরিয়ে নেয়।

`v tool NAME` নাম দিয়ে একটি টুল module বিল্ড ও রান করে, import যেভাবে রিজলভ করত সেভাবে - মনে রাখার পাথ নেই:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `v fmt` চালিয়ে ফাইল বদলাবে ভাবা | ফরম্যাট করা সোর্স প্রিন্ট হয় | `v fmt -w` ব্যবহার করুন |
| একমাত্র CI গেট হিসেবে `v fmt -c` | `-verify`-এর চেয়ে দ্রুত কিন্তু কম নির্ভুল | CI-তে `-verify` ব্যবহার করুন |
| `-run-only`-তে টাইপো | কিছুই মেলে না, আর V ০ টেস্টে সাফল্য রিপোর্ট করে | প্যাটার্ন আর মোট দেখুন |
| `v -check` C এরর ধরবে ভাবা | শুধু V কোড parse ও check হয় | আসল বিল্ডও করুন |
| CI পাইপলাইনে `v up` | বিল্ডের নিচেই কম্পাইলার বদলায় | একটি সংস্করণ পিন করুন |
| বাগ রিপোর্টে `v doctor` ঐচ্ছিক ভাবা | এটি vlib/কম্পাইলার অসামঞ্জস্যের ওয়ার্নিং বহন করে | পুরোটা পেস্ট করুন |
| স্ক্রিপ্টে `v watch` চালানো | চলতে থাকে আর প্রতিবার বদলে আবার চলে | টার্মিনালে চালান |
| Coverage ডিরেক্টরি পুনরায় ব্যবহার | কাউন্টার যোগ হয়, তাই রিপোর্ট পুরনো | রানের মাঝে মুছে দিন |

## রেফারেন্স

| কমান্ড | যে প্রশ্নের উত্তর দেয় |
|---|---|
| `v fmt` | সোর্স ফরম্যাট করা? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | কিছু সন্দেহজনক দেখায়? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | টেস্ট পাস করে? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | এই module কী ডকুমেন্ট করে? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | এই ফাইলের আকৃতি কী? (stdout-এ JSON-এর জন্য `-p`) |
| `v where` | এই symbol কোথায় ঘোষিত? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | এই module কে import করে? |
| `v reduce` | এখনো ফেল করা সবচেয়ে ছোট সোর্স কী? |
| `v cover` | টেস্ট রান কী চালিয়েছ? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | কোন পাবলিক ফাংশনে ডক কমেন্ট নেই? (`-p`, `--verify`) |
| `v check-md` | এই Markdown-এর V ব্লকগুলো কম্পাইল হয়? |
| `v bump` | `v.mod`-এর সংস্করণ এগিয়ে নিন (`--patch`, `--minor`, `--major`) |
| `v bin2v` | এই ফাইলগুলো V কনস্ট্যান্ট হিসেবে এমবেড করুন |
| `v time`, `v repeat`, `v retry` | কত সময় লাগে, আর অস্থির কি? |
| `v mcp` | কোডিং এজেন্ট এই কম্পাইলারের সাথে কীভাবে কথা বলে? (`serve`, `tools`, `install`) |
| `v skills` | এই কম্পাইলার কোন এজেন্ট skill দেয়? (`list`, `add`, `update`) |
| `v -check` | V কোড এখনো কম্পাইল হয়? |
| `v -profile` | প্রোগ্রাম সময় কোথায় কাটায়? |
| `v doctor`, `v env` | এই ইনস্টলেশন কী করছে? |
| `v up`, `v clean` | কম্পাইলার আপডেট করুন, বিল্ডের অবশিষ্ট সরান |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | প্যাকেজ ম্যানেজমেন্ট |
| `v link`, `v unlink` | লোকাল চেকআউটকে ইনস্টল করা module হিসেবে ব্যবহার |
| `v tool` | নাম দিয়ে টুল module চালান |

## অনুশীলনী

1. প্রজেক্টে `v fmt -l .` চালান, তালিকাভুক্ত একটি ফাইল `-w` দিয়ে ফরম্যাট করুন, আর নিশ্চিত করুন তা তালিকা থেকে মিলিয়ে গেছে।
2. দুটি `test_` ফাংশন যোগ করুন, একটি ফেল করান, আর `-run-only` দিয়ে শুধু অন্যটি চালান।
3. ছোট প্রোগ্রাম `-profile profile.txt` দিয়ে কম্পাইল করুন, তারপর রিপোর্ট একচেটিয়া সময় অনুযায়ী সাজিয়ে সবচেয়ে ধীর ফাংশনের নাম দিন।

## পরবর্তী

[অধ্যায় 20: ফাইনাল প্রজেক্ট: ওয়েব অ্যাপ্লিকেশন](ch20-final-project.md)

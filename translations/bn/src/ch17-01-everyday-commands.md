# প্রতিদিনের কমান্ড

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

## v vet

সন্দেহজনক কোড গঠন রিপোর্ট করে। এটি সঠিকতা আর আকৃতি নিয়ে, কম্পাইলেশন নয়, তাই `v test`-এর আগে চালান:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

এটি স্পেস ইনডেন্টেশনের মতো স্টাইলের গাফিলতিও ধরে, ফলে `v fmt`-এর মধ্য দিয়ে না যাওয়া ফাইলের উপর এটি সস্তা দ্বিতীয় জোড়া চোখ।

## v test

একটি ডিরেক্টরি বা ফাইলের `_test.v` ফাইল চালায়:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` ফাংশনগুলো স্বয়ংক্রিয়ভাবে কল হয়, আর তাদের ভিতরের `assert` ব্যর্থতা তার লোকেশনসহ লিপিবদ্ধ করে।

### নির্দিষ্ট টেস্ট চালানো

`-run-only` glob প্যাটার্ন নেয়, আর শুধু মেলা `test_` ফাংশনগুলো চলে। মেলা ফাংশনহীন ফাইল বাদ পড়ে:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob `*` আর `?` সমর্থন করে - এরা রেগুলার এক্সপ্রেশন নয়। প্যাটার্নে টাইপো থাকলে কিছুই মেলে না, আর V তবুও সাফল্য রিপোর্ট করে, তাই মোট সংখ্যা দেখুন।

### আরও টেস্ট option

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### হালনাগাদ: v up আর v clean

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

বিল্ড ডিফল্টভাবে প্রতি module ক্যাশ হয়: অপরিবর্তিত module তাদের পার্স করা ঘোষণা আর নেটিভ অবজেক্ট পুনরায় ব্যবহার করে, এজন্যই একটি প্রজেক্টের দ্বিতীয় বিল্ড অনেক দ্রুত। `-nocache` একটি বিল্ডের জন্য তা বন্ধ করে, আর ক্যাশ পুরনো সন্দেহ হলে `v wipe-cache` তা সরায়। (পুরনো `-usecache` ফ্ল্যাগ আর নেই: ক্যাশিং সহজভাবে চালু।)

## v doc

ডক কমেন্ট থেকে module-এর ডকুমেন্টেশন তৈরি করে। module পয়েন্ট না করে নাম দেওয়া হয়:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` একসাথে প্রতিটি স্ট্যান্ডার্ড লাইব্রেরি module-এর ডকুমেন্টেশন রেন্ডার করে। `-all` প্রাইভেট ঘোষণাও যোগ করে, `-os cross` প্রতিটি প্ল্যাটফর্মের symbol ডকুমেন্ট করে, আর `-check-examples` ডক কমেন্টের উদাহরণ রান না করে কম্পাইল করে।
## কম্পাইলারের মধ্য দিয়ে কোড পড়া

তিনটি কমান্ড প্রতিটি ফাইল না পড়েই কোডবেস সম্পর্কে প্রশ্নের উত্তর দেয়:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` ছাড়া `v ast` প্রিন্ট না করে `site/main.json` লেখে। `v where` একটি kind (`fn`, `struct`, `method`, `enum`, `const`, ...) আর নাম নেয়, এবং `-mod main` প্রজেক্টে সীমিত না রাখলে vlib-ও খোঁজে। `v mod why` প্রতি লাইনে একটি module প্রিন্ট করে, প্রজেক্ট থেকে শুরু করে যে module-টি জিজ্ঞেস করলেন সেটি পর্যন্ত; কোনো module কেউ import না করলে তা বলে দেয়, আর সেই ক্ষেত্রটিই কাজ করার মতো।

## প্রজেক্ট পরিচ্ছন্নতা

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

ডকুমেন্টেশন না থাকলে `v missdoc --verify` non-zero হয়ে বেরোয়, যা CI রূপ। `v check-md` markdown ফাইলের V উদাহরণ কম্পাইল করে - এই বইয়ের নিজের `tools/code_check.vsh`-এর মতোই ধারণা - আর ভাঙা বা অফরম্যাট ব্লক রিপোর্ট করে। `v bump` `v.mod`-এ (বা আপনার নাম দেওয়া ফাইলে) প্রথম সংস্করণের মতো দেখতে লাইন খুঁজে তা এক বাড়ায়।

## ফাইল এমবেড করা

`v bin2v` যেকোনো ফাইলকে V কনস্ট্যান্টে বদলায়, ফলে প্রোগ্রাম ডিস্ক থেকে পড়ার বদলে তার ইমেজ আর ফন্ট সাথে বহন করতে পারে:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

জেনারেট হওয়া ফাইলে `logo_png` আর `logo_png_len` থাকে (প্রাইভেট কনস্ট্যান্ট, তাই যে module ব্যবহার করে সেখানেই জেনারেট করুন)। `-w` ছাড়া সোর্স stdout-এ যায়। এক ফাইলের জন্য `$embed_file('logo.png')` কম্পাইল টাইমে একই কাজ করে।

## বিল্ড যাচাই

`-check` একটি বিল্ড ফ্ল্যাগ: বাইনারি না বানিয়ে প্রতিটি ফাংশন স্ক্যান, parse আর check করে।

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"এটা এখনো কম্পাইল হয় কি" এর দ্রুত উত্তর এটিই, আর এডিটর সেভে এটিই চালায়। শুধু C কম্পাইলেশন বা লিংকের সময় দেখা দেওয়া এরর এটি ধরে না - তার জন্য আসল বিল্ড দরকার।

## ক্রস-কম্পাইলেশন

V এক মেশিন থেকেই অন্য অপারেটিং সিস্টেম ও আর্কিটেকচারের জন্য কোড কম্পাইল করতে পারে:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[ক্রস-কম্পাইলেশন এবং ডেপ্লয়মেন্ট](ch18-cross-compilation-and-deployment.md) প্রোডাকশন বিল্ড আর রিলিজ পাইপলাইন কভার করে।


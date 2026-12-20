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

## v doc

ডক কমেন্ট থেকে module-এর ডকুমেন্টেশন তৈরি করে। module পয়েন্ট না করে নাম দেওয়া হয়:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` একসাথে প্রতিটি স্ট্যান্ডার্ড লাইব্রেরি module-এর ডকুমেন্টেশন রেন্ডার করে। `-all` প্রাইভেট ঘোষণাও যোগ করে, `-os cross` প্রতিটি প্ল্যাটফর্মের symbol ডকুমেন্ট করে, আর `-check-examples` ডক কমেন্টের উদাহরণ রান না করে কম্পাইল করে।

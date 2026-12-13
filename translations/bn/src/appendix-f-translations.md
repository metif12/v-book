# অতিরিক্ত F: অনুবাদ

এই বই ১৬টি ভাষায় পাওয়া যায়। ইংরেজি সোর্সই ক্যানোনিকাল: প্রতিটি অন্য ভাষা Markdown-এর একটি ট্রি যা `src/`-কে মিরর করে এবং একই সূচিপত্র থেকে বিল্ড হয়।

| কোড | ভাষা | দিক | অবস্থা |
|------|----------|-----------|-------|
| en | English | LTR | Canonical |
| de | Deutsch | LTR | Behind the English edition |
| es | Español | LTR | Behind the English edition |
| fr | Français | LTR | Behind the English edition |
| zh | 简体中文 | LTR | Behind the English edition |
| ru | Русский | LTR | Behind the English edition |
| ja | 日本語 | LTR | Behind the English edition |
| ko | 한국어 | LTR | Behind the English edition |
| pt | Português | LTR | Behind the English edition |
| it | Italiano | LTR | Behind the English edition |
| ar | العربية | RTL | Behind the English edition |
| fa | فارسی | RTL | Behind the English edition |
| hi | हिन्दी | LTR | Behind the English edition |
| bn | বাংলা | LTR | Behind the English edition |
| ur | اردو | RTL | Behind the English edition |
| id | Bahasa Indonesia | LTR | Behind the English edition |
| tr | Türkçe | LTR | Behind the English edition |

সাইটের শেল বদলানোর সময় তিনটি ডান-থেকে-বাম ভাষার দিকে নজর রাখতে হবে: `book.css`-এ RTL নিয়মগুলো আছে, আর পৃষ্ঠার `dir` attribute-ই সাইডবার, pager আর পড়ার কলাম বদলায়।

## "Behind" মানে কী

প্রতিটি লোকালে সব পৃষ্ঠা আছে, কিন্তু সেগুলো আগের সংস্করণ থেকে অনূদিত। বর্তমান ইংরেজিতে প্রায় 430টি V কোড ব্লক আছে; প্রতিটি অনুবাদে প্রায় 166। পুরনো সংস্করণের বর্ণনা করা অনুবাদ এখনো কাজে লাগে, কিন্তু এর গদ্য পাশের কোডের সাথে অমিল হতে পারে।

আপডেট নিরাপদ করে দুইটি নিয়ম:

- **কখনো কোড অনুবাদ করবেন না।** V ব্লক ইংরেজি থেকে অপরিবর্তিত কপি হয়,
  তার fence (`v`, `v ignore`, `v no_run`) আর নিচের যেকোনো `output` fence সহ।
- **শুধু চারপাশের গদ্য অনুবাদ করুন।** শিরোনাম, অনুচ্ছেদ, টেবিল আর
  লিংকের টেক্সট - কোড নিজেই অর্থ বহন করে।

## একটি ভাষা বিল্ড করা

প্রতিটি ভাষা একই আকৃতির ডিরেক্টরি:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` বিল্ড চালায়: যে পৃষ্ঠা এতে নেই সেই ভাষার সাইটেও নেই। `tools/validate.vsh` যাচাই করে প্রতিটি অনুবাদ ইংরেজি সোর্সের তালিকাভুক্ত প্রতিটি পৃষ্ঠা তালিকাভুক্ত করে, আর যারা করে না তাদের রিপোর্ট করে।

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## একটি পৃষ্ঠা আপডেট করা

1. ইংরেজি পৃষ্ঠা আর বিদ্যমান অনুবাদ পাশাপাশি পড়ুন।
2. ইংরেজি থেকে প্রতিটি কোড ফেন্স হুবহু কপি করুন, `output` ফেন্সসহ।
3. তাদের চারপাশের গদ্য অনুবাদ করুন।
4. `v run tools/code_check.vsh translations/<code>/src` চালিয়ে প্রমাণ করুন কোড আর দেখানো আউটপুট এখনো মেলে।
5. `v run site` দিয়ে বিল্ড করে আপনার ভাষায় পৃষ্ঠাটি পড়ুন।

## অবদান

ওয়ার্কফ্লো আর নতুন লোকালে কীভাবে যোগ করবেন তা [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)-এ দেখুন।

# VPM

VPM হল V-এর প্যাকেজ রেজিস্ট্রি, আর এর সাথে কথা বলা টুলগুলো কম্পাইলারের সাথেই আসে। আর কিছু ইনস্টল করতে হয় না: `v install`, `v search`, `v update` আর বাকিগুলো `v`-এর সাবকমান্ড। একটি প্যাকেজ শুধু একটি module, তাই এটি ব্যবহার করা স্ট্যান্ডার্ড লাইব্রেরির module import করার মতোই দেখায়।

## মূল বিষয়

### ইনস্টল করা

```bash
v install PACKAGE
```

প্যাকেজটি VMODULES-এ ডাউনলোড হয় - গ্লোবাল module ফোল্ডারে। ঠিক কোথায় তা দেখতে `v env` চালান; Windows-এ এটি আপনার ইউজার প্রোফাইলের নিচে (`...\.vmodules`), আর `VMODULES` এনভায়রনমেন্ট ভেরিয়েবল সেটি ওভাররাইড করে।

ইনস্টলের পর module-টি নাম দিয়ে import করুন:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

সোর্সে কোনো পাথ দেখা যায় না। V module সার্চ পাথ দিয়ে নামটি রিজলভ করে: আগে প্রজেক্ট ফোল্ডার, তারপর `vlib`, তারপর VMODULES।

### খোঁজা

```bash
v search json
```

`v search` রেজিস্ট্রি জিজ্ঞাসা করে মেলা প্যাকেজগুলো প্রিন্ট করে। ক্যাটালগ নিয়মিত বদলায়, তাই মনে থাকা কোনো নাম বিশ্বাস না করে ইনস্টলের আগে খুঁজুন।

### যা ইনস্টল হয়েছে তা সামলানো

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

প্রজেক্টের ভিতরে চালালে `v update` আর `v remove` প্রজেক্টের `v.mod.lock`-ও আবার লেখে, ফলে লক ফাইল ইনস্টল করা কিছুর সাথে সামঞ্জস্যপূর্ণ থাকে।

### v.mod-এ ডিপেন্ডেন্সি

প্রজেক্ট যা দরকার তা `v.mod`-এ লিখে রাখে:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

সেখানে প্যাকেজ তালিকাভুক্ত থাকলে আর্গুমেন্ট ছাড়া `v install` সেগুলো সব ইনস্টল করে:

```bash
v install
```

একটি ডিপেন্ডেন্সি স্ট্রিং সংস্করণ বা রেঞ্জ হতে পারে, আর ম্যানিফেস্ট কী ইনস্টল করবে তার চেয়ে বেশি কিছু বলতে পারে:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM এমন একটি tagged release বেছে নেয় যা প্রতিটি চাহিদা মেটায়, আর সংঘর্ষ হলে পুরনো release-এ ব্যাকট্র্যাক করে। রুট ম্যানিফেস্টের `dependency_overrides` পুরো গ্রাফ জুড়ে একটি প্যাকেজের সংস্করণ জোর করে বসাতে পারে।

রিজলভ হওয়া commit `v.mod`-এর পাশে `v.mod.lock`-এ লেখা থাকে। প্রজেক্টের প্রতিটি চেকআউট একই ডিপেন্ডেন্সি সংস্করণে বিল্ড হবে চাইলে লক ফাইল commit করুন।

## আরও গভীরে

### লোকাল ইনস্টল

`v install --local` প্যাকেজটি VMODULES-এর বদলে প্রজেক্টের নিজের module ফোল্ডারে - যেখানে `v.mod` আছে সেখানে - রাখে:

```bash
v install --local PACKAGE
```

এটি প্রজেক্টকে স্বনির্ভর রাখে আর ডিপেন্ডেন্সিকে চেকআউটের অংশ করে। `--locked` ডিপেন্ডেন্সিকে `v.mod.lock` থেকে ভিন্নভাবে রিজলভ করতে অস্বীকার করে, যা সাধারণত CI চায়।

রেঞ্জ ব্যবহার করা প্রজেক্টে আপডেট আরও নিখুঁত: `v update -p PACKAGE --precise REF` প্রতিটি সীমাবদ্ধতা যাচাই করে একটি নির্দিষ্ট ref বেছে নেয়, আর `v update --latest` সর্বশেষ রিজলভযোগ্য stable release-এর জন্য সরাসরি চাহিদাগুলো caret রেঞ্জে প্রশস্ত করে। `v install --frozen` লক ফাইল ব্যবহার করে কিন্তু তা লেখে না। একটি সংস্করণ কেন বাছা হল তা দেখতে `v why PACKAGE` প্রতিটি প্যারেন্টের সীমাবদ্ধতা দেখায় আর `v mod graph` ডিপেন্ডেন্সির প্রান্তগুলো তাদের সংস্করণসহ প্রিন্ট করে।

### যে module নিয়ে কাজ করছেন তা লিংক করা

আপনি যে module সম্পাদনা করছেন সেটি ইনস্টল নয় - লিংক করা হয়। `v link` বর্তমান প্রজেক্টকে VMODULES-এ symlink করে, তার `v.mod`-এর `name` ফিল্ড ব্যবহার করে:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

এটিই একসাথে লাইব্রেরি আর ব্যবহারকারী দুটোই বানানোর ওয়ার্কফ্লো: লাইব্রেরি সম্পাদনা করুন, ব্যবহাকারী চালান, বদল সাথে সাথে দেখুন।

### এই module এখানে কেন?

দুটি কমান্ড আলাদা উৎস থেকে মিলতে মিলতে প্রশ্নের উত্তর দেয়:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` আসল `import` স্টেটমেন্ট পড়ে, তাই এটি বিল্ড ব্যাখ্যা করে।
`v why` `v.mod` ম্যানিফেস্ট পড়ে, নেটওয়ার্ক কখনো ছোঁয় না, আর
ঘোষিত ডিপেন্ডেন্সি ব্যাখ্যা করে - সেগুলোসহ যা আর কেউ import করে না।

### ভার্সন রেঞ্জ আর অন্য উৎস

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

রেঞ্জ এমন tag বেছে নেয় যা প্রতিটি চাহিদা মেটায়, দরকারে রিলিজ জুড়ে ব্যাকট্র্যাক করে। রিজলিউশন ব্যর্থ হলে ইনস্টল করা কিছু বদলানোর আগে চাহিদার চেইনগুলো প্রিন্ট করে।

### টুল চালানো

একটি প্যাকেজ লাইব্রেরির বদলে প্রোগ্রামও হতে পারে:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` নামটি import-এর মতোই রিজলভ করে, তাই একই খোঁজার নিয়ম প্রযোজ্য। এটি module সার্চ পাথ থেকে কোড বিল্ড ও রান করে - প্যাকেজ ইনস্টল করার সময় যে ভরসা করেন সেটিই।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| ইনস্টল না করা module import | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| VMODULES-এর ফাইল সরাসরি সম্পাদনা | পরের আপডেটে আপনার বদল হারিয়ে যায় আর ভার্সন কন্ট্রোলে থাকে না | একটি ফোল্ডারে ডেভেলপ করুন আর `v link` করুন |
| `v.mod`-এ ডিপেন্ডেন্সি তালিকাভুক্ত করতে ভোলা | অন্য মেশিন বিল্ড পুনরুৎপাদন করতে পারে না | `dependencies`-এ যোগ করুন আর `v.mod.lock` commit করুন |
| `v why` import পড়বে ভাবা | এটি শুধু `v.mod` ম্যানিফেস্ট পড়ে | `v mod why` ব্যবহার করুন |
| প্রজেক্টের ভিতরে `v update` চালিয়ে লক ডিফ উপেক্ষা | আপডেটের সাথে `v.mod.lock` বদলায় | লক বদলটি দেখে commit করুন |
| প্যাকেজ নাম খালি ধরে নেওয়া | রেজিস্ট্রি বদলায়; একটি নাম ইতিমধ্যে নেওয়া হতে পারে | আগে `v search` |

## রেফারেন্স

| কমান্ড | উদ্দেশ্য |
|---|---|
| `v install PACKAGE` | VMODULES-এ একটি প্যাকেজ ইনস্টল করে |
| `v install` | `v.mod`-এর সবকিছু ইনস্টল করে |
| `v install --local PACKAGE` | প্রজেক্ট ফোল্ডারে ইনস্টল করে |
| `v search TERM` | VPM-এ খোঁজে |
| `v list` | ইনস্টল করা প্যাকেজের তালিকা |
| `v outdated` | আপডেট আছে এমন প্যাকেজের তালিকা |
| `v show PACKAGE` | প্যাকেজের বিবরণ দেখায় |
| `v update [PACKAGE]` | একটি বা সব আপডেট করে |
| `v upgrade` | পুরনো সব module আপগ্রেড করে |
| `v remove [PACKAGE]` | একটি বা সব সরায় |
| `v link` / `v unlink` | VMODULES-এ বর্তমান প্রজেক্ট যোগ / সরায় |
| `v mod why MODULE` | module-এর import চেইন দেখায় |
| `v why` | `v.mod` ডিপেন্ডেন্সি গ্রাফ দেখায় |
| `v tool [NAME]` | টুল module তালিকাভুক্ত বা চালায় |
| `v env` | VMODULES, VROOT আর সম্পর্কিত পাথ প্রিন্ট করে |

## অনুশীলনী

1. আপনার আগ্রহের কোনো বিষয়ে `v search` চালান, একটি প্যাকেজ ইনস্টল করুন, আর
   একটি পরীক্ষামূলক প্রজেক্টে import করুন।
2. `v.mod`-এ একটি ডিপেন্ডেন্সি যোগ করুন, তারপর খালি `v install` চালিয়ে দেখুন
   `v.mod.lock` তৈরি হয় কি না।
3. একটি ছোট module বানান, VMODULES-এ `v link` করুন, দ্বিতীয় প্রজেক্ট থেকে
   ব্যবহার করুন, তারপর `v unlink` করে দেখুন import ফেল করে।

## পরবর্তী

[অধ্যায় 8: কালেকশন](ch08-collections.md)

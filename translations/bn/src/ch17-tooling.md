# অধ্যায় 17: টুলিং

`v` কমান্ড শুধু কম্পাইলার নয়, একটি টুলচেইন। এই অধ্যায়ে সেই কমান্ডগুলো যা আসলে ব্যবহার করবেন, প্রতিটি কী করে, আর কী প্রিন্ট করে।


## এই অধ্যায়ে

- [প্রতিদিনের কমান্ড](ch17-01-everyday-commands.md)
- [ডিবাগিং ও স্ক্রিপ্ট](ch17-02-debugging-and-scripts.md)
- [এক্সপ্রেশন ডাম্প করা](ch17-03-dumping-an-expression.md)
- [GPU শেডার](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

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
| স্ক্রিপ্টে রঙিন ডায়াগনস্টিক পার্স করা | ANSI escape টেক্সট দূষিত করে | `-nocolor`, বা গঠনের জন্য `-json-errors` |
| `v mcp install`-এ token লাগবে ভাবা | এন্ট্রি কম্পাইলারের নাম বলে, আর কিছু না | কনফিগার করার কিছু নেই |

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
| `v skills` | এই কম্পাইলার কোন এজেন্ট skill দেয়? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | V কোড এখনো কম্পাইল হয়? |
| `v -json-errors`, `v -agent-errors` | একটি টুল ডায়াগনস্টিকগুলো JSON হিসেবে পড়তে পারে? (এজেন্ট রূপটি JSON রূপকে imply করে) |
| `v -color`, `v -nocolor` | ডায়াগনস্টিক ANSI রঙ রাখবে? |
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

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)

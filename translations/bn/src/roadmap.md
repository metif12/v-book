# V রোডম্যাপ

এই বইয়ের মধ্য দিয়ে একটি পথ, প্রথম `println` থেকে শুরু করে এমন প্রোগ্রাম পর্যন্ত যা আপনি অন্য কারো সামনে রাখতে পারবেন। প্রতিটি ধাপে যে অধ্যায়ে সেটি শেখানো হয় তার নাম দেওয়া আছে, তাই রোডম্যাপ ও বই একসাথে পড়া যায়।

## একজন V ডেভেলপার কী তৈরি করে

V হল রক্ষণাবেক্ষণযোগ্য সফটওয়্যারের জন্য একটি স্ট্যাটিকালি টাইপড কম্পাইলড ভাষা, যার স্ট্যান্ডার্ড লাইব্রেরি একটি প্রোগ্রামের বেশিরভাগ প্রয়োজন মেটায়। এটি C-তে কম্পাইল হয়, তাই বাইনারিগুলো C-এর মতো দ্রুত এবং ইনস্টল করার মতো কোনো রানটাইম নেই। ডেভেলপাররা এটি ব্যবহার করে কমান্ড-লাইন টুল, ওয়েব সার্ভিস, ক্রস-প্ল্যাটফর্ম ইউটিলিটি এবং এমন সফটওয়্যারের জন্য যা C-এর সাথে কথা বলতে হয় — ড্রাইভার, কার্নেল, গ্রাফিক্স, এমবেডেড।

এই ভূমিকার বেশিরভাগ কাজ যেকোনো কম্পাইলড ভাষার মতোই: কোড লিখুন, স্ট্রাকচার সরল রাখুন, টেস্ট করুন, প্রোফাইল করুন, একটি বাইনারি শিপ করুন। V-তে যা বদলায় তা হল ইচ্ছা আর মেশিন কোডের মধ্যে কত কম জিনিস বসে আছে।

## পথটি

ধাপগুলো ক্রমে শেষ করুন। প্রতিটি ধাপ এমন কিছুতে শেষ হয় যা আপনি চালাতে পারবেন।


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch16-testing
  Ship a command-line tool | ch22-io-project
  Closures, map, filter and sort with a comparator | ch11-functional-features
```


## একটি ট্র্যাক বেছে নিন

উপরের ধাপগুলো প্রতিটি V প্রোগ্রামের জন্যই সাধারণ। এরপর কী তৈরি করবেন তা নির্ভর করে V দিয়ে আপনি কী করতে চান তার উপর, আর প্রতিটি ট্র্যাক বইয়ের আলাদা আলাদা অংশ ব্যবহার করে।

```tracks
Web and APIs | Services, APIs and data-backed apps
  Routes, JSON, templates, middleware, static files | ch20-veb-web-framework
  Store data in SQL with the ORM | ch21-orm
  A whole web application | ch23-final-project
  Deploy it | ch18-cross-compilation-and-deployment
CLI tools and automation | Small programs that do one job well
  The toolchain: v -check, v clean, v doctor | ch17-tooling
  Cross-compile and ship one binary | ch18-cross-compilation-and-deployment
  Generics and comptime | ch12-advanced-features
Systems and performance | Memory, C and speed
  Call C, and let C call you | ch15-c-interop
  GC modes, autofree and what a profile says | ch04-ownership-and-memory
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
Games and graphics | The real-time loop, from first window to 60 fps
  Build the loop, draw, collide and keep entities | ch24-game-development
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
  Call C, and let C call you | ch15-c-interop
Compilers and metaprogramming | Generics, comptime and correctness
  Generics | ch10-generics
  Comptime, reflection and the AST | ch12-advanced-features
  What the compiler checks, and what it cannot prove | ch13-formal-verification
  The toolchain: v -check, v clean, v doctor | ch17-tooling
```

## প্রজেক্ট, কঠিনতার ক্রমে

1. **একটি ওয়ার্ড কাউন্টার** — ফাইল ঢোকে, টেবিল বেরোয়। ধাপ ৩।
2. **veb আর SQLite দিয়ে একটি JSON API** — রাউট, পারসিসটেন্স, এরর হ্যান্ডলিং।
   ধাপ ৩।
3. **একটি স্ট্যাটিক সাইট জেনারেটর** — Markdown ঢোকে, HTML বেরোয়, চারপাশে একটি CLI। এই
   বইটিই তার একটি।
4. **একটি চ্যাট সার্ভার** — goroutine, channel, একটি পোর্ট।
5. **একটি বেঞ্চমার্ক হারনেস** — স্টপওয়াচ, `v -profile`, এবং এমন রিপোর্ট যা আপনি
   কাউকে দেখাতে চাইবেন। ধাপ ৪।

## সচরাচর জিজ্ঞাসা

**V কি প্রোডাকশনে ব্যবহৃত হয়?** V pre-1.0 এবং ভাষাটি স্থিতিশীল, তবে 1.0 ফ্রিজের আগে এখনো ব্রেকিং পরিবর্তন ঘটে, আর স্ট্যান্ডার্ড লাইব্রেরি ফ্রিজের পরেও ব্রেক না করে বাড়তে থাকে। কোনো সংস্করণের উপর নির্ভর করলে সেটি পিন করুন, এবং চেঞ্জলগ পড়ার জন্য প্রস্তুত থাকুন।

**V আসলে কীসে ভালো?** ছোট বাইনারিসহ দ্রুত প্রোগ্রাম, পাঠযোগ্য থাকা কোড, আর C কল করা। প্রজেক্টটি যদি কমান্ড-লাইন টুল, সার্ভিস, বা এমন যন্ত্রাংশ হয় যা একটি বিদ্যমান C লাইব্রেরির সাথে কথা বলতে হবে, সেখানেই V সবচেয়ে ভালো।

**আমি কি <জিনিস> এর জন্য V ব্যবহার করতে পারি?** V-তে লেখা veb অ্যাপ, টার্মিনাল UI, গ্রাফিক্স প্রোগ্রাম এবং অপারেটিং সিস্টেম কম্পোনেন্ট আছে। যা এখনো নেই তা হল একটি গভীর প্যাকেজ ইকোসিস্টেম: স্ট্যান্ডার্ড লাইব্রেরি অনেকটা কভার করে, আর VPM ছোট, তাই যা সাধারণত ইনস্টল করতেন সেই কোডের জন্য সময় বরাদ্দ রাখুন।

**এই বইটি পড়তে কত সময় লাগে?** V-এর ডকুমেন্টেশন এক সপ্তাহান্তে পড়ার জন্য ডিজাইন করা; এই বই আরও দূরে যায়, বেশি উদাহরণ আর তাদের পেছনের যুক্তিসহ। প্রতিটি অধ্যায় পড়ে চালাতে কয়েকটি সন্ধ্যা লাগবে, কয়েক ঘণ্টা নয়।

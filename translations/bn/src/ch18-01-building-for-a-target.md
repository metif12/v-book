# একটি টার্গেটের জন্য বিল্ড

ফ্ল্যাগ ছাড়া `v file.v` সোর্সের পাশে এক্সিকিউটেবল লেখে, আর `-o` বলে কোথায়:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` `build/` তৈরি করা অনুমান নয়: V আউটপুট পাথ তৈরি করে।

## টার্গেট বেছে নেওয়া

`-os` অপারেটিং সিস্টেম আর `-arch` CPU আর্কিটেকচার বেছে নেয়:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

নিরন্তর টেস্ট করা টার্গেটগুলো `windows`, `linux` আর `macos`। `v help
build-c` বাকিগুলো তালিকাভুক্ত করে - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` ইত্যাদি - কিন্তু তাদের সমর্থন সময়ের সাথে বদলায়, তাই আপনার নিজের `v`-এর help আউটপুটই কর্তৃপক্ষ।

V-এর নিজের রিলিজে নেটিভ Windows ARM64 বাইনারি থাকে, তাই কম্পাইলার সেই প্ল্যাটফর্মেও নেটিভভাবে চলে। একটি আর্কিটেকচারে ক্রস-কম্পাইল করা তবুও নিচের হোস্ট টুলচেইন নিয়মের অধীন।

আসলে কী ঘটে তা হোস্টের উপর নির্ভর করে। শুধু খাঁটি V ব্যবহার করা প্রোগ্রামের কোড *উৎপন্ন করতে* টার্গেট লাইব্রেরি লাগে না, কিন্তু শেষ লিংক তবুও টার্গেটের জন্য একটি C কম্পাইলার চালায়। ডিফল্ট কম্পাইলারসহ Windows হোস্টে Linux টার্গেট লিংকে থেমে যায়:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

বার্তাটিই নির্দেশনা। C উৎপন্ন করে টার্গেট চেনে এমন টুলচেইনে দিন:

```bash
v -os linux -o app.c main.v
```

মিলতে যাওয়া ক্রস কম্পাইলার ইনস্টল থাকা হোস্টে একই কমান্ড সরাসরি লিংক করতে পারে; `-cc` C কম্পাইলার বেছে নেয়, আর `VCROSS_COMPILER_NAME` এনভায়রনমেন্ট ভেরিয়েবল একটি সেশনের জন্য ডিফল্ট ক্রস কম্পাইলার ওভাররাইড করে (help Windows টার্গেটের জন্য `x86_64-w64-mingw32-gcc` আর Linux টার্গেটের জন্য `clang` উল্লেখ করে)।

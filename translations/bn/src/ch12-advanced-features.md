# অধ্যায় 12: অ্যাডভান্সড ফিচার

V-এর বেশিরভাগই সাধারণ কোড: মান, ফাংশন, কন্ট্রোল ফ্লো। এই অধ্যায় তার উপরের স্তর নিয়ে - ভাষার সেই অংশ যা প্রোগ্রাম এখনো কম্পাইল হওয়ার সময় চলে। Attribute কম্পাইলারকে ঘোষণা সম্পর্কে কিছু বলে, `$if` আর `$for` ঠিক করে প্রোগ্রামে কী থাকবে, আর অপারেটর ওভারলোডিং ও কম্পাইল-টাইম reflection একটি টাইপকে নিজেকে বর্ণনা করতে দেয়। ঠিকভাবে ব্যবহার করলে এরা পুনরাবৃত্তি দূর করে আর রান টাইমে কিছুই খরচ করে না।


## এই অধ্যায়ে

- [অ্যাট্রিবিউট](ch12-01-attributes.md)
- [কম্পাইল-টাইম শর্ত](ch12-02-compile-time-conditions.md)
- [কম্পাইল-টাইম লুপ](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| মান ফেরত দেওয়া ফাংশনে `@[if debug]` | কম্পাইল এরর: only functions that do NOT return values can have `@[if debug]` tags | প্যারামিটার দিয়ে ফেরত দিন, বা `$if` বডিতে সরান |
| `$for x in some_array` | বডি নিঃশব্দে কখনো চলে না - `$for` রান-টাইম লুপ নয় | অ্যারের জন্য সাধারণ `for` ব্যবহার করুন |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | লোকালে পড়ুন: `value := u.$(field.name)` |
| `>` বা `!=` সংজ্ঞায়িত করা | কম্পাইল এরর: they are auto generated from `==` and `<` | বদলে `==` আর `<` সংজ্ঞায়িত করুন |
| `unsafe`-এর বাইরে `@[unsafe]` ফাংশন কল | ওয়ার্নিং: must be called from an `unsafe` block | কলটি `unsafe { }`-এ মোড়ান |
| `$if sizeof(int) == 1` | কম্পাইল এরর: cannot evaluate the condition at compile time | রান-টাইম `if` ব্যবহার করুন, বা সমর্থিত `$if`-এ `$compile_error` |

## রেফারেন্স

### Attribute

| Attribute | প্রভাব |
|---|---|
| `@[deprecated]` | ঘোষণা যেখানে ব্যবহার হয় সেখানে ওয়ার্নিং |
| `@[deprecated: 'reason']` | একই, ওয়ার্নিংয়ে কারণসহ |
| `@[inline]` / `@[noinline]` | C কম্পাইলারকে ফাংশন inline করতে (বা না করতে) বলে |
| `@[unsafe]` | ফাংশন unsafe চিহ্নিত করে; `unsafe`-এর বাইরে কলারদের সতর্ক করা হয় |
| `@[if flag]` | `flag` সত্য হলে তবেই ঘোষণা কম্পাইল করে; ফাংশনকে কিছু ফেরত দিতে হবে না |
| `@[direct_array_access]` | ফাংশনে প্রোগ্রামারের অ্যারে ইনডেক্স বিশ্বাস করে, বাউন্ড চেক বাদ দেয় |
| `@[heap]` | struct সবসময় হিপে রাখে ([অধ্যায় 4](ch04-ownership-and-memory.md) দেখুন) |
| `@[packed]` | প্যাডিং ছাড়া struct ফিল্ড প্যাক করে ([অধ্যায় 4](ch04-ownership-and-memory.md) দেখুন) |

### কম্পাইল-টাইম রূপ

| রূপ | অর্থ |
|---|---|
| `$if cond { } $else { }` | শুধু মেলা শাখা কম্পাইল করে |
| `$if flag ? { }` | `-d flag`-এর উপর শাখা |
| `$if cond { a } $else { b }` | একই, এক্সপ্রেশন হিসেবে |
| `$for field in T.fields` | struct ফিল্ডের উপর খোলে |
| `$for e in T.values` | enum মানের উপর খোলে |
| `$for v in T.variants` | sum type ভ্যারিয়েন্টের উপর খোলে |
| `$for m in T.methods` | মেথডের উপর খোলে |
| `$for a in T.attributes` | ঘোষণার attribute-এর উপর খোলে |
| `$for part in 'a/b'.split('/')` | কম্পাইল-টাইম স্ট্রিং split-এর উপর খোলে |
| `$d('name', default)` | `-d name=value`-এর মান পড়ে |
| `$(field.name)` | reflected নাম দিয়ে ফিল্ড অ্যাক্সেস |
| `$method(args)` | reflected নাম দিয়ে মেথড কল |
| `$embed_file(path)` | কম্পাইল টাইমে ফাইল এক্সিকিউটেবলে এমবেড করে |
| `$compile_error('msg')` / `$compile_warn('msg')` | কম্পাইলেশন থামায় / সতর্ক করে |

### `$if` শর্ত

| শর্ত | সত্য যখন |
|---|---|
| `windows`, `linux`, `macos` | সেই OS-এর জন্য বিল্ড |
| `x64` | 64-বিট টার্গেটের বিল্ড |
| `debug` | `-g` দিয়ে বিল্ড |
| `test` | `v test` দিয়ে বিল্ড |
| `prealloc` | `-prealloc` দিয়ে বিল্ড |
| `autofree` | `-autofree` দিয়ে বিল্ড |
| `ownership` | `-ownership` দিয়ে বিল্ড |
| `gcboehm` | Boehm কালেক্টর ব্যবহার |
| `vgc` | V-এর নিজের কালেক্টর ব্যবহার |
| `myflag ?` | `-d myflag` দিয়ে বিল্ড |

### যে অপারেটর ওভারলোড করা যায়

| অপারেটর | মেথড রূপ | নোট |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | যৌগিক অ্যাসাইনমেন্ট তৈরি হয় |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` আর `!=` তৈরি করে |
| `[]` | `fn (a T) [] (i int) E` | ইনডেক্স পড়া |
| `[]=` | `fn (mut a T) []= (i int, v E)` | ইনডেক্স লেখা |

## অনুশীলনী

1. একটি ফাংশনের চারপাশে `@[deprecated: 'use area2']` র্যাপার লিখুন, কল করুন, আর ওয়ার্নিং পড়ুন।
2. `fn sum[T](values []T) T` লিখুন যা `$if T is int { ... } $else $if T is f64 { ... }` দিয়ে শুধু সংখ্যাসূচক `T`-এর জন্য কম্পাইল হয়।
3. `$for field in Config.fields` দিয়ে খালি স্ট্রিং প্রত্যাখ্যান করা `validate` মেথড যোগ করুন, আর একটি ফিল্ডে `@[json: 'name']` attribute দিন যা লুপ প্রিন্ট করে।

## পরবর্তী

[Chapter 13: Formal Verification and V](ch13-formal-verification.md)

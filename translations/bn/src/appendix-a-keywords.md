# অতিরিক্ত A: কীওয়ার্ড

এই ৪৮টি শব্দ V কম্পাইলার সংরক্ষিত রেখেছে - ভেরিয়েবল, ফাংশন বা টাইপের নাম হিসেবে ব্যবহার করতে পারবেন না। বাকি সব, `string` আর `map`-এর মতো শব্দসহ, সাধারণ আইডেন্টিফায়ার বা বিল্টইন টাইপের নাম।

| কীওয়ার্ড | অর্থ |
|---|---|
| `as` | Import alias: `import os as system` |
| `asm` | Inline assembly |
| `assert` | রান টাইমে শর্ত যাচাই |
| `atomic` | কনকারেন্ট অ্যাক্সেসের জন্য atomic ভেরিয়েবল ঘোষণা |
| `break` | লুপ বা `match` ছাড়া |
| `const` | কম্পাইল-টাইম কনস্ট্যান্ট |
| `continue` | পরের লুপ ইটারেশনে যাওয়া |
| `defer` | ফাংশন ফেরত এলে চলে |
| `dump` | এক্সপ্রেশন তার মানসহ প্রিন্ট (ডিবাগিং) |
| `else` | বিকল্প শাখা |
| `enum` | Enumeration ঘোষণা |
| `false` | বুলিয়ান মিথ্যা |
| `fn` | ফাংশন বা মেথড ঘোষণা |
| `for` | লুপ |
| `global` | `__global` ফিল্ড অংশ / global অ্যাক্সেস |
| `go` | নতুন goroutine-এ ফাংশন শুরু |
| `goto` | লেবেলে ঝাঁপ |
| `if` | শর্তাধীন |
| `import` | module ফাইলে নিয়ে আসা |
| `in` | সদস্যপদ পরীক্ষা |
| `interface` | Interface ঘোষণা |
| `is` | টাইপ পরীক্ষা: `x is Type` |
| `isreftype` | কম্পাইল-টাইম `$isreftype(...)` চেক |
| `likely` | শাখার ইশারা: সাধারণত সত্য |
| `lock` | লেখার জন্য `shared` অবজেক্ট লক |
| `match` | প্যাটার্ন ম্যাচিং |
| `module` | Module ঘোষণা |
| `mut` | পরিবর্তনের অনুমতি |
| `nil` | Null pointer |
| `none` | অনুপস্থিত option মান |
| `offsetof` | কম্পাইল-টাইম `__offsetof(Struct, field)` |
| `or` | option বা result ব্যর্থতা সামলানো |
| `pub` | module থেকে এক্সপোর্ট |
| `return` | ফাংশন ছাড়া, ঐচ্ছিকভাবে মানসহ |
| `rlock` | পড়ার জন্য `shared` অবজেক্ট লক |
| `select` | কয়েকটি channel অপারেশনের জন্য অপেক্ষা |
| `shared` | goroutine-দের মাঝে ভাগ করা ডেটা |
| `sizeof` | বাইটে টাইপের আকার |
| `spawn` | সমান্তরাল কাজ শুরু (পুরনো রূপ; `go` এখন চলতি) |
| `static` | Static ভেরিয়েবল - শুধু অনূদিত বা `unsafe` কোডে |
| `struct` | Struct ঘোষণা |
| `true` | বুলিয়ান সত্য |
| `type` | টাইপ ঘোষণা বা alias |
| `typeof` | `typeof(x)` - কম্পাইল টাইমে মানের টাইপ |
| `union` | Union ঘোষণা |
| `unlikely` | শাখার ইশারা: কদাচিৎ সত্য |
| `unsafe` | নিরাপত্তা চেক থেকে বেরোনো |
| `volatile` | মেমোরি যা হার্ডওয়্যার বা অন্য কোড বদলাতে পারে |

## জানার মতো গোষ্ঠী

- **মিউটেবিলিটি ও ভিজিবিলিটি:** `mut`, `pub`, `const`।
- **কন্ট্রোল ফ্লো:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`।
- **কনকারেন্সি:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`।
- **টাইপ:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`।
- **লো-লেভেল এস্কেপ হ্যাচ:** `unsafe`, `asm`, `volatile`, `static`, `global`।
- **কম্পাইল-টাইম:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`।

## কীওয়ার্ড নয়: `$` রূপ

Comptime গঠন `$` দিয়ে শুরু আর সংরক্ষিত শব্দ নয়: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`। এগুলো ডকুমেন্টেড আছে [অধ্যায় 17: অ্যাডভান্সড ফিচার](ch17-advanced-features.md)-এ।

## পরবর্তী

[অতিরিক্ত B: অপারেটর](appendix-b-operators.md)

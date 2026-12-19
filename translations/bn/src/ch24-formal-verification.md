# অধ্যায় 24: ফরমাল ভেরিফিকেশন এবং V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## রেফারেন্স

| আপনি চান | V যা দেয় |
|---|---|
| enum-এর সব মানের জন্য একটি বৈশিষ্ট্য | সম্পূর্ণ `match` |
| Null ক্র্যাশ নেই | `?T` |
| সামলানো এরর | `!T` |
| কম্পাইল-টাইম precondition | `$if` + `$compile_error` |
| রান-টাইম invariant | `assert` |
| স্ট্যাটিকভাবে যাচাই করা move | `-ownership` |
| টেস্টিংয়ের সময় পাওয়া রেস | `-race` |

## অনুশীলনী

1. তিনটি আকৃতির enum-এর উপর `match` লিখুন আর চতুর্থ ভ্যারিয়েন্ট যোগ করুন - কম্পাইলারের এরর পড়ুন।
2. এমন জেনেরিক ফাংশন লিখুন যার `$else` শাখা `$compile_error` কল করে, আর `bool` দিয়ে ইনস্ট্যান্টিয়েট করার চেষ্টা করুন।
3. সর্বোচ্চ মান হিসাব করা ফাংশনে `assert` যোগ করুন, আর ব্যাখ্যা করুন কোন ইনপুট তা ভাঙবে।

## পরবর্তী

[অতিরিক্ত A: কীওয়ার্ড](appendix-a-keywords.md)

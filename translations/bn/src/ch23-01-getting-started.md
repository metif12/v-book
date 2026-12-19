# Getting Started

- কয়েকটি SQL ডেটাবেসের জন্য এক সিনট্যাক্স - আজ SQLite, MySQL আর Postgres।
- V-তে লেখা query, কম্পাইলার যাচাই করে।
- Parameterised query, তাই ব্যবহারকারীর ইনপুট SQL ইনজেক্ট করতে পারে না।
- Typed struct হিসেবে ফলাফল - হাতে row parse করতে হয় না।

## সংযোগ

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` উদাহরণ আর টেস্টের জন্য আদর্শ: প্রোগ্রাম শেষ হলে ডেটাবেস মিলিয়ে যায়। আসল অ্যাপ্লিকেশন ফাইল ব্যবহার করে।

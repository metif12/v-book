# The Project

```
wordcount/
  v.mod
  main.v
```

এই আকারের টুলের জন্য এক ফাইলই যথেষ্ট। `main.v`-এ থাকবে গোনার লজিক, আর্গুমেন্ট পার্সার আর `fn main`; পরে তার পাশে একটি টেস্ট ফাইল বসবে।

## প্রজেক্ট সেটআপ

`v init` module ফাইল আর hello-world `main.v` তৈরি করে:

```bash
mkdir wordcount
cd wordcount
v init
```

এটি প্রজেক্টের নামসহ `v.mod` লেখে, আর একটি `main.v` যা `Hello World!` প্রিন্ট করে। এখান থেকে `main.v`-কে নিজের কোড দিয়ে বদলে `v run .` দিয়ে চালাব।

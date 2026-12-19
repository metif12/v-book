# Compile-time Loops

`$for` তার বডি প্রতিবার খোলে কম্পাইলারের জানা কোনো সোর্সের প্রতিটি আইটেমের জন্য। দৈনন্দিন দুই সোর্স হল কম্পাইল-টাইম স্ট্রিংয়ের সেগমেন্ট আর enum-এর মান:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

প্রতিটি ইটারেশন জেনারেট হওয়া কোড: `segment` নিজের স্কোপে স্ট্রিং লিটারাল, আর প্রতিটির জন্য `$if` আলাদাভাবে ঠিক হয়।

# Compile-time Loops

`$for` اپنے باڈی کو اس ذریعے کے ہر آئٹم کے لیے ایک ایک بار کھول دیتا ہے جو کمپائلر جانتا ہے۔ دو
روزمرہ ذرائع کمپائل ٹائم اسٹرنگ کے سیگمنٹس اور enum کی قدریں ہیں:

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

ہر تکرار پیدا شدہ کوڈ ہے: `segment` اپنے اسکوپ میں ایک اسٹرنگ لٹرل ہے، اور `$if` ہر ایک کے لیے الگ طے ہوتا ہے۔

# Compile-time Loops

`$for` अपने बॉडी को हर उस आइटम के लिए एक बार खोलता है जिसे कंपाइलर जानता है। दो
रोज़मर्रा के स्रोत हैं कंपाइल-टाइम स्ट्रिंग के सेगमेंट और enum की वैल्यूज़:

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

हर इटरेशन जनरेट किया कोड है: `segment` अपने स्कोप में एक स्ट्रिंग लिटरल है, और `$if`
हर एक के लिए अलग से तय होता है।

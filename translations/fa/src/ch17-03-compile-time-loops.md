# حلقه‌های compile-time

`$for` بدنه‌اش را به ازای هر آیتم منبعی که کامپایلر می‌داند یک بار باز می‌کند. دو منبع روزمره بخش‌های یک رشته زمان کامپایل و مقادیر یک enum هستند:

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

هر تکرار کد تولیدشده است: `segment` یک رشته ثابت در محدوده خودش است و `$if` برای هر کدام جداگانه تصمیم گرفته می‌شود.

# attributeها

یک ویژگی دستور کامپایلری است که به صورت `@[...]` مستقیماً پیش از یک اعلان نوشته می‌شود. فقط به همان اعلان اعمال می‌شود و چند تا با `;` ترکیب می‌شوند.

`@[deprecated]` یک آیتم را قدیمی علامت می‌زند. کامپایلر هر جا هنوز استفاده شود هشدار می‌دهد، و یک آرگومان دلیل را اضافه می‌کند:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

هشدارها پیام‌های زمان کامپایل روی stderr هستند - برنامه هنوز اجرا می‌شود.

`@[inline]` از کامپایلر C می‌خواهد تابع کوچکی را در محل‌های فراخوانی‌اش بچسباند، که هزینه فراخوانی را به بهای باینری بزرگ‌تر حذف می‌کند:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` تابعی را به عنوان تابعی که کارهای خطرناک می‌کند علامت می‌زند. به فراخوان‌ها هشدار داده می‌شود مگر آن را داخل بلوک `unsafe` صدا بزنند:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## ویژگی‌هایی که به ساخت وابسته‌اند

`@[if condition]` یک اعلان را فقط وقتی شرط برقرار باشد کامپایل می‌کند، که روش وجود یک تابع کمکی فقط-دیباگ در ساخت دیباگ و ناپدید شدنش در ساخت انتشار است:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

فقط توابعی که چیزی برنمی‌گردانند می‌توانند `@[if]` داشته باشند، چون فراخوان نمی‌تواند از مقداری که ممکن است وجود نداشته باشد استفاده کند.


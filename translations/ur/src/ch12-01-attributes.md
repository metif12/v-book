# ایٹریبیوٹس

ایٹریبیوٹ کمپائلر کی ہدایت ہے جو اعلان سے فوراً پہلے `@[...]` میں لکھی جاتی ہے۔ یہ
صرف اسی اعلان پر لاگو ہوتی ہے، اور کئی کو `;` سے ملایا جا سکتا ہے۔

`@[deprecated]` کسی چیز کو پرانا نشان زد کرتا ہے۔ کمپائلر جہاں بھی یہ اب بھی استعمال ہو وارننگ دیتا ہے،
اور دلیل وجہ بھی شامل کر دیتی ہے:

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

وارننگز stderr پر کمپائل ٹائم پیغامات ہیں - پروگرام پھر بھی چلتا ہے۔

`@[inline]` C کمپائلر سے کہتا ہے کہ چھوٹے فنکشن کو اس کی کال سائٹس پر پیسٹ کر دے،
جس سے کال کا اوور ہیڈ ختم ہو جاتا ہے مگر بائنری بڑی ہو جاتی ہے:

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

`@[unsafe]` فنکشن کو خطرناک کام کرنے والا نشان زد کرتا ہے۔ کالرز کو وارننگ دی جاتی ہے
جب تک وہ اسے `unsafe` بلاک کے اندر نہ بلائیں:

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
## بلڈ پر منحصر ایٹریبیوٹس

`@[if condition]` اعلان صرف اسی وقت کمپائل کرتا ہے جب شرط پوری ہو، اسی طرح
صرف ڈیبگ بلڈ میں موجود مددگار ریلیز بلڈز میں غائب ہو جاتا ہے:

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

صرف وہ فنکشن `@[if]` اٹھا سکتے ہیں جو کچھ واپس نہ کریں، کیونکہ کالر ایسی قدر استعمال نہیں کر سکتا جو شاید موجود ہی نہ ہو۔


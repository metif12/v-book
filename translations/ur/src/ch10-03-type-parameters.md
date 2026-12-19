# Type Parameters

V میں constraint نحو نہیں ہے: `fn sum[T: int]` نحوی خرابی ہے۔ اس کے بجائے `T`
وہ سب کر سکتا ہے جو ان ٹائپس کو معاونت حاصل ہو جن کے ساتھ آپ اسے instantiate کرتے ہیں:

- آپریٹرز: `>`، `int`، `f64` اور `string` کے لیے چلتا ہے، اس لیے `max[T]` ان کے لیے
  چلتا ہے۔ `>` کے بغیر struct instantiation پر ناکام ہوتا ہے۔
- میتھڈز: جنرک فنکشن `T` پر کوئی میتھڈ بلا سکتا ہے اگر ہر وہ ٹائپ جس کے ساتھ اسے
  بلایا جائے وہ رکھتی ہو:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- کنورژنز اور ریفلیکشن: `T(0)` کسی لٹرل کو کنورٹ کرتا ہے (عددی ٹائپس کے لیے)،
  اور `T.name` کمپائل ٹائم پر ٹائپ کا نام ہے:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- کمپائل ٹائم شاخیں: `$if T is int` ہر instantiation کے لیے حل ہوتا ہے:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

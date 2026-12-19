# Type Parameters

V में कोई कंस्ट्रेंट सिंटैक्स नहीं है: `fn sum[T: int]` सिंटैक्स एरर है। इसके बजाय, `T`
वह सब कर सकता है जो टाइप्स उसके साथ इंस्टैंशिएट करते समय सपोर्ट करते हैं:

- ऑपरेटर्स: `>` `int`, `f64` और `string` के लिए चलता है, इसलिए `max[T]` उनके
  लिए चलता है। `>` के बिना struct इंस्टैंशिएशन पर फ़ेल होता है।
- मेथड्स: जेनरिक फ़ंक्शन `T` पर कोई मेथड कॉल कर सकता है अगर वह हर टाइप जिसके साथ
  इसे कॉल किया जाता है, वह मेथड रखता हो:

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

- कन्वर्ज़न और रिफ़्लेक्शन: `T(0)` किसी लिटरल को कन्वर्ट करता है (संख्यात्मक टाइप्स के
  लिए), और `T.name` कंपाइल टाइम पर टाइप का नाम है:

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

- कंपाइल-टाइम ब्रांचें: `$if T is int` हर इंस्टैंशिएशन के लिए हल होता है:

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

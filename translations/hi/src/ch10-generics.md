# अध्याय 10: जेनरिक्स

जेनरिक्स आपको ऐसा कोड लिखने देते हैं जो किसी भी टाइप के साथ काम करे। एक टाइप पैरामीटर -
`[T]` में `T` - उस ठोस टाइप की जगह खड़ा होता है जिसे कॉलर चुनता है, इसलिए एक `Stack`
परिभाषा `Stack[int]`, `Stack[string]` और हर दूसरे एलिमेंट टाइप की सेवा करती है,
स्टैटिक टाइपिंग छोड़े बिना।

V जेनरिक्स को कंपाइल टाइम पर हल करता है। आपके इस्तेमाल किए हर टाइप के लिए कंपाइलर
कोड का एक ठोस संस्करण बनाता है - जो प्रोग्राम `max[int]` और `max[f64]` कॉल करता है,
उसके C आउटपुट में दो अलग फ़ंक्शन होते हैं, हर टाइप के लिए एक।

## मूल बातें

जेनरिक फ़ंक्शन अपने टाइप पैरामीटर्स वर्ग कोष्ठकों में घोषित करता है:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` आर्ग्युमेंट्स से अनुमानित होता है, इसलिए `max(3, 7)` `max[int]` है। आप टाइप
स्पष्ट रूप से भी लिख सकते हैं: `max[int](3, 7)`।

## जेनरिक structs

Struct भी टाइप पैरामीटर्स रख सकता है, और मेथड्स उन्हें दोहराते हैं:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

एलिमेंट टाइप बनाने की जगह लिखना पड़ता है: `Stack{}` `T` को कुछ नहीं से अनुमान नहीं
कर सकता।

Struct के कई पैरामीटर हो सकते हैं, और मेथड उन सबको देखता है:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## टाइप पैरामीटर क्या कर सकता है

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

## गहराई में जाना

**अनुमान आर्ग्युमेंट्स से चलता है, बाईं तरफ़ से नहीं।** `Stack{}` फ़ेल होता है
"could not infer generic type `T` in generic struct `Stack[T]`" के साथ; लिखें
`Stack[int]{}`।

**जेनरिक फ़ंक्शन जुड़ते हैं।** एक फ़ंक्शन दूसरा फ़ंक्शन ले सकता है, और टाइप
पैरामीटर उसमें से गुज़रते हैं:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**जेनरिक मैप हेल्पर्स को दो पैरामीटर चाहिए।** की और वैल्यू टाइप स्वतंत्र हैं:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**मेथड्स अपना पैरामीटर जोड़ सकते हैं।** रिसीवर का `T` और मेथड का
`U` अलग हैं:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**जेनरिक structs options रख सकते हैं**, जिससे कोई कंटेनर खाली स्लॉट व्यक्त करता है:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**दूसरे जेनरिक रूप भी हैं**: इंटरफ़ेसेस (`interface Speaker[T]`), sum type
एलियास (`type Value[T] = Foo | Bar`), और सादे एलियास (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**जेनरिक struct पर रिफ़्लेक्शन** कंपाइल टाइम पर उपलब्ध है:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `Stack{}` | कंपाइल एरर: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | सिंटैक्स एरर: unexpected token `:` | V में कंस्ट्रेंट्स नहीं हैं; जो ऑपरेशन चाहिए वे इस्तेमाल करें |
| struct `T` पर `a > b` | इंस्टैंशिएशन पर कंपाइल एरर | टाइप को वह ऑपरेशन दें, या दूसरा टाइप इस्तेमाल करें |
| बिना `hello()` वाले `T` पर `x.hello()` कॉल करना | इंस्टैंशिएशन पर कंपाइल एरर | सिर्फ़ वे टाइप्स दें जो इसे इम्प्लीमेंट करते हैं |
| struct लिटरल पर टाइप भूल जाना | अनुमान एरर | `Stack[int]{}` लिखें |

## रेफरेंस

| रूप | अर्थ |
|---|---|
| `fn f[T](x T) T` | एक जेनरिक फ़ंक्शन |
| `f[int](x)` | स्पष्ट इंस्टैंशिएशन |
| `struct S[T] { }` | एक जेनरिक struct |
| `S[int]{}` | इसे इंस्टैंशिएट करें |
| `fn (s S[T]) m() T` | जेनरिक struct पर मेथड |
| `fn (s S[T]) m[U](...)` | अपना पैरामीटर रखने वाला मेथड |
| `interface I[T] { }` | एक जेनरिक इंटरफ़ेस |
| `type L[T] = []T` | एक जेनरिक एलियास |
| `T(0)`, `sizeof(T)`, `T.name` | जेनरिक कोड के अंदर ऑपरेशन |
| `$if T is int { }` | कंपाइल-टाइम टाइप ब्रांच |
| `$for field in T.fields { }` | कंपाइल-टाइम फ़ील्ड रिफ़्लेक्शन |

## एक्सरसाइज़

1. `min[T]` लिखें और उसे `int`, `f64` और `string` वैल्यूज़ के साथ कॉल करें।
2. `push` और `pop() ?T` वाला जेनरिक `Queue[T]` लिखें, और उसे तब तक खाली करें जब तक वह
   `none` न लौटाए।
3. `==` का उपयोग करके `contains[T](items []T, x T) bool` लिखें। इसे किन टाइप्स के साथ
   कॉल किया जा सकता है, और क्यों?

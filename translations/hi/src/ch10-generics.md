# अध्याय 10: जेनरिक्स

जेनरिक्स आपको ऐसा कोड लिखने देते हैं जो किसी भी टाइप के साथ काम करे। एक टाइप पैरामीटर -
`[T]` में `T` - उस ठोस टाइप की जगह खड़ा होता है जिसे कॉलर चुनता है, इसलिए एक `Stack`
परिभाषा `Stack[int]`, `Stack[string]` और हर दूसरे एलिमेंट टाइप की सेवा करती है,
स्टैटिक टाइपिंग छोड़े बिना।

V जेनरिक्स को कंपाइल टाइम पर हल करता है। आपके इस्तेमाल किए हर टाइप के लिए कंपाइलर
कोड का एक ठोस संस्करण बनाता है - जो प्रोग्राम `max[int]` और `max[f64]` कॉल करता है,
उसके C आउटपुट में दो अलग फ़ंक्शन होते हैं, हर टाइप के लिए एक।

## इस अध्याय में

- [जेनेरिक फ़ंक्शन](ch10-01-generic-functions.md)
- [जेनेरिक struct](ch10-02-generic-structs.md)
- [टाइप पैरामीटर](ch10-03-type-parameters.md)
- [जेनरिक्स और कंपाइल-टाइम](ch10-04-by-example-generics-and-comptime.md)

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

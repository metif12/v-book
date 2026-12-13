# Enum'lar

Bir enum, sabit bir adlandırılmış değerler kümesine sahip bir tiptir. Bir sabitler
kümesini derleyicinin denetleyebileceği bir tipe dönüştürür, böylece `Color` alan
bir fonksiyona bir haftanın günü verilemez. Her varyantın arka planda bir tamsayı
değeri vardır, bu da enum'ları ucuz, hash'lenebilir ve dönüştürmesi kolay yapar.

## Bir enum bildirme

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Bir `match` dalının içinde `.up`, `Direction.up` anlamına gelir - tip, eşleştirilen
değerden zaten bilinir. Kısa yol, hedef tip bilindiğinde atamalarda da çalışır
(`steps = .left`).

## Değerler ve dönüşüm

Varsayılan olarak ilk varyant `0`'dır ve sonraki her biri bir fazladır, yani bir
enum `int`'e dönüşür:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Açık bir değerden sonra numaralandırma ondan devam eder:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` `0`'dır (`-1`'den bir sonra) ve `d` `11`'dir (`10`'dan bir sonra).

`E.from(n)` ters yöne gider ve bir result döndürür, çünkü her tamsayı bir varyant
değildir:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from`, aralık dışı bir sayı için `invalid value` ile başarısız olur.

## `str()` ve özel adlar

`str()` varyantın tanımlayıcısını bir string olarak döndürür ve `println` onu
kullanır:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Kendi `str()` metodunuzu tanımlamak varsayılanı değiştirir:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Temel tamsayı tipleri

Varsayılan olarak temel tip `int`'tir. `as` daha dar bir tane seçer, bu da değerin
boyutunu küçültür:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Bayrak enum'ları

`@[flag]` varyantları bit bayrakları yapar - değerler `1`, `2`, `4`, ... - böylece
`|` ile birleşir ve `&` ya da `.has()` ile test edilir:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

Bayraklar tek bir tamsayı olarak dolaşan seçenek kümeleri için idealdir.

## Map anahtarı olarak enum'lar

Enum'lar hash'lenebilirdir, yani map anahtarı olarak iyi çalışır - bir durumlar
tablosu ya da seçenek başına bir etiket:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Derinlemesine

### Değerler benzersiz olmalıdır

Aynı değere sahip iki varyant bir derleme hatasıdır:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Derleyici, tekrarlar kasıtlı olduğunda - örneğin aynı durumun takma adları -
`@[_allow_multiple_values]` önerir, ama onu idareli kullanın, çünkü `str()` ve
`from()` tekrarlardan yalnızca birini adlandırabilir.

### Yalnızca eşitlik tanımlıdır

`==` ve `!=` enum'larda çalışır; sıralama çalışmaz:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Karşılaştırma ya da aritmetik yapmanız gerektiğinde `int()` ile dönüştürün.

### Bir tamsayıyı enum'a dönüştürmek güvensizdir

`E.from(n)` denetlenir; ham bir dönüşüm denetlenmez ve V bunu söylemenizi ister:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Enum match'leri kapsayıcılık için denetlenmez

Bir toplam tip üzerindeki match'ten farklı olarak, bir enum üzerindeki match her
varyantı kapsamak zorunda değildir. Değer hiçbir dala uymazsa sonuç tanımsızdır -
çoğu zaman sıfır değeri, bazen daha kötüsü. Her zaman her varyantı kapsayın ya da
`else` ekleyin.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Aynı değere sahip iki varyant | `` enum value `1` already exists `` | Her birine benzersiz bir değer verin ya da `@[_allow_multiple_values]` ile izin verin |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` karşılaştırın |
| `unsafe` olmadan `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` kullanın |
| Enum üzerinde kapsayıcı olmayan bir `match` | Derlenir; eşleşmeyen değerler tanımsız bir sonuç üretir | Her varyantı listeleyin ya da `else` ekleyin |
| `str()`'nin özel bir etiket döndürmesini beklemek | Geçersiz kılmadıkça tanımlayıcıyı döndürür | `fn (e E) str() string` tanımlayın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `enum E { a b c }` | `0`, `1`, `2` değerli varyantlar |
| `enum E { a = 10 b }` | Açık ve devam eden değerler |
| `enum E as u8` | Daha dar temel tamsayı tipi |
| `@[flag] enum E` | Bit bayrakları: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Nitelendirilmiş / kısa varyant |
| `int(e)` | Temel tamsayı |
| `e.str()` | Varyant adı ya da sizin geçersiz kılmanız |
| `E.from(n)` | Bir tamsayıdan `!E` |
| `unsafe { E(n) }` | Bir tamsayıdan denetlenmeyen dönüşüm |

## Alıştırmalar

1. Bir trafik lambasını, kırmızı, yeşil, sarıyı döndüren `next()` metotlu bir enum olarak modelleyin.
2. Haftanın günleri için `is_weekend() bool` metotlu bir enum yazın.
3. İzinler için `read`, `write`, `exec` değerli bir `@[flag]` enum'ı verin; ikisini birleştirin ve her birini `has()` ile test edin.

## Sonraki

[Toplam Tipler](ch06-02-sum-types.md)

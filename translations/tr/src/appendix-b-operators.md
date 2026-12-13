# Ek B: Operatörler

V, bir C ailesi dilden beklediğiniz operatör kümesine sahiptir, ama kendi birkaç kuralıyla: işlemler tipleri örtük olarak dönüştürmez ve `&&`/`||` kısa devre yapar.

## Aritmetik

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operatör | Anlamı |
|---|---|
| `+` | Toplama (string birleştirme de) |
| `-` | Çıkarma |
| `*` | Çarpma |
| `/` | Bölme - tamsayılar için keser |
| `%` | Kalan (mod) |
| `**` | Kuvvet (0.5.x'te yeni) |

İşlenenler aynı tipi paylaşmalıdır: `1 + 2.0` derlenmez. Açıkça dönüştürün (`f64(1) + 2.0`).

## String'ler

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` string'leri birleştirir; `+=` ekler. String tekrar operatörü yoktur.

## Karşılaştırma

| Operatör | Anlamı |
|---|---|
| `==` | Eşit |
| `!=` | Eşit değil |
| `<` | Küçüktür |
| `>` | Büyüktür |
| `<=` | Küçük ya da eşit |
| `>=` | Büyük ya da eşit |

Karşılaştırmalar `bool` döndürür ve aynı tipte karşılaştırılabilir işlenenler gerektirir.

## Mantıksal

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operatör | Anlamı |
|---|---|
| `&&` | Mantıksal AND |
| `\|\|` | Mantıksal OR |
| `!` | Mantıksal NOT |

`boom()` asla çalışmaz: sol işlenen sonuca zaten karar vermiştir. Kısa devre budur.

## Bit düzeyinde

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operatör | Anlamı |
|---|---|
| `&` | Bit düzeyinde AND |
| `\|` | Bit düzeyinde OR |
| `^` | Bit düzeyinde XOR |
| `~` | Bit düzeyinde NOT |
| `<<` | Sola kaydırma |
| `>>` | Sağa kaydırma |

Bunlar tamsayı tiplerinde çalışır.

## Atama

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operatör | Anlamı |
|---|---|
| `=` | Var olan bir değişkene ata |
| `:=` | Bildir ve başlat |
| `+=` `-=` `*=` `/=` `%=` | Aritmetik yap ve ata |
| `&=` `\|=` `^=` `<<=` `>>=` | Bit düzeyinde işlem yap ve ata |

## Artırma ve azaltma

`++` ve `--` ifade değil, deyimdir:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Üyelik ve aralık

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operatör | Anlamı |
|---|---|
| `in` | Bir dizi ya da map'te üyelik |
| `is` | Tip testi (interface'ler ve toplam tipler) |
| `..` | Aralık, üst sınır hariç |

## Pratikte öncelik

Şüphede kalırsanız parantez ekleyin. Bu ifadeler V'nin onları gerçekte nasıl grupladığını gösterir - yazdırılan değerler yanıttır:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Operatör olmayanlar

V'de üçlü `? :` yoktur - yerine bir `if` ifadesi kullanın:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (adres) ve `*` (başvuru çözme) [Referanslar](ch04-04-references.md) içinde ele alınır.

## Sonraki

[Ek C: V Sözdizimi Başvurusu](appendix-c-syntax-reference.md)

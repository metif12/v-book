# Referanslar

Bir referans - `&T` olarak yazılır - başka bir değeri işaret eden bir değerdir. İki
günlük kullanımı vardır: büyük veriyi kopyalamaktan kaçınmak ve bir fonksiyonun
çağıranın değerini değiştirmesine izin vermek.

## Adresler ve başvuru çözme

`&x`, `x`'in adresidir; `*p`, `p` adresindeki değeri okur:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` bir `&int`'tir ve `q` bir `&Point`'tur. Tip, diğer tarafta ne olduğunu söyler.

## Parametre olarak referanslar

Bir pointer parametresi büyük bir struct'ı kopyalamaktan kaçınır. Arkasındaki
değeri değiştirmek için hem parametre hem de argüman `mut` olarak işaretlenmelidir:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

Olağan biçim, çağrı yerinde `&` yazmadan aynı fikirdir: `mut` bir struct parametresi
zaten referansla geçirilir:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` yalnızca diziler, interface'ler, map'ler, pointer'lar, struct'lar ve bunların
takma adları için izinlidir. Bir sayı değiştirilebilir olarak geçirilemez - yeni
değeri döndürün:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## Diziler zaten referans benzeridir

Bir dizi değişkeni, tamponunu işaret eden bir başlık tutar, bu yüzden `mut` dizi
parametresi alan bir fonksiyon çağıranın öğelerini değiştirir:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Pointer alıcılı metotlar

Metotlar bir alıcısı olan fonksiyonlardır; alıcıdaki `mut` aynı şekilde çalışır
(bkz. [Struct'lar](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Ömürler: bir referans değerinden uzun yaşamamalıdır

Bir referans yalnızca işaret ettiği değer yaşadığı sürece geçerlidir. Yerel bir
değişkenin adresini döndürmek bir hatadır - çağıran okuduğunda çerçeve gitmiştir:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V'de Rust tarzı ömür anotasyonları yoktur; derleme zamanında kontrol edebildiğini
eder, gerisi sizin sorumluluğunuzdur.

## Derinlemesine

- Yerelin adresi bir yığın adresidir. `&x` güvenli kodda izinlidir, ama onu
  değişkenin ömrünün ötesinde saklamak güvenli değildir.
- Pointer aritmetiği (`p + 1`) yalnızca `unsafe` içinde kullanılabilir - bkz.
  [Bölüm 12: Gelişmiş Özellikler](ch12-advanced-features.md).
- C birlikte çalışma sınırın ötesine ham pointer'lar (`voidptr`) geçirir; onları
  canlı tutmanın kuralları [C Birlikte Çalışma](ch15-c-interop.md) içinde.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `fn f(mut x int)` | Derleme hatası: değiştirilebilir argümanlar yalnızca diziler, interface'ler, map'ler, pointer'lar, struct'lar ya da takma adları için izinlidir | Yeni değeri döndürün |
| `fn bump(mut c Counter)` için `bump(c)` | Derleme hatası: argüman değiştirilebilir değil | `bump(mut c)` çağırın |
| Eskimiş bir pointer üzerinden okumak | Tanımsız davranış | Sahibini canlı tutun |
| `&`'nin kopyalayacağını beklemek | İşaret eder; klonlamaz | Kopya için `.clone()` kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `&x` | `x`'in adresi |
| `p := &T{}` | Yeni bir struct değerine pointer |
| `*p` | `p`'nin işaret ettiği değer |
| `p.field` | Pointer üzerinden alan erişimi (otomatik başvuru çözme) |
| `fn f(x &T)` | Pointer üzerinden okuma |
| `fn f(mut x &T)` + `f(mut &x)` | Pointer üzerinden değiştirme |
| `fn f(mut x T)` + `f(mut x)` | Bir struct argümanını değiştirmenin olağan yolu |

## Alıştırmalar

1. `fn swap(mut a int, mut b int)` yazın - sonra neden derlenmediğini açıklayın ve yerine `swap(a int, b int) (int, int)` yazın.
2. `inc()` ve `reset()` metotlarıyla bir `Counter` struct'ı oluşturun ve ikisini de çağırın.
3. `&Point` için `println(*q)`'nun ne yazdıracağını tahmin edin - sonra kontrol edin.

## Sonraki

[Memory Internals](ch04-05-memory-internals.md)

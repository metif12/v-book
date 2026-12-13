# Merhaba, Dünya!

Her kitabın başladığı ilk program:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

`hello.v` olarak kaydedin, sonra çalıştırın:

```bash
v run hello.v
```

## Program neyden oluşur

- `fn main()` - giriş noktası. Her çalıştırılabilir dosyanın tam olarak bir `main`
  fonksiyonu vardır; V oradan başlar ve fonksiyon dönünce durur.
- `println(...)` - argümanını ve bir satır sonu yazdıran yerleşik fonksiyon.
- `'Hello, World!'` - bir string sabiti. V string'leri tek tırnak içinde yazılır.

## Farklı şekillerde çalıştırma

| Komut | Ne yapar |
|---|---|
| `v run hello.v` | Bellekte derler ve hemen çalıştırır |
| `v hello.v` | `hello.exe` (Windows) ya da `hello` derler |
| `v -o hello.exe hello.v` | Seçilen bir adla derler |
| `v -o hello.c hello.v` | C'de durur, üretilen kaynağı yazar |

Sonuncuyu bir kez görmeye değer: V, C üzerinden derler. `hello.v` C olur
ve C derleyicisi çalıştırılabilir dosyayı üretir. V'nin derlemesinin hızlı olması ve
yine de küçük bir yerel ikili dosya üretmesinin nedeni budur.

## stderr'e yazdırma

`println` standart çıktıya yazar; `eprintln` standart hataya yazar,
tanılama çıktılarının yeri orasıdır:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

İki satır da bir terminalde görünür, ama bir kabuk bunları ayrı ayrı yönlendirebilir
(`program > out.txt 2> err.txt`).

## Yorumlar

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Küçük bir varyasyon

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` herhangi bir ifadeyi bir string'e enterpole eder.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `fn main()` eksik | Bağlayıcının giriş noktası yoktur | Ekleyin |
| `fn` olmadan `main()` yazmak | Ayrıştırma hatası | `fn main() { ... }` |
| Dengesiz parantezler | Satırı işaret eden ayrıştırma hatası | `(` ve `)` sayın |
| Başka bir klasörden `v run` çalıştırmak | Dosya bulunamaz | Yolu verin ya da önce `cd` yapın |

## Alıştırmalar

1. Selamlamayı değiştirin ve `v run` ile çalıştırın.
2. `v` ile derleyin ve oluşan çalıştırılabilir dosyayı çalıştırın.
3. stdout'a adınızı ve stderr'e bir uyarı yazdıran bir program yazın.

## Sonraki

[Merhaba, V!](ch01-03-hello-v.md)

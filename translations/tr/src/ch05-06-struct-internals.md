# Struct Internals

## Yazdırma ve karşılaştırma

`println` bir struct'ı alan alan yazdırır ve aynı tipteki iki struct `==` ile
karşılaştırılır:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()` metodu olan bir struct onun üzerinden yazdırılır - bkz.
[Metotlar](ch05-02-methods.md).

## Derinlemesine

### Bir struct ataması alanları kopyalar, arkalarındaki veriyi değil

Struct'lar değer tipleridir: `b := a` her alanı kopyalar. Skaler alanlar için bu
tam bir kopyadır, ama dizi, map ve string alanları paylaşılan veriyi işaret eden
başlıklardır, bu yüzden kopya aynı tamponu takma adla gösterir:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` `1` kalır, ama `h.items` de değişir. Kopya bağımsız olması gerektiğinde
dizi alanını klonlayın: `h2.items = h.items.clone()`.

### Yerleşim ve nitelikler

Struct alanları hizalama için dolgulanır; bu genellikle istediğiniz şeydir ve
bazen struct C'ye geçtiğinde kaçınmanız gereken şeydir:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` dolguyu kaldırır (burada `8` yerine `5` bayt). Yerleşimin sözleşmenin
parçası olduğu ikili biçimler ve C birlikte çalışma için kullanın.

Tek baytlık bir alan `u8` olarak yazılır: `byte` güncel V'de bir tip değildir, bu
yüzden `b byte` bilinmeyen tip hatasıyla başarısız olur.

Bir alan adı `type` gibi bir anahtar sözcük olabilir - alan konumunda kabul edilir:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

Bir struct üzerindeki `@[noinit]` modülünün dışından gelen her sabiti engeller,
yani bir değer elde etmenin tek yolu bir fabrika fonksiyonudur. Bir kütüphanenin
kuruluş sırasında bir değişmezi zorunlu kılma biçimidir:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `x int` bildirilmiş bir alanda `p.x = 5` | `` field `x` of struct `Point` is immutable `` | Alanı `mut:` altında ve değişkeni `mut` bildirin |
| `@[required]` işaretli bir alanı atlamak | `` field `Request.id` must be initialized `` | Sabitte ayarlayın |
| Alanlar yeniden sıralandıktan sonra konumsal sabit | Değerler yanlış alanlara düşer ya da tip hatası | Adlandırılmış alanlar kullanın |
| Bir struct kopyasının dizileri derin kopyalamasını beklemek | İki kopya da dizi tamponunu paylaşır | Alanı açıkça klonlayın |
| `@[params]` fonksiyonunu alansız çağırmak | Yalnızca `@[params]` ile çalışır; aksi halde `` expected 1 argument, but got 0 `` | Niteliği ekleyin ya da bir alan geçin |
| `@[packed]`'i bedava sanmak | Yerleşim tam olarak alan boyutlarıdır, hizalama dolgusu yoktur | Yalnızca yerleşime duyarlı veri için kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `T{field: value}` | Adlandırılmış sabit |
| `T{value1, value2}` | Konumsal sabit, bildirim sırası |
| `T{}` | Her alan varsayılanına ya da sıfır değerine ayarlı |
| `&T{...}` | Bir struct değerine referans; ifadenin tipi `&T` |
| `...other` | `other`'ın her alanını kopyalar, sonra geçersiz kılar |
| `@[required]` | Alan her sabitte ayarlanmalı |
| `@[params]` | Sondaki struct argümanı atlanabilir |
| `@[noinit]` | Bildiren modülün dışında sabit yok |
| `@[packed]` | Alanlar arasında dolgu yok |
| `struct { ... }` | Anonim struct tipi |

## Alıştırmalar

1. `width` ve `height` ile bir dikdörtgen modelleyin, ona `1` varsayılanı verin ve tek alanı farklı iki örnek yazdırın.
2. Güncelleme sözdizimini kullanarak `fn birthday(u User) User` yazın, sonra eski ve yeni kullanıcıyı yazdırın.
3. Bir alanı `@[required]` işaretleyin, boş sabitin başarısız olduğunu doğrulayın, sonra geçerli bir tane kurun.

## Next

[Bölüm 6: Enum'lar ve Toplam Tipler](ch06-enums-and-sum-types.md)

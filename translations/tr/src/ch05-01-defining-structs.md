# Struct Tanımlama

Bir struct, ilgili değerleri tek bir ad altında gruplar. V'nin veri taşıyan yeni
bir tip oluşturma yoludur ve bir programın verisinin çoğunun aldığı şekildir.
Bu sayfa bildirimin kendisini kapsar: alanlar, sabitler, varsayılanlar, güncelleme
sözdizimi ve bir struct'ın nasıl kurulduğunu ya da yerleştirildiğini değiştiren
nitelikler.

## Temeller

Bir bildirim alanları `ad tip` olarak listeler:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Bir sabit konumsal da olabilir - değerler bildirim sırasını izler - ve boş bir
sabit atlanan her alanı varsayılanıyla doldurur:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Konumsal sabitler derlidir, ama bir alan yeniden sıralandığında ya da araya
eklendiğinde sessizce bozulur. Bir çiftten uzun her şey için adlandırılmış alanlar
kullanın.

Alanlar varsayılan olarak değişmezdir, `mut` bir değişken aracılığıyla bile.
Bir alana atama yapmak için alanın kendisi `mut:` altında (ya da satır içi `mut`
ile) bildirilmeli ve değişken de `mut` olmalıdır:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Varsayılan değerler

Bir alan varsayılanı bildirimde yazılır ve bir sabit o alanı ayarlamadığında her
zaman geçerli olur:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Varsayılanı olmayan bir alan tipinin sıfır değerini alır: `0`, `false`, `''`,
`[]int{}` ve benzeri. `Point{}`'un hiçbir alan adlandırmadığı halde derlenmesinin
nedeni budur.

## Zorunlu alanlar

`@[required]` bu kolaylığı kaldırır: alan her sabitte ayarlanmalıdır.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## İç içe sabitler

Tipi başka bir struct olan alan başka bir sabitle doldurulur. İç alan adı solda,
değer sağda yazılır:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` bir sabitin alan adlarını hizalar, örneklerde iki noktaların bir sütunda
görünmesinin nedeni budur.

## Struct güncelleme sözdizimi

`...u`, `u`'nun her alanını yeni sabite kopyalar, sonra ondan sonra listelenen
alanlar değiştirmek istediklerinizi geçersiz kılar:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Bu, V'nin isteğe bağlı kurucu argümanları yerine kullandığı şeydir: kaynak struct
sıkıcı alanları sağlar ve çağrı yeri yalnızca değişenleri adlandırır.

## Sondaki struct argümanları

`@[params]` ile işaretlenmiş bir struct, adı ve süslü parantezleri atlanan sondaki
bir sabit olarak geçirilebilir:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]` olmadan son çağrı en az bir alan gerektirirdi:
`make_button(text: '')`. V'nin adlandırılmış ve isteğe bağlı argümanları dile
eklemeden elde etme biçimi budur.

## Referans sabitleri ve anonim struct'lar

`&T{...}` bir struct değeri kurar ve ona bir referans verir; alan erişimi aynı
görünür:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Bir struct bir kez kullanıldığında, örneğin bir parametre ya da alan tipi olarak,
adı olması gerekmez:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Tek seferlik şekiller için kullanışlıdırlar; şekil yeniden kullanılmaya
başlandığında ona bir ad verin.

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

## Sonraki

[Metotlar](ch05-02-methods.md)

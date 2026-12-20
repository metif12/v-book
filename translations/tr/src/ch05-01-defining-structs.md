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

## Sonraki

[Metotlar](ch05-02-methods.md)

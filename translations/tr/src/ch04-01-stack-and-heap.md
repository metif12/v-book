# Yığın ve Heap

Bir programın oluşturduğu her değer bellekte bir yerde yaşar. V bunun için iki
bölge kullanır ve aradaki fark "bellek yönetimi"nin ne anlama geldiğinin çoğunu
açıklar: **yığın** hızlı, küçük ve otomatiktir; **heap** büyük, esnektir ve
serbest bırakma için bir politikaya ihtiyaç duyar.

## Yığın

Her fonksiyon çağrısı yığında yerel değişkenlerini ve dönüş adresini tutan bir
çerçeve alır. Çağrılar oldukça yığın büyür ve küçülür ve bir çerçeve, fonksiyonu
döndüğü anda serbest bırakılır - muhasebe yok, toplayıcı yok.

Orada ne yaşar: boyutu derleme zamanında bilinen değerler - sayılar,
boolean'lar, rune'lar, struct değerleri, sabit boyutlu diziler, pointer'lar.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## Heap

Heap, fonksiyon derlenirken boyutu ya da ömrü bilinmeyen şeyler içindir:
büyüyen bir dizi, çalışma zamanında oluşturulan bir string, bir fonksiyondan
dönen ve çerçevesi gittikten sonra kullanılan veri.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Heap'te ayırma bir yığın artışından yavaştır ve - önemli olan kısım - belleğin
ne zaman serbest bırakılacağına bir şeyin karar vermesi gerekir. Bu,
[çöp toplayıcının](ch04-02-garbage-collection.md), [autofree](ch04-03-autofree.md)'nin
ya da sizin işinizdir.

## Değişken veri değildir

Dinamik tipler için değişken küçük bir başlık tutar - pointer, uzunluk,
kapasite - öğeler ise bir heap tamponunda yaşar. Değişkeni kopyalamak
tamponu değil başlığı kopyalar:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

İki ad da `[99, 2, 3]` görür. [Referanslar](ch04-04-references.md) neyin
paylaşıldığı ve neyin kopyalandığı konusunda daha derine iner.

## Kaçan değerler

Fonksiyonundan daha uzun yaşaması gereken bir değer o fonksiyonun yığın
çerçevesinde kalamaz, bu yüzden V onu heap'e koyar:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Değerleri kendiniz yerleştirmezsiniz

Normal V kodunda `new` ya da `malloc` yoktur. Bir değerin nereye gideceğine
derleyici karar verir; belleğin *politikasını* (GC modu) siz seçersiniz ve
gerektiğinde `&` ile bir adres istersiniz.

## Derinlemesine

- Yığın küçüktür (en fazla birkaç megabayt) ve heap makineyle sınırlıdır.
  Derin özyineleme yığını büyütür; büyük veri heap'e aittir.
- `unsafe { &x }` size bir yığın değerinin adresini verir. Bu adres yalnızca
  çerçeve yaşadığı sürece geçerlidir - onu asla döndürmeyin.
- `v -stats run main.v` ayırmaları bildirir; bu, optimizasyon yapmadan önce bir
  sıcak yolun heap ağırlıklı olup olmadığını görmenin dürüst yoludur.

## Başvuru

| | Yığın | Heap |
|---|---|---|
| Boyut | Küçük, çerçeve başına sabit | Büyük, talebe göre büyür |
| Hız | Çok hızlı | Daha yavaş |
| Serbest bırakılma | Dönüşte otomatik | GC moduna göre, autofree'ye göre ya da size göre |
| Neyi tutar | Sayılar, bool'lar, rune'lar, struct'lar, sabit diziler, pointer'lar | Dizi tamponları, map tabloları, string'ler, kaçan değerler |
| Çağrılar arasında paylaşılır | Hayır | Evet, başlıklar ve pointer'lar aracılığıyla |

## Alıştırmalar

1. `x := 5`, `[2]int{}` ve `[1, 2, 3]`'ün nerede yaşadığını tahmin edin, sonra her birini açıklayın.
2. Yerelde oluşturduğu bir string'i döndüren bir fonksiyon yazın ve string'in dönüşten neden sağ çıktığını açıklayın.

## Sonraki

[Çöp Toplama](ch04-02-garbage-collection.md)

# Bölüm 4: Sahiplik ve Bellek

Her program belleği yönetir: değerler oluşturur, onları kullanır ve eninde sonunda
onları bırakması gerekir. Diller bu son adımdan kimin sorumlu olduğu konusunda
farklılaşır. V'nin yanıtı varsayılan olarak güvenlidir - bir çöp toplayıcı - ve
ihtiyaç duyduğunuzda kontrolü ele almanın açık yollarını sunar.

Bu bölüm zihinsel modeli kurar. Beş kısım daha derine iner:

- [Yığın ve Heap](ch04-01-stack-and-heap.md) - değerler nerede yaşar.
- [Çöp Toplama](ch04-02-garbage-collection.md) - belleği serbest bırakmak için varsayılan politika.
- [Autofree](ch04-03-autofree.md) - toplayıcı olmadan serbest bırakma.
- [Referanslar](ch04-04-references.md) - değerler nasıl paylaşılır ve değiştirilir.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## Tek resimde model

Üç soru tüm bölümü kapsar:

1. **Bir değer nerede yaşar?** Yığında (hızlı, küçük, dönüşte serbest bırakılır) ya da heap'te (dinamik, paylaşılan, bir politika tarafından serbest bırakılır).
2. **Heap belleğini kim serbest bırakır?** Varsayılan olarak Boehm çöp toplayıcısı. Yerine `-gc none`, `-prealloc` ya da `-autofree` seçebilirsiniz.
3. **Bir değeri kim değiştirebilir?** Yalnızca bir `mut` değişken ya da `mut` argüman - ve bir struct alanı için yalnızca `mut` bildirilmiş bir alan.

## Kopyalama ve paylaşma

Değer tipleri atamada kopyalanır:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` değişmemiştir: `b` bağımsız bir kopyadır.

Diziler farklı davranır - değişken, paylaşılan bir tamponu işaret eden bir
başlıktır:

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

İkisi de `[99, 2, 3]` yazdırır. Bağımsız bir dizi istediğinizde `.clone()` kullanın.
[Referanslar](ch04-04-references.md) ayrıntıları açıklar.

## Bir bellek politikası seçme

| Durumunuz | Kullanın |
|---|---|
| Sıradan bir program, bir sunucu | Varsayılan GC - hiçbir şey yapmayın |
| Kısa ömürlü bir araç ya da toplu iş | `-gc none` |
| Tek seferlik, tek iş parçacıklı toplu iş | `-prealloc` |
| Bir toplayıcı gönderemiyorsanız | `-autofree` |
| Taşındıktan sonra kullanımı derleme zamanında yakalamak | `-ownership` |
| Yarış testi yapmak istiyorsanız | Varsayılan GC artı `-race` |

Modlar [Çöp Toplama](ch04-02-garbage-collection.md) içinde karşılaştırılır.

## 0.5.x'te yeni

V 0.5.2 VGC'yi (eşzamanlı bir mark-and-sweep toplayıcısı) ve bir değerin taşınmasından
sonra kullanılmasını reddeden isteğe bağlı `-ownership` denetleyicisini ekledi. İkisi de
[Çöp Toplama](ch04-02-garbage-collection.md) içinde ele alınır.

## Özet

Artık V'nin bellek hikâyesinin şeklini biliyorsunuz: yığın ve heap yerleşimi,
varsayılan olarak bir GC, isteğe bağlı elle modlar ve neyin değişebileceğini kontrol
eden `mut`. Sonraki bölümde struct'lara bakıyoruz - V'de veriyi gruplamanın ana yolu.

## Sonraki

[Bölüm 5: Struct'lar](ch05-structs.md)

# Bölüm 3: Ortak Kavramlar

Burası dilin çekirdeği: her V programının kullandığı kavramlar. Her bölüm tam bir sayfadır, böylece bölümü sırayla okuyabilir ya da bir konuya atlayabilirsiniz.

## Neler öğreneceksiniz

- [Değişkenler ve Değişkenlik](ch03-01-variables.md) - `:=`, `mut`, gölgeleme kuralları, sabitler.
- [Veri Tipleri](ch03-02-data-types.md) - tamsayılar, ondalıklar, boolean'lar, string'ler, rune'lar, dönüşümler.
- [Fonksiyonlar](ch03-03-functions.md) - parametreler, dönüş değerleri, variadic'ler, değer olarak fonksiyonlar.
- [Yorumlar](ch03-04-comments.md) - satır ve blok yorumları.
- [Kontrol Akışı](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Değişkenler ve Tipler](ch03-06-by-example-variables-and-types.md)
- [Kontrol Akışı](ch03-07-by-example-flow-of-control.md)

## Bir tat

Bu bölümdeki her şey tek bir kısa programda görünür: bir fonksiyon, bir döngü,
bir koşul ve string enterpolasyonu.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## Bu bölüm nasıl okunur

- **V'ye yeni:** sayfaları sırayla okuyun. Bir *Derinlemesine* bölümü ağır gelirse orada durun ve sonra dönün.
- **Bir şeye bakıyorsanız:** her sayfa başvuru tabloları ve bir hatalar tablosuyla biter - doğrudan onlara atlayın.
- **İleri seviye:** *Derinlemesine* bölümleri derleyici davranışını, uç durumları ve performansı kapsar.

## Özet

Bu bölümden sonra küçük V programlarını okuyup yazabilirsiniz. Sonraki bölüm belleklerine ne olduğunu açıklar.

## Sonraki

[Bölüm 4: Sahiplik ve Bellek](ch04-ownership-and-memory.md)

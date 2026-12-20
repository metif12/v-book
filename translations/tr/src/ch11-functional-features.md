# Bölüm 11: Fonksiyonel Özellikler

V fonksiyonel bir dil değildir, ama kodu kısaltan parçaları ödünç alır: fonksiyonlar değerdir, başka fonksiyonlara geçirilebilir ve yazıldıkları kapsamdaki değişkenleri taşıyabilirler.

## Bu bölümde

- [Değer olarak fonksiyonlar](ch11-01-functions-as-values.md)
- [Closure'lar](ch11-02-closures.md)
- [Dizi metotları ve sıralama](ch11-03-array-methods-and-sorting.md)
- [Fonksiyon tipleri](ch11-04-function-types.md)
- [Fonksiyonlar ve Closure'lar](ch11-05-by-example-functions-and-closures.md)

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Bir dış değişkeni listelemeden kullanmak | Derleme hatası: must be explicitly listed as inherited variable | `fn [x] () { ... }` yazın |
| Bir yakalamanın geri yazmasını beklemek | Dış değişken değişmez | Değeri döndürün ya da paylaşılan bir kap yakalayın |
| `nums.reduce(...)` çağırmak | Bilinmeyen fonksiyon | Bir döngü kullanın |
| Karşılaştırıcının `&int` yerine `int` alması | Tip uyuşmazlığı | `fn (a &int, b &int) int` kullanın |

## Başvuru

| Biçim | Anlamı |
|---|---|
| `fn (int) int` | Bir fonksiyon tipi |
| `fn (x int) int { ... }` | Anonim bir fonksiyon |
| `fn [x, mut y] () { ... }` | Yakalamalı bir closure |
| `arr.map(fn (x T) U { ... })` | Her öğeyi dönüştür |
| `arr.filter(fn (x T) bool { ... })` | Eşleşen öğeleri tut |
| `arr.any(...)` / `arr.all(...)` | Biri / hepsi eşleşiyor mu |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Özel sıralama |

## Alıştırmalar

1. `f`'yi dizi üzerinde uygulayan `fn apply_all(xs []int, f fn (int) int) []int` yazın.
2. Bir sayaç closure'ı oluşturun ve dış değişkenin neden değişmediğini açıklayın.
3. Bir string dizisini `sort_with_compare` ile uzunluğa göre sıralayın.

## Sonraki

[Bölüm 12: Gelişmiş Özellikler](ch12-advanced-features.md)

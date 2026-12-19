# Bölüm 23: ORM ve Veritabanları

Çoğu program eninde sonunda bir şey saklar: bir kullanıcı, bir sipariş, bir not. Olağan yanıt ilişkisel bir veritabanıdır ve V, sorguları V'nin kendisinde yazmanıza izin veren bir ORM (nesne-ilişkisel eşleme) ile gelir.

ORM **alfa durumundadır**: çalışır, ama değişmesini bekleyin.

## In this chapter

- [Getting Started](ch23-01-getting-started.md)
- [Models and a Complete Example](ch23-02-models-and-a-complete-example.md)
- [Reading Results and Queries](ch23-03-reading-results-and-queries.md)

## Derinlemesine

- ORM bloğunuzu derleme zamanında SQL'e çevirir: struct üzerinde var olmayan bir alan adı çalışma zamanı değil, derleme hatasıdır.
- Eski fonksiyon çağrısı API'si (`orm.new_query`, `QueryBuilder`) kullanımdan kaldırılmıştır ve 2027-08-17'den sonra kaldırılacaktır; yeni kod için `sql db { ... }` sözdizimini kullanın.
- Başvuru ve sürücü listesi `vlib/orm/` ve `vlib/db/` içinde yaşar.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `insert Customer{...} into Customer` | Derleme hatası: ORM insert requires a variable | Önce struct'ı bir değişkene atayın |
| Başta `id` alanı yok | Tablonun ORM'un kullanabileceği birincil anahtarı yok | `id int @[primary; serial]` ile başlayın |
| `!` ya da `or` unutmak | Derleme hatası: the query returns a result | `!` ya da `or { ... }` ekleyin |
| Bir `?string`'i `string` sanmak | O bir option'dır | `or { '' }` ile açın ya da match edin |

## Alıştırmalar

1. Başlık, yazar ve yıl ile bir `Book` modelleyin, ikisini ekleyin ve 2000'den sonrakileri seçin.
2. Bir `?string` alan ekleyin ve onun `none` olduğu satırları yazdırın.
3. Bir satırı güncelleyin ve değişikliği yeni bir select ile gösterin.

## Sonraki

[Bölüm 24: Formal Doğrulama ve V](ch24-formal-verification.md)

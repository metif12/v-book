# Bölüm 23: ORM ve Veritabanları

Çoğu program eninde sonunda bir şey saklar: bir kullanıcı, bir sipariş, bir not. Olağan yanıt ilişkisel bir veritabanıdır ve V, sorguları V'nin kendisinde yazmanıza izin veren bir ORM (nesne-ilişkisel eşleme) ile gelir.

ORM **alfa durumundadır**: çalışır, ama değişmesini bekleyin.

## ORM size ne verir

- Birkaç SQL veritabanı için tek sözdizimi - bugün SQLite, MySQL ve Postgres.
- V ile yazılmış, derleyici tarafından kontrol edilen sorgular.
- Parametreli sorgular, böylece kullanıcı girdisi SQL enjekte edemez.
- Tipli struct'lar olarak sonuçlar - elle satır ayrıştırma yok.

## Bağlanma

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` örnekler ve testler için mükemmeldir: program bitince veritabanı kaybolur. Gerçek bir uygulama bir dosya kullanır.

## Bir struct bir tablodur

Her alan bir sütundur ve struct adı tablo adıdır:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Tamsayı tipli `id` adlı bir alan ilk alan olmalıdır; `@[primary; serial]`
  onu otomatik artan birincil anahtar yapar.
- `?string`, `NULL` olabilecek bir sütuna dönüşür.
- Struct'ın üstündeki `@[table: 'customers']` tabloyu yeniden adlandırır
  (varsayılan struct adıdır, büyük/küçük harfe duyarlı).

## Tam bir örnek

```v
import db.sqlite

struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}

db := sqlite.connect(':memory:')!

sql db {
	create table Customer
}!

bob := Customer{
	name: 'Bob'
	nr_orders: 10
	country: 'uk'
}

sql db {
	insert bob into Customer
}!

println('inserted ${bob.name}')

sql db {
	update Customer set nr_orders = nr_orders + 1 where name == 'Bob'
}!

nr := sql db {
	select count from Customer
}!

println('customers: ${nr}')

uk := sql db {
	select from Customer where country == 'uk' && nr_orders > 0 order by id desc limit 10
}!

println('uk customers: ${uk.len}')

for c in uk {
	println('${c.id}: ${c.name}')
}

partial := sql db {
	select id, name from Customer
}!

println(partial)

sql db {
	delete from Customer where name == 'Bob'
}!

after := sql db {
	select from Customer
}!

println('after delete: ${after.len}')
```
```output
inserted Bob
customers: 1
uk customers: 1
1: Bob
[Customer{
    id: 1
    name: 'Bob'
    nr_orders: 0
    country: Option(none)
}]
after delete: 0
```

Her `sql db { ... }` bloğu bir ifadedir. Bir veritabanı hatasını yaymak için `!` ekleyin (ya da `or { ... }` ile ele alın).

## Sonuçları okuma

- `select from Customer` `[]Customer` döndürür - döngüye sokabileceğiniz tipli bir dizi.
- `select count from Customer` bir `int` döndürür.
- `select id, name from Customer` yine `[]Customer` döndürür; seçmediğiniz alanlar sıfır değerlerini korur.
- Option bir alan `Option(...)` içinde sarılı yazdırılır - ayarlı bir değer için `Option('uk')`.

## Sorgu başvurusu

| İfade | Örnek |
|---|---|
| Bir tablo oluştur | `create table Customer` |
| Bir satır ekle | `insert customer into Customer` |
| Güncelle | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Sil | `delete from Customer where name == 'Bob'` |
| Hepsi seç | `select from Customer` |
| Filtrele ve sırala | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Say | `select count from Customer` |
| Bazı sütunlar | `select id, name from Customer` |

Koşullar V operatörlerini kullanır: `==`, `!=`, `<`, `>`, `&&`, `||`.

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

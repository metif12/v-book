# Sonuçları okumak ve sorgular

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

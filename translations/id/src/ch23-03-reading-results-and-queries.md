# Reading Results and Queries

- `select from Customer` mengembalikan `[]Customer` - array bertipe yang bisa Anda loop.
- `select count from Customer` mengembalikan `int`.
- `select id, name from Customer` tetap mengembalikan `[]Customer`; field yang tidak dipilih tetap bernilai nol.
- Field opsional tercetak terbungkus `Option(...)` - `Option('uk')` untuk nilai yang terisi.

## Referensi query

| Statement | Contoh |
|---|---|
| Buat tabel | `create table Customer` |
| Sisipkan baris | `insert customer into Customer` |
| Update | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| Delete | `delete from Customer where name == 'Bob'` |
| Pilih semua | `select from Customer` |
| Filter dan urutkan | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| Hitung | `select count from Customer` |
| Beberapa kolom | `select id, name from Customer` |

Kondisi memakai operator V: `==`, `!=`, `<`, `>`, `&&`, `||`.

# Bab 23: ORM dan Database

Sebagian besar program akhirnya menyimpan sesuatu: pengguna, pesanan, catatan. Jawaban yang biasa adalah database relasional, dan V menyertakan ORM (object-relational mapping) yang memungkinkan Anda menulis query dalam V sendiri.

ORM ini berstatus **alpha**: ia bekerja, tetapi harapkan perubahannya.

## Apa yang diberikan ORM

- Satu sintaks untuk beberapa database SQL - SQLite, MySQL dan Postgres saat ini.
- Query ditulis dalam V, diperiksa kompiler.
- Query terparameterisasi, sehingga input pengguna tidak bisa menyuntikkan SQL.
- Hasil sebagai struct bertipe - tanpa parsing baris manual.

## Menghubungkan

```v ignore
import db.sqlite

db := sqlite.connect(':memory:')!   // a database in memory
db2 := sqlite.connect('app.db')!    // or a file
```

`:memory:` sempurna untuk contoh dan test: database-nya hilang saat program berakhir. Aplikasi sungguhan memakai file.

## Struct adalah tabel

Setiap field adalah kolom, dan nama struct adalah nama tabel:

```v
struct Customer {
	id        int @[primary; serial]
	name      string
	nr_orders int
	country   ?string
}
```

- Field bernama `id` bertipe integer harus menjadi field pertama; `@[primary; serial]` menjadikannya primary key yang bertambah otomatis.
- `?string` menjadi kolom yang boleh `NULL`.
- `@[table: 'customers']` di atas struct mengganti nama tabel (default-nya nama struct, peka huruf besar-kecil).

## Contoh lengkap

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

Setiap blok `sql db { ... }` adalah ekspresi. Tambahkan `!` untuk meneruskan error database (atau tangani dengan `or { ... }`).

## Membaca hasilnya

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

## Menyelam lebih dalam

- ORM menerjemahkan blok Anda ke SQL saat kompilasi: nama field yang tidak ada pada struct adalah compile error, bukan error runtime.
- API lama berbasis pemanggilan fungsi (`orm.new_query`, `QueryBuilder`) sudah deprecated dan akan dihapus setelah 2027-08-17; pakai sintaks `sql db { ... }` untuk kode baru.
- Referensi dan daftar driver ada di `vlib/orm/` dan `vlib/db/`.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `insert Customer{...} into Customer` | Compile error: ORM insert requires a variable | Assign struct ke variabel dulu |
| Tidak ada field `id` di awal | Tabel tidak punya primary key yang bisa dipakai ORM | Mulai dengan `id int @[primary; serial]` |
| Lupa `!` atau `or` | Compile error: query mengembalikan result | Tambahkan `!` atau `or { ... }` |
| Memperlakukan `?string` sebagai `string` | Ia option | Buka dengan `or { '' }` atau match |

## Latihan

1. Modelkan `Book` dengan title, author dan year, sisipkan dua, lalu pilih yang terbit setelah 2000.
2. Tambahkan field `?string` dan cetak baris yang nilainya `none`.
3. Perbarui satu baris dan tunjukkan perubahannya dengan select baru.

## Berikutnya

[Bab 24: Formal Verification dan V](ch24-formal-verification.md)

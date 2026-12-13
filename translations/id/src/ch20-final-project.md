# Bab 20: Proyek Akhir: Aplikasi Web

Bab ini membangun aplikasi web kecil dari awal hingga akhir: direktori pengguna yang disajikan [Veb](ch15-veb-web-framework.md), dengan SQLite sebagai basis datanya. Ini proyek tempat routing, JSON, form, database dan penanganan error bertemu dalam satu program - dan tempat kebiasaan dari sisa buku menentukan seberapa menyenangkan hasilnya.

Aplikasinya punya empat route:

- `GET /` - halaman sambutan
- `GET /hello/:name` - parameter path
- `GET /users` - daftar pengguna sebagai JSON
- `POST /users` - buat pengguna dari field form

Database-nya satu file, `app.db`, dibuat saat run pertama.

## Penyiapan proyek

```bash
mkdir myapp
cd myapp
v init
```

`veb` dan `db.sqlite` sama-sama dikirim bersama V, jadi tidak ada yang perlu dipasang. Simpan `v.mod` yang dihasilkan dan ganti `main.v`.

## Lapisan database

ORM V mengubah struct menjadi tabel. `@[primary; sql: serial]` membuat `id` menjadi primary key yang bertambah otomatis:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Program lengkap yang membuat tabel, menyisipkan, memilih, memperbarui dan menghapus - `:memory:` menjaganya di luar filesystem:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

fn main() {
	mut db := sqlite.connect(':memory:')!
	sql db {
		create table User
	}!
	alice := User{ name: 'Alice', email: 'alice@example.com' }
	bob := User{ name: 'Bob', email: 'bob@example.com' }
	sql db {
		insert alice into User
	}!
	sql db {
		insert bob into User
	}!

	for u in sql db {
		select from User
	}! {
		println('${u.id} ${u.name} ${u.email}')
	}

	sql db {
		update User set name = 'Alicia' where id == 1
	}!
	one := sql db {
		select from User where id == 1
	}!
	println(one[0].name)

	sql db {
		delete from User where id == 2
	}!
	println(db.q_int('select count(*) from User')!)
}
```
```output
1 Alice alice@example.com
2 Bob bob@example.com
Alicia
1
```

Tiga aturan yang perlu dihafal:

- Ekspresi `sql db { ... }` mengembalikan result; `!` meneruskan error, `or { ... }` menanganinya.
- `insert` menerima variabel, bukan literal struct. Assign dulu.
- `db.q_int('select ...')` adalah pintu darurat SQL mentah ketika ORM tidak cukup. Ia juga mengembalikan result.

## Lapisan web

Veb dibahas di [Bab 15](ch15-veb-web-framework.md); versi singkatnya: struct `Context` yang menyematkan `veb.Context`, struct `App` yang menyimpan state bersama, dan metode yang dianotasi atribut route:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` memulai server dan tidak pernah kembali, itulah sebabnya blok ini ditandai `v no_run`: `v -check` tetap mengompilasinya, tetapi menjalankannya akan memblokir selamanya.

Argumen context harus `mut` - metode respons menulis melaluinya - dan handler mengembalikan `veb.Result`, yang dihasilkan `ctx.text`, `ctx.json` dan kawan-kawan.

## Menyatukannya

`App` memiliki handle database, jadi setiap handler bisa memakainya:

```v no_run
import veb
import db.sqlite

pub struct Context {
	veb.Context
}

pub struct App {
mut:
	db sqlite.DB
}

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

@['/hello/:name']
fn (mut app App) hello(mut ctx Context, name string) veb.Result {
	return ctx.text('Hello, ${name}!')
}

@['/users']
fn (mut app App) users(mut ctx Context) veb.Result {
	users := sql app.db {
		select from User
	} or { []User{} }
	return ctx.json(users)
}

@['/users'; post]
fn (mut app App) create_user(mut ctx Context) veb.Result {
	name := ctx.form['name']
	if name == '' {
		return ctx.request_error('name is required')
	}
	user := User{ name: name }
	sql app.db {
		insert user into User
	} or { return ctx.server_error(err.msg()) }
	return ctx.redirect('/users', typ: .see_other)
}

fn main() {
	mut app := &App{
		db: sqlite.connect('app.db')!
	}
	sql app.db {
		create table User
	} or { panic(err) }
	veb.run[App, Context](mut app, 8080)
}
```

Baca bagian-bagiannya berurutan:

- `db: sqlite.connect('app.db')!` membuka file, membuatnya jika perlu. Di `main` sebuah error bersifat fatal, jadi `!` bisa diterima; di dalam handler tidak.
- `create table User` berjalan sekali saat startup; menjalankannya lagi pada database yang sudah ada aman, jadi restart tidak butuh file baru. Aplikasi sungguhan menumbuhkan langkah migrasi di sini, tetapi ini cukup untuk proyeknya.
- Parameter path datang sebagai argumen fungsi biasa: `:name` menjadi `name string`.
- `ctx.form['name']` membaca field body POST. Nilai kosong mendapat respons 400 dari `ctx.request_error` alih-alih baris database.
- `ctx.redirect('/users', typ: .see_other)` menjawab dengan 303, jadi browser mengubah POST menjadi GET daftar.

Dengan server berjalan, route-nya menjawab seperti ini:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Menyelam lebih dalam

**JSON adalah struct-nya.** `ctx.json(users)` menyerialkan slice `[]User` dengan nama field sebagai key, jadi struct yang dibentuk untuk API adalah dokumentasi API-nya.

**Query string adalah map.** `ctx.query` menyimpan parameter URL - `/search?q=v` memberi `ctx.query['q'] == 'v'` - sementara `ctx.form` menyimpan body request. Jangan pakai `form` pada GET.

**Error adalah respons.** `ctx.request_error(msg)` mengirim 400, `ctx.server_error(msg)` 500, dan keduanya mengembalikan `veb.Result` sehingga handler bisa `return` keduanya. Handler yang mengembalikan `ctx.text` menjawab 200 secara default.

**Satu koneksi, banyak request.** `App` dibagi setiap request, dan `sqlite.DB` adalah handle. Buka sekali di `main` alih-alih per request, dan jaga penulisan tetap pendek - SQLite mengizinkan satu penulis dalam satu waktu.

**SQL mentah adalah alat tajam.** ORM memparameterisasi nilai. Membangun query dengan string dari input pengguna - `db.exec("select * from User where name = '${name}'")` - adalah bagaimana SQL injection terjadi; jauhkan data pengguna dari teks SQL.

**Menyajikan HTML dan file.** `ctx.html('<h1>Users</h1>')` mengirim HTML langsung. Untuk halaman sungguhan, Veb mendukung template V dengan `$tmpl`, dibahas di Bab 15. Direktori CSS dan gambar bisa di-mount dengan `app.mount_static_folder_at(dir, '/assets')`.

**Deploy.** Server web V adalah satu biner. Bangun dengan `-prod`, taruh `app.db` di volume persisten, dan baca [Bab 21](ch21-cross-compilation-and-deployment.md) untuk container dan cross build.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Compile error: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Compile error: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` lalu `insert u into User` |
| Mengabaikan result `sqlite` | Compile error: pemanggilannya mengembalikan result dan harus ditangani | Tambahkan `!` atau `or { ... }` |
| Lupa `create table` | V panic: `no such table: user` | Buat skema saat startup |
| Membaca `ctx.form` pada GET | Tidak ada data form yang diisi | Pakai `ctx.query` untuk URL |
| Membuka DB per request | Satu koneksi per request, tanpa state bersama | Satu `sqlite.DB` di `App` |
| Membangun SQL dari input pengguna | SQL injection | Pakai ORM, atau parameter |

## Referensi

| Bagian | Bentuk |
|---|---|
| Route | `@['/path']` di atas sebuah metode |
| Route dengan metode | `@['/path'; post]` |
| Parameter path | `@['/users/:id']`, argumen handler `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Teks / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Error | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirect | `ctx.redirect(url, typ: .see_other)` |
| Form / query | `ctx.form['name']`, `ctx.query['q']` |
| Tabel | `struct User { id int @[primary; sql: serial] ... }` |
| Blok SQL | `sql db { select from User where id == 1 }!` |
| SQL mentah | `db.exec(sql)!`, `db.q_int(sql)!` |

## Latihan

1. Tambahkan `GET /users/:id` yang mengembalikan satu pengguna sebagai JSON, dan 404 ketika id-nya tidak ada.
2. Tambahkan field form `email` ke route create, dan tolak alamat tanpa `@` memakai `ctx.request_error`.
3. Render daftar pengguna sebagai tabel HTML dengan `ctx.html`, dan tautkan endpoint JSON dari halaman itu.

Anda sekarang telah membangun program V full-stack sungguhan: lapisan database bertipe, server web, dan API. Dua bab berikutnya membawanya sampai selesai - membangun biner untuk mesin lain, dan membuatnya cepat.

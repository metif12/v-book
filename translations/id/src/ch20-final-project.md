# Bab 20: Proyek Akhir: Aplikasi Web

Bab ini membangun aplikasi web kecil dari awal hingga akhir: direktori pengguna yang disajikan [Veb](ch15-veb-web-framework.md), dengan SQLite sebagai basis datanya. Ini proyek tempat routing, JSON, form, database dan penanganan error bertemu dalam satu program - dan tempat kebiasaan dari sisa buku menentukan seberapa menyenangkan hasilnya.

Aplikasinya punya empat route:

- `GET /` - halaman sambutan
- `GET /hello/:name` - parameter path
- `GET /users` - daftar pengguna sebagai JSON
- `POST /users` - buat pengguna dari field form

Database-nya satu file, `app.db`, dibuat saat run pertama.

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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

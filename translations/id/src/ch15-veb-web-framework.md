# Bab 15: Web Framework Veb

`veb` adalah web framework V, dikirim bersama standard library. Ia menggantikan framework `vweb` yang lebih lama, yang bukan lagi bagian vlib. Ia memberi Anda tabel route, parameter path bertipe, respons JSON dan HTML, middleware, penyajian file statis, dan template saat kompilasi dalam satu API kecil. Aplikasi adalah struct, request adalah struct, dan route adalah metode dengan atribut. Semuanya dikompilasi menjadi satu biner, termasuk template.

Contoh di halaman ini yang memulai server dikompilasi tetapi tidak dijalankan (`v no_run`), karena server memblokir sampai dihentikan.

## Dasarnya

### Aplikasi pertama

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Empat bagian membentuk aplikasi:

- `App` menyimpan state yang hidup sepanjang proses - handle database, nilai konfigurasi, penghitung.
- `Context` dibuat untuk setiap request dan harus menyematkan `veb.Context`. Ia menyimpan request, response, dan apa pun yang Anda lampirkan per request.
- Route adalah metode pada `App` dengan atribut path. Handler menerima `mut ctx Context` dan mengembalikan `veb.Result`.
- `veb.run[App, Context](mut app, 8080)` memulai server dan memblokir selamanya.

Menghilangkan embed `veb.Context` adalah compile error, bukan error runtime:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### Route, parameter path dan query string

Segmen path yang ditulis `:name` menjadi argumen handler dengan nama yang sama. Argumennya bisa `string`, integer, atau `bool`; veb mengonversi teks dari URL dan menjawab `400 Bad Request` ketika konversinya gagal.

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/users/:id']
fn (app App) user(mut ctx Context, id int) veb.Result {
	return ctx.text('User ${id}')
}

@['/search']
fn (app App) search(mut ctx Context) veb.Result {
	q := ctx.query['q'] or { '(none)' }
	return ctx.text('Search: ${q}')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`/users/42` memanggil `user` dengan `id == 42`; `/users/abc` mendapat 400. `/search?q=v` membaca nilai query dari `ctx.query`, sebuah `map[string]string`. Request ke `/search` tanpa `q` mengambil cabang `or`.

Metode tanpa atribut path tetap dirutekan, berdasarkan namanya: `fn (app App) auto(...)` menjawab di `/auto`.

### Metode HTTP dan form

Atribut bisa menyebut satu atau beberapa metode. Route tanpa atribut metode hanya menjawab request `GET`:

```v no_run
import veb

struct App {}

struct Context {
	veb.Context
}

@['/login'; get; post]
fn (app App) login(mut ctx Context) veb.Result {
	if ctx.req.method == .get {
		return ctx.html('<form method="post"><input name="user"></form>')
	}
	user := ctx.form['user'] or { 'anonymous' }
	return ctx.redirect('/welcome?user=${user}', typ: .see_other)
}

@['/welcome']
fn (app App) welcome(mut ctx Context) veb.Result {
	ctx.res.set_status(.accepted)
	return ctx.text('welcome')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

Untuk `POST`, `PUT` dan `PATCH`, field form yang sudah didekode ada di `ctx.form` dan file yang diunggah ada di `ctx.files`. Request mentahnya ada di `ctx.req`, jadi `ctx.req.method`, `ctx.req.url` dan `ctx.req.header` selalu tersedia.

### Respons JSON

```v no_run
import veb

struct User {
	id   int
	name string
}

struct App {}

struct Context {
	veb.Context
}

@['/api/users']
fn (app App) users(mut ctx Context) veb.Result {
	users := [
		User{id: 1, name: 'Alice'},
		User{id: 2, name: 'Bob'},
	]
	return ctx.json(users)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`ctx.json(value)` meng-encode nilai V sebagai JSON dan mengatur `Content-Type: application/json`. Respons untuk route di atas ringkas: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` adalah varian yang diindentasi.

### Middleware

Middleware berjalan di sekitar setiap route (atau di sekitar route terpilih). Sematkan `veb.Middleware[Context]` di aplikasi, tulis fungsi yang menerima context Anda dan mengembalikan `bool`, lalu daftarkan:

```v no_run
import veb

struct App {
	veb.Middleware[Context]
}

struct Context {
	veb.Context
}

fn log_request(mut ctx Context) bool {
	println('${ctx.req.method} ${ctx.req.url}')
	return true
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Hello, veb!')
}

fn main() {
	mut app := &App{}
	app.use(handler: log_request)
	veb.run[App, Context](mut app, 8080)
}
```

Kembalikan `true` untuk melanjutkan ke route, `false` untuk berhenti setelah middleware mengirim responsnya sendiri. `app.use(handler: ..., after: true)` menjalankan fungsi setelah route alih-alih sebelumnya; `app.route_use('/admin', handler: ...)` membatasinya ke satu route. Jika aplikasi tidak menyematkan `veb.Middleware[Context]`, kompiler melaporkan `` unknown method or field: `App.use` ``.

### File statis

Sematkan `veb.StaticHandler` dan mount sebuah direktori:

```v no_run
import veb

struct App {
	veb.StaticHandler
}

struct Context {
	veb.Context
}

@['/']
fn (app App) index(mut ctx Context) veb.Result {
	return ctx.text('Static file server')
}

fn main() {
	mut app := &App{}
	app.mount_static_folder_at('public', '/assets') or {
		eprintln('cannot serve assets: ${err}')
		return
	}
	veb.run[App, Context](mut app, 8080)
}
```

`public/style.css` lalu disajikan di `/assets/style.css`. `handle_static('public', false)` me-mount folder itu dengan namanya sendiri (`/public/...`), dan memberi `true` me-mount-nya di akar situs. Keduanya mengembalikan Result karena direktorinya harus ada dan bisa dibaca.

### Template

Template V dikompilasi, bukan diinterpretasi. `$tmpl` membaca file saat kompilasi dan mengubahnya menjadi kode, jadi template yang rusak adalah error kompiler:

```v ignore
struct Page {
	title string
	body  string
}

@['/page']
fn (app App) page(mut ctx Context) veb.Result {
	page := Page{
		title: 'My Page'
		body:  'Welcome to Veb templates!'
	}
	return ctx.html($tmpl('templates/page.html', page))
}
```

```v ignore
<h1>@page.title</h1>
<p>@page.body</p>
```

Di dalam template, `@page.title` membaca field struct yang diberikan ke `$tmpl`. File template harus ada ketika program dikompilasi; itulah sebabnya contoh ini ditandai `v ignore` di buku ini - potongan ini tidak punya file template sendiri. Ketika halaman tidak butuh file template, `ctx.html('<h1>Hello</h1>')` menulis HTML langsung.

## Menyelam lebih dalam

### State aplikasi dan state request

`App` dibagi oleh setiap request, jadi ia tempat untuk state berumur panjang. Receiver handler menentukan cara mengaksesnya: `fn (app App)` mendapat salinan struct (murah untuk struct kecil), `fn (app &App)` membacanya lewat referensi, dan `fn (mut app App)` memungkinkan handler mengubahnya. `Context` berlaku per request: taruh di sana nilai yang milik satu request, seperti pengguna yang sudah didekode atau form yang sudah di-parse.

### Pencocokan route

Route yang lebih spesifik menang atas yang kurang spesifik. Dengan `/priority/static` dan `/priority/:name` sama-sama didefinisikan, `/priority/static` menuju route statis dan `/priority/other` menuju route parameter. `:path...` di akhir mencocokkan sisa URL, termasuk garis miring di depan:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` datang sebagai `path == '/a/b/c'`. Request yang tidak cocok dengan route mana pun mendapat halaman 404 veb; `ctx.not_found()` mengirimnya sendiri dari route catch-all.

### Handler yang bisa gagal

Handler boleh mengembalikan `!veb.Result`. Mengembalikan error mengirim respons error: `500` dengan content type JSON secara default, status yang Anda atur dengan `ctx.res.set_status` jika Anda mengaturnya lebih dulu, dan status yang dibawa error ketika ia punya satu - file yang tidak ada yang dibaca dengan `os.read_file` menjawab `404`.

```v no_run
import os
import veb

struct App {}

struct Context {
	veb.Context
}

@['/read/:path']
fn (app App) read_file(mut ctx Context, path string) !veb.Result {
	content := os.read_file(path)!
	return ctx.text(content)
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`!` pada `os.read_file(path)` meneruskan kegagalan ke veb; tidak ada blok `or` di handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` adalah bentuk singkat: ia memanggil `run_at` dan panic jika server tidak bisa dimulai. `veb.run_at` menerima `RunParams` bernama dan mengembalikan Result, sehingga Anda bisa menangani port yang sibuk sendiri:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Respons secara detail

`veb.Result` adalah struct penanda buram: handler mengisi `ctx.res` (sebuah `http.Response`), biasanya melalui `ctx.text()` dan kawan-kawan, lalu mengembalikannya.

| Panggilan | Efek |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, body `s` |
| `ctx.html(s)` | 200, `text/html`, body `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Kirim file dengan content type yang ditebak |
| `ctx.no_content()` | 204 tanpa body |
| `ctx.redirect(url, typ: .see_other)` | 303 ke `url` (tipe lain: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Ubah status responsnya |
| `ctx.set_header(.content_type, 'text/csv')` | Atur header standar |
| `ctx.set_custom_header('X-Id', '7') or {}` | Atur header apa pun |
| `ctx.set_cookie(http.Cookie{ ... })` | Tambahkan header `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Baca cookie dari request |

### Konkurensi dan server

`veb.run` memblokir, jadi apa pun yang harus berjalan bersama server harus dimulai sebelum itu - atau di middleware atau handler. Handler sendiri bisa memakai alat konkurensi dari bab sebelumnya: mulai pekerjaan latar belakang dengan `spawn`, bagikan state aplikasi dengan hati-hati, dan ingat bahwa `App` dibagi antar request sementara `Context` tidak.

## Kesalahan umum

| Kesalahan | Yang terjadi | Perbaikan |
|---|---|---|
| `Context` tidak menyematkan `veb.Context` | Compile error tentang tipe context yang tidak didukung | Sematkan `veb.Context` |
| Mendaftarkan middleware tanpa menyematkan `veb.Middleware[Context]` | Compile error: unknown method `App.use` | Sematkan struct middleware |
| Memulai server tanpa `veb.run` | Program dikompilasi, tidak melakukan apa pun, keluar | Panggil `veb.run[App, Context](mut app, port)` |
| Membaca nilai query yang tidak ada tanpa `or` | Anda mendapat nilai nol map (`''`), bukan error | Pakai `ctx.query['q'] or { default }` |
| Parameter path dengan tipe salah | `400 Bad Request` saat runtime | Pakai `string`, integer, atau `bool` |
| Mengira file di blok `v` menjalankan server | Bloknya akan memblokir selamanya | Tandai contoh server `v no_run` |
| Me-mount direktori yang tidak ada | `mount_static_folder_at` mengembalikan error | Tangani cabang `or` |

## Referensi

Atribut route:

| Atribut | Arti |
|---|---|
| `@['/path']` | Route GET di `/path` |
| `@['/path'; post]` | Hanya POST |
| `@['/path'; get; post]` | Kedua metode |
| `@[get]` | Atribut metode saja, path dari nama fungsi |
| `@['/users/:id']` | Parameter path diteruskan sebagai argumen |
| `@['/:path...']` | Parameter catch-all |

Anggota Context:

| Anggota | Tipe / kegunaan |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` parameter URL |
| `ctx.form` | `map[string]string` field form yang sudah didekode |
| `ctx.files` | File yang diunggah |
| `ctx.text/html/json/file/no_content` | Bangun responsnya |
| `ctx.redirect` | Respons redirect |
| `ctx.ip()` | Alamat klien seperti yang dilihat server |

Struct aplikasi untuk disematkan:

| Struct | Memberi aplikasi |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Penyajian file statis |

## Latihan

1. Tambahkan route `/hello/:name` yang menjawab `Hello, <name>!` dan route `/hello` yang menjawab `Hello, stranger!`.
2. Tulis middleware yang menghitung request di field `App` dan mengembalikan hitungannya di header `X-Request-Count`.
3. Sajikan folder `public` di `/assets`, tambahkan `index.html`, dan buat `/` redirect ke `/assets/index.html`.

## Berikutnya

[Bab 16: Interop C](ch16-c-interop.md)

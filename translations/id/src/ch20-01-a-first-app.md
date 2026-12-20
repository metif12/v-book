# Aplikasi pertama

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

## Route, parameter path dan query string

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

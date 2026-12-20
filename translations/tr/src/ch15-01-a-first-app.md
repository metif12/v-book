# İlk uygulama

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

Uygulamayı dört parça oluşturur:

- `App` tüm süreç boyunca yaşayan durumu tutar - bir veritabanı tutamacı, bir
  yapılandırma değeri, sayaçlar.
- `Context` her istek için oluşturulur ve `veb.Context` gömmelidir. İsteği,
  yanıtı ve istek başına eklediğiniz her şeyi tutar.
- Bir rota, `App` üzerinde yol nitelikli bir metottur. İşleyici
  `mut ctx Context` alır ve bir `veb.Result` döndürür.
- `veb.run[App, Context](mut app, 8080)` sunucuyu başlatır ve sonsuza kadar bloklar.

`veb.Context` gömmesini atlamak çalışma zamanı değil, derleme hatasıdır:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

## Rotalar, yol parametreleri ve sorgu string'leri

`:name` olarak yazılan bir yol parçası, aynı adlı bir işleyici argümanı olur.
Argüman bir `string`, bir tamsayı ya da bir `bool` olabilir; veb URL'deki metni
dönüştürür ve dönüşüm başarısız olduğunda `400 Bad Request` yanıtı verir.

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

`/users/42`, `user`'ı `id == 42` ile çağırır; `/users/abc` 400 alır. `/search?q=v`
sorgu değerini bir `map[string]string` olan `ctx.query`'den okur. `q` olmadan
`/search` isteği `or` dalını alır.

Yol niteliği olmayan bir metot yine de adıyla yönlendirilir: `fn (app App)
auto(...)` `/auto`'da yanıt verir.

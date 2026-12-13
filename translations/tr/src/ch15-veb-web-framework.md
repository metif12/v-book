# Bölüm 15: Veb Web Framework

`veb`, V'nin web çerçevesidir ve standart kütüphaneyle birlikte gelir. Artık vlib'in parçası olmayan eski `vweb` çerçevesinin yerini alır. Size küçük bir API'de bir rota tablosu, tipli yol parametreleri, JSON ve HTML yanıtları, middleware, statik dosya sunumu ve derleme zamanı şablonları verir. Bir uygulama bir struct'tır, bir istek bir struct'tır ve bir rota nitelikli bir metottur. Her şey, şablonlar dahil, tek bir ikili dosyaya derlenir.

Bu sayfada sunucu başlatan örnekler derlenir ama çalıştırılmaz (`v no_run`), çünkü bir sunucu durdurulana kadar bloklar.

## Temeller

### İlk uygulama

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

### Rotalar, yol parametreleri ve sorgu string'leri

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

### HTTP metotları ve formlar

Bir nitelik bir ya da daha fazla metot adlandırabilir. Metot niteliği olmayan bir
rota yalnızca `GET` isteklerine yanıt verir:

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

`POST`, `PUT` ve `PATCH` için çözülen form alanları `ctx.form` içinde ve yüklenen dosyalar `ctx.files` içindedir. Ham istek `ctx.req` üzerindedir, yani `ctx.req.method`, `ctx.req.url` ve `ctx.req.header` her zaman erişilebilirdir.

### JSON yanıtları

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

`ctx.json(value)` bir V değerini JSON olarak kodlar ve
`Content-Type: application/json` ayarlar. Yukarıdaki rotanın yanıtı derlidir:
`[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` girintili sürümüdür.

### Middleware

Middleware her rotanın etrafında (ya da seçilen rotaların etrafında) çalışır. Uygulamaya `veb.Middleware[Context]` gömün, bağlamınızı alıp `bool` döndüren bir fonksiyon yazın ve onu kaydedin:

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

Rotaya devam etmek için `true`, middleware kendi yanıtını gönderdikten sonra durmak için `false` döndürün. `app.use(handler: ..., after: true)` fonksiyonu rotadan önce değil sonra çalıştırır; `app.route_use('/admin', handler: ...)` onu bir rotayla sınırlar. Uygulama `veb.Middleware[Context]` gömmüyorsa derleyici `` unknown method or field: `App.use` `` bildirir.

### Statik dosyalar

`veb.StaticHandler` gömün ve bir dizin bağlayın:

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

`public/style.css` artık `/assets/style.css`'te sunulur. `handle_static('public', false)` klasörü kendi adı altında (`/public/...`) bağlar ve `true` geçmek onu site köküne bağlar. İkisi de bir Result döndürür çünkü dizinin var ve okunabilir olması gerekir.

### Şablonlar

V şablonları yorumlanmaz, derlenir. `$tmpl` dosyayı derleme zamanında okur ve koda dönüştürür, yani bozuk bir şablon bir derleyici hatasıdır:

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

Şablonun içinde `@page.title`, `$tmpl`'e verilen struct'ın bir alanını okur. Şablon dosyası program derlenirken var olmalıdır; bu kitapta bu örneğin `v ignore` olarak işaretlenmesinin nedeni budur - parçacığın kendi şablon dosyası yoktur. Bir sayfa şablon dosyasına ihtiyaç duymadığında `ctx.html('<h1>Hello</h1>')` HTML'i satır içi yazar.

## Derinlemesine

### Uygulama durumu ve istek durumu

`App` her istek tarafından paylaşılır, yani uzun ömürlü durum için doğru yerdir. İşleyici alıcısı ona nasıl erişileceğine karar verir: `fn (app App)` struct'ın bir kopyasını alır (küçük struct'lar için ucuz), `fn (app &App)` onu referansla okur ve `fn (mut app App)` işleyicinin onu değiştirmesine izin verir. `Context` istek başınadır: bir isteğe ait değerleri, örneğin çözülmüş bir kullanıcıyı ya da ayrıştırılmış bir formu oraya koyun.

### Rota eşleştirme

Daha özgül rotalar daha az özgül olanları yener. Hem `/priority/static` hem de `/priority/:name` tanımlıyken `/priority/static` statik rotaya gider ve `/priority/other` parametreli rotaya gider. Sondaki `:path...` URL'nin geri kalanıyla, baştaki eğik çizgi dahil, eşleşir:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` `path == '/a/b/c'` olarak gelir. Hiçbir rotanın eşleşmediği istekler veb'in 404 sayfasını alır; `ctx.not_found()` onu bir catch-all rotadan kendiniz gönderir.

### Başarısız olabilen işleyiciler

Bir işleyici `!veb.Result` döndürebilir. Bir hata döndürmek bir hata yanıtı gönderir: varsayılan olarak JSON içerik tipiyle `500`, önce ayarlarsanız `ctx.res.set_status` ile ayarladığınız durum ve hatanın taşıdığı bir durum varsa o - `os.read_file` ile okunan eksik bir dosya `404` yanıtı verir.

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

`os.read_file(path)` üzerindeki `!` başarısızlığı veb'e yayar; işleyicide `or` bloğu yoktur.

### `run` ile `run_at`

`veb.run[App, Context](mut app, port)` kısa biçimdir: `run_at`'i çağırır ve sunucu başlayamazsa panikler. `veb.run_at` adlandırılmış `RunParams` alır ve bir Result döndürür, böylece meşgul bir portu kendiniz ele alabilirsiniz:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Yanıtlar ayrıntılı olarak

Bir `veb.Result` opak bir işaretçi struct'tır: işleyici `ctx.res`'i (bir `http.Response`) genellikle `ctx.text()` ve benzerleri aracılığıyla doldurur ve onu döndürür.

| Çağrı | Etkisi |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, gövde `s` |
| `ctx.html(s)` | 200, `text/html`, gövde `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Tahmin edilen içerik tipiyle bir dosya gönder |
| `ctx.no_content()` | Gövdesiz 204 |
| `ctx.redirect(url, typ: .see_other)` | `url`'ye 303 (diğer tipler: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Yanıtın durumunu değiştir |
| `ctx.set_header(.content_type, 'text/csv')` | Standart bir başlık ayarla |
| `ctx.set_custom_header('X-Id', '7') or {}` | Herhangi bir başlık ayarla |
| `ctx.set_cookie(http.Cookie{ ... })` | Bir `Set-Cookie` başlığı ekle |
| `ctx.get_cookie('token') or { '' }` | İstekten bir çerez oku |

### Eşzamanlılık ve sunucu

`veb.run` bloklar, yani sunucunun yanında olması gereken her şey ondan önce başlatılmalıdır - ya da bir middleware ya da işleyici içinde. İşleyicilerin kendisi önceki bölümdeki eşzamanlılık araçlarını kullanabilir: arka plan işini `spawn` ile başlatın, uygulama durumunu dikkatle paylaşın ve `App`'in istekler arasında paylaşıldığını, `Context`'in ise paylaşılmadığını unutmayın.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `Context` `veb.Context` gömmüyor | Desteklenmeyen bağlam tipi hakkında derleme hatası | `veb.Context` gömün |
| `veb.Middleware[Context]` gömmadan middleware kaydetmek | Derleme hatası: unknown method `App.use` | Middleware struct'ını gömün |
| Sunucuyu `veb.run` olmadan başlatmak | Program derlenir, hiçbir şey yapmaz, çıkar | `veb.run[App, Context](mut app, port)` çağırın |
| Eksik sorgu değerini `or` olmadan okumak | Hata değil, map'in sıfır değerini (`''`) alırsınız | `ctx.query['q'] or { default }` kullanın |
| Yanlış tipte yol parametresi | Çalışma zamanında `400 Bad Request` | `string`, bir tamsayı ya da `bool` kullanın |
| Bir `v` bloğundaki dosyanın bir sunucu çalıştıracağını sanmak | Blok sonsuza kadar bloklar | Sunucu örneklerini `v no_run` işaretleyin |
| Var olmayan bir dizini bağlamak | `mount_static_folder_at` bir hata döndürür | `or` dalını ele alın |

## Başvuru

Rota nitelikleri:

| Nitelik | Anlamı |
|---|---|
| `@['/path']` | `/path`'te GET rotası |
| `@['/path'; post]` | Yalnızca POST |
| `@['/path'; get; post]` | Her iki metot |
| `@[get]` | Yalnızca metot niteliği, yol fonksiyon adından |
| `@['/users/:id']` | Argüman olarak geçen yol parametresi |
| `@['/:path...']` | Catch-all parametre |

Context üyeleri:

| Üye | Tip / kullanım |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | URL parametrelerinin `map[string]string`'i |
| `ctx.form` | Çözülmüş form alanlarının `map[string]string`'i |
| `ctx.files` | Yüklenen dosyalar |
| `ctx.text/html/json/file/no_content` | Yanıtı oluştur |
| `ctx.redirect` | Yönlendirme yanıtı |
| `ctx.ip()` | Sunucunun gördüğü istemci adresi |

Gömülecek uygulama struct'ları:

| Struct | Uygulamaya verdiği |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Statik dosya sunumu |

## Alıştırmalar

1. `Hello, <name>!` yanıtlayan bir `/hello/:name` rotası ve
   `Hello, stranger!` yanıtlayan bir `/hello` rotası ekleyin.
2. İstekleri bir `App` alanında sayan ve sayıyı `X-Request-Count` başlığında
   döndüren bir middleware yazın.
3. `public` klasörünü `/assets` altında sunun, bir `index.html` ekleyin ve `/`'i
   `/assets/index.html`'e yönlendirin.

## Sonraki

[Bölüm 16: C Birlikte Çalışma](ch16-c-interop.md)

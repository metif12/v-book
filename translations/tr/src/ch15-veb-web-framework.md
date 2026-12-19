# Bölüm 15: Veb Web Framework

`veb`, V'nin web çerçevesidir ve standart kütüphaneyle birlikte gelir. Artık vlib'in parçası olmayan eski `vweb` çerçevesinin yerini alır. Size küçük bir API'de bir rota tablosu, tipli yol parametreleri, JSON ve HTML yanıtları, middleware, statik dosya sunumu ve derleme zamanı şablonları verir. Bir uygulama bir struct'tır, bir istek bir struct'tır ve bir rota nitelikli bir metottur. Her şey, şablonlar dahil, tek bir ikili dosyaya derlenir.

Bu sayfada sunucu başlatan örnekler derlenir ama çalıştırılmaz (`v no_run`), çünkü bir sunucu durdurulana kadar bloklar.


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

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

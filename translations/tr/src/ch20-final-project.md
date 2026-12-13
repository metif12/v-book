# Bölüm 20: Final Projesi: Web Uygulaması

Bu bölüm küçük bir web uygulamasını uçtan uca inşa eder: [Veb](ch15-veb-web-framework.md) tarafından sunulan, SQLite destekli bir kullanıcı dizini. Rotaların, JSON'ın, formların, bir veritabanının ve hata yönetiminin tek bir programda buluştuğu projedir - ve kitabın geri kalanındaki alışkanlıkların sonucun ne kadar keyifli olacağına karar verdiği yer.

Uygulamanın dört rotası vardır:

- `GET /` - bir karşılama sayfası
- `GET /hello/:name` - bir yol parametresi
- `GET /users` - kullanıcı listesi JSON olarak
- `POST /users` - bir form alanından kullanıcı oluşturma

Veritabanı tek bir dosyadır, `app.db`, ilk çalıştırmada oluşturulur.

## Proje kurulumu

```bash
mkdir myapp
cd myapp
v init
```

`veb` de `db.sqlite` de V ile birlikte gelir, yani kurulacak bir şey yoktur. Oluşturulan `v.mod`'u koruyun ve `main.v`'i değiştirin.

## Veritabanı katmanı

V ORM'u struct'ları tablolara dönüştürür. `@[primary; sql: serial]`, `id`'yi otomatik artan bir birincil anahtar yapar:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Tabloyu oluşturan, ekleyen, seçen, güncelleyen ve silen tam bir program - `:memory:` onu dosya sisteminin dışında tutar:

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

Kafaya kazınacak üç kural:

- `sql db { ... }` ifadesi bir result döndürür; `!` hatayı yayar, `or { ... }`
  onu ele alır.
- `insert` bir struct sabiti değil bir değişken alır. Önce atayın.
- `db.q_int('select ...')` ORM yeterli olmadığında ham SQL kaçış kapısına ulaşır.
  O da bir result döndürür.

## Web katmanı

Veb [Bölüm 15](ch15-veb-web-framework.md) içinde ele alınır; kısa sürümü şudur: `veb.Context` gömen bir `Context` struct'ı, paylaşılan durumu tutan bir `App` struct'ı ve rota nitelikleriyle açıklanmış metotlar:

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

`veb.run` sunucuyu başlatır ve asla dönmez, bu blokların `v no_run` olarak işaretlenmesinin nedeni budur: `v -check` onları yine derler, ama birini çalıştırmak sonsuza kadar bloklardı.

Context argümanı `mut` olmalıdır - yanıt metotları onun üzerinden yazar - ve işleyici `veb.Result` döndürür, `ctx.text`, `ctx.json` ve benzerlerinin ürettiği şey budur.

## Hepsini bir araya getirme

`App` veritabanı tutamacına sahiptir, böylece her işleyici onu kullanabilir:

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

Parçaları sırayla okuyun:

- `db: sqlite.connect('app.db')!` dosyayı açar, gerekirse oluşturur. `main`
  içinde bir hata ölümcüldür, yani `!` kabul edilebilir; bir işleyicinin içinde
  değildir.
- `create table User` başlangıçta bir kez çalışır; var olan bir veritabanında
  tekrar çalıştırmak güvenlidir, yani bir yeniden başlatma taze bir dosya
  gerektirmez. Gerçek uygulamalar burada bir migration adımı büyütür, ama bu
  proje için yeterlidir.
- Bir yol parametresi normal bir fonksiyon argümanı olarak gelir: `:name`,
  `name string` olur.
- `ctx.form['name']` POST gövdesi alanını okur. Boş bir değer, veritabanı
  satırı yerine `ctx.request_error`'dan 400 yanıtı alır.
- `ctx.redirect('/users', typ: .see_other)` 303 ile yanıtlar, böylece tarayıcı
  POST'u listenin bir GET'ine çevirir.

Sunucu çalışırken rotalar şöyle yanıtlar:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Derinlemesine

**JSON struct'ın kendisidir.** `ctx.json(users)` `[]User` dilimini alan adlarını anahtar olarak kullanarak serileştirir, yani API için şekillendirilmiş bir struct API dokümantasyonudur.

**Sorgu string'leri bir map'tir.** `ctx.query` URL parametrelerini tutar -
`/search?q=v` `ctx.query['q'] == 'v'` verir - `ctx.form` ise istek gövdesini tutar. Bir GET'te `form`'a uzanmayın.

**Hatalar yanıtlardır.** `ctx.request_error(msg)` bir 400, `ctx.server_error(msg)` bir 500 gönderir ve ikisi de `veb.Result` döndürür, böylece bir işleyici onları `return` edebilir. `ctx.text` döndüren bir işleyici varsayılan olarak 200 yanıtlar.

**Tek bağlantı, çok istek.** `App` her istek tarafından paylaşılır ve `sqlite.DB` bir tutamaçtır. Onu istek başına değil `main` içinde bir kez açın ve yazmaları kısa tutun - SQLite aynı anda tek yazara izin verir.

**Ham SQL keskin bir araçtır.** ORM değerleri parametreleştirir. Bir sorguyu kullanıcı girdisiyle string olarak kurmak - `db.exec("select * from User where name = '${name}'")` - SQL enjeksiyonunun oluşma yoludur; kullanıcı verisini SQL metninin dışında tutun.

**HTML ve dosya sunma.** `ctx.html('<h1>Users</h1>')` doğrudan HTML gönderir. Gerçek sayfalar için Veb, Bölüm 15'te ele alınan `$tmpl` ile V şablonlarını destekler. CSS ve görsellerden oluşan bir dizin `app.mount_static_folder_at(dir, '/assets')` ile bağlanabilir.

**Yayına alma.** Bir V web sunucusu tek bir ikili dosyadır. Onu `-prod` ile derleyin, `app.db`'yi kalıcı bir birime koyun ve container'lar ve çapraz derlemeler için [Bölüm 21](ch21-cross-compilation-and-deployment.md) sayfasını okuyun.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Derleme hatası: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Derleme hatası: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` sonra `insert u into User` |
| Bir `sqlite` result'ını yok saymak | Derleme hatası: çağrı bir result döndürür ve ele alınmalıdır | `!` ya da `or { ... }` ekleyin |
| `create table`'ı unutmak | V paniği: `no such table: user` | Şemayı başlangıçta oluşturun |
| Bir GET'te `ctx.form` okumak | Form verisi ayarlanmamıştır | URL için `ctx.query` kullanın |
| İstek başına bir DB açmak | İstek başına bir bağlantı, paylaşılan durum yok | `App` içinde tek bir `sqlite.DB` |
| SQL'i kullanıcı girdisiyle kurmak | SQL enjeksiyonu | ORM ya da parametreler kullanın |

## Başvuru

| Parça | Biçim |
|---|---|
| Rota | Bir metodun üstünde `@['/path']` |
| Metotlu rota | `@['/path'; post]` |
| Yol parametresi | `@['/users/:id']`, işleyici argümanı `id string` |
| Uygulama | `veb.run[App, Context](mut app, port)` |
| Metin / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Hatalar | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Yönlendirme | `ctx.redirect(url, typ: .see_other)` |
| Form / sorgu | `ctx.form['name']`, `ctx.query['q']` |
| Tablo | `struct User { id int @[primary; sql: serial] ... }` |
| SQL bloğu | `sql db { select from User where id == 1 }!` |
| Ham SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## Alıştırmalar

1. Bir kullanıcıyı JSON olarak döndüren ve id yoksa 404 veren `GET /users/:id`
   ekleyin.
2. Oluşturma rotasına bir `email` form alanı ekleyin ve `@` içermeyen bir adresi
   `ctx.request_error` ile reddedin.
3. Kullanıcı listesini `ctx.html` ile bir HTML tablosu olarak işleyin ve sayfadan
   JSON uç noktasına bağlantı verin.

Artık gerçek bir tam yığın V programı inşa ettiniz: tipli bir veritabanı katmanı, bir web sunucusu ve bir API. Sonraki iki bölüm onu geri kalan yola götürür - başka makineler için ikili dosyalar derlemek ve onları hızlı yapmak.

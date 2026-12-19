# Bölüm 20: Final Projesi: Web Uygulaması

Bu bölüm küçük bir web uygulamasını uçtan uca inşa eder: [Veb](ch15-veb-web-framework.md) tarafından sunulan, SQLite destekli bir kullanıcı dizini. Rotaların, JSON'ın, formların, bir veritabanının ve hata yönetiminin tek bir programda buluştuğu projedir - ve kitabın geri kalanındaki alışkanlıkların sonucun ne kadar keyifli olacağına karar verdiği yer.

Uygulamanın dört rotası vardır:

- `GET /` - bir karşılama sayfası
- `GET /hello/:name` - bir yol parametresi
- `GET /users` - kullanıcı listesi JSON olarak
- `POST /users` - bir form alanından kullanıcı oluşturma

Veritabanı tek bir dosyadır, `app.db`, ilk çalıştırmada oluşturulur.

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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

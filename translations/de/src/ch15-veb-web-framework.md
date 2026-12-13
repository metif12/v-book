# Kapitel 15: Veb Web Framework

`veb` ist Vs Web-Framework und wird mit der Standardbibliothek ausgeliefert. Es ersetzt das ältere `vweb`-Framework, das nicht mehr Teil von vlib ist. Es bietet Ihnen eine Routentabelle, typisierte Pfadparameter, JSON- und HTML-Antworten, Middleware, das Ausliefern statischer Dateien und Templates zur Kompilierzeit in einer kleinen API. Eine App ist ein Struct, eine Anfrage ist ein Struct, und eine Route ist eine Methode mit einem Attribut. Das Ganze kompiliert zu einer einzigen Binary, Templates inklusive.

Die Beispiele auf dieser Seite, die einen Server starten, werden kompiliert, aber nicht ausgeführt (`v no_run`), weil ein Server blockiert, bis er gestoppt wird.

## Die Grundlagen

### Eine erste App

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

Vier Teile machen die App aus:

- `App` hält Zustand, der für den ganzen Prozess lebt - ein Datenbank-Handle, ein Konfigurationswert, Zähler.
- `Context` wird für jede Anfrage erzeugt und muss `veb.Context` einbetten. Er hält die Anfrage, die Antwort und alles, was Sie pro Anfrage anhängen.
- Eine Route ist eine Methode auf `App` mit einem Pfadattribut. Der Handler erhält `mut ctx Context` und gibt ein `veb.Result` zurück.
- `veb.run[App, Context](mut app, 8080)` startet den Server und blockiert für immer.

Das Weglassen der `veb.Context`-Einbettung ist ein Kompilierfehler, kein Laufzeitfehler:

```v ignore
struct Context {} // error: veb app method `index` parameter `ctx` has unsupported type `&Context`
```

### Routen, Pfadparameter und Query-Strings

Ein Pfadsegment, geschrieben `:name`, wird zu einem Handler-Argument mit demselben Namen. Das Argument kann ein `string`, eine Ganzzahl oder ein `bool` sein; veb konvertiert den Text aus der URL und antwortet mit `400 Bad Request`, wenn die Konvertierung scheitert.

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

`/users/42` ruft `user` mit `id == 42` auf; `/users/abc` bekommt ein 400. `/search?q=v` liest den Query-Wert aus `ctx.query`, einer `map[string]string`. Eine Anfrage für `/search` ohne `q` nimmt den `or`-Zweig.

Eine Methode ohne Pfadattribut wird trotzdem geroutet, nach ihrem Namen: `fn (app App) auto(...)` antwortet unter `/auto`.

### HTTP-Methoden und Formulare

Ein Attribut kann eine oder mehrere Methoden nennen. Eine Route ohne Methodenattribut beantwortet nur `GET`-Anfragen:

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

Für `POST`, `PUT` und `PATCH` liegen dekodierte Formularfelder in `ctx.form` und hochgeladene Dateien in `ctx.files`. Die rohe Anfrage steht in `ctx.req`, `ctx.req.method`, `ctx.req.url` und `ctx.req.header` sind also immer verfügbar.

### JSON-Antworten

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

`ctx.json(value)` kodiert einen V-Wert als JSON und setzt `Content-Type: application/json`. Die Antwort für die Route oben ist kompakt: `[{"id":1,"name":"Alice"},{"id":2,"name":"Bob"}]`. `ctx.json_pretty` ist die eingerückte Variante.

### Middleware

Middleware läuft um jede Route (oder um ausgewählte Routen). Betten Sie `veb.Middleware[Context]` in die App ein, schreiben Sie eine Funktion, die Ihren Kontext nimmt und `bool` zurückgibt, und registrieren Sie sie:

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

Geben Sie `true` zurück, um zur Route weiterzugehen, `false`, um zu stoppen, nachdem die Middleware ihre eigene Antwort gesendet hat. `app.use(handler: ..., after: true)` führt die Funktion nach der Route statt davor aus; `app.route_use('/admin', handler: ...)` beschränkt sie auf eine Route. Wenn die App `veb.Middleware[Context]` nicht einbettet, meldet der Compiler `` unknown method or field: `App.use` ``.

### Statische Dateien

Betten Sie `veb.StaticHandler` ein und mounten Sie ein Verzeichnis:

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

`public/style.css` wird dann unter `/assets/style.css` ausgeliefert. `handle_static('public', false)` mountet den Ordner unter seinem eigenen Namen (`/public/...`), und `true` übergeben mountet ihn im Site-Root. Beide geben ein Result zurück, weil das Verzeichnis existieren und lesbar sein muss.

### Templates

V-Templates werden kompiliert, nicht interpretiert. `$tmpl` liest die Datei zur Kompilierzeit und macht Code daraus, ein kaputtes Template ist also ein Compilerfehler:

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

Innerhalb des Templates liest `@page.title` ein Feld des Structs, das an `$tmpl` übergeben wurde. Die Templatedatei muss beim Kompilieren des Programms existieren; deshalb ist dieses Beispiel in diesem Buch als `v ignore` markiert - der Ausschnitt hat keine eigene Templatedatei. Wenn eine Seite keine Templatedatei braucht, schreibt `ctx.html('<h1>Hello</h1>')` das HTML inline.

## Tiefer gehen

### App-Zustand und Anfrage-Zustand

`App` wird von jeder Anfrage geteilt, ist also der Ort für langlebigen Zustand. Der Handler-Receiver entscheidet, wie darauf zugegriffen wird: `fn (app App)` bekommt eine Kopie des Structs (billig bei kleinen Structs), `fn (app &App)` liest es per Referenz, und `fn (mut app App)` lässt den Handler es ändern. `Context` gilt pro Anfrage: Legen Sie dort Werte ab, die zu einer Anfrage gehören, etwa einen dekodierten Benutzer oder ein geparstes Formular.

### Routen-Matching

Spezifischere Routen gewinnen gegen weniger spezifische. Sind sowohl `/priority/static` als auch `/priority/:name` definiert, geht `/priority/static` an die statische Route und `/priority/other` an die Parameter-Route. Ein abschließendes `:path...` trifft den Rest der URL, einschließlich des führenden Slashes:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` kommt als `path == '/a/b/c'` an. Anfragen, die keine Route trifft, bekommen vebs 404-Seite; `ctx.not_found()` sendet sie selbst aus einer Catch-all-Route.

### Handler, die scheitern können

Ein Handler darf `!veb.Result` zurückgeben. Einen Fehler zurückzugeben sendet eine Fehlerantwort: standardmäßig `500` mit JSON-Content-Type, den Status, den Sie mit `ctx.res.set_status` gesetzt haben, wenn Sie vorher einen setzen, und einen vom Fehler getragenen Status, wenn er einen hat - eine fehlende Datei mit `os.read_file` gelesen antwortet `404`.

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

Das `!` an `os.read_file(path)` reicht den Fehlschlag an veb weiter; es gibt keinen `or`-Block im Handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` ist die Kurzform: Es ruft `run_at` auf und panikt, wenn der Server nicht starten kann. `veb.run_at` nimmt benannte `RunParams` und gibt ein Result zurück, Sie können einen belegten Port also selbst behandeln:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Antworten im Detail

Ein `veb.Result` ist ein undurchsichtiges Marker-Struct: Der Handler füllt `ctx.res` (eine `http.Response`) aus, meist über `ctx.text()` und Verwandte, und gibt es zurück.

| Aufruf | Wirkung |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, Body `s` |
| `ctx.html(s)` | 200, `text/html`, Body `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Eine Datei mit erratenem Content-Type senden |
| `ctx.no_content()` | 204 ohne Body |
| `ctx.redirect(url, typ: .see_other)` | 303 nach `url` (andere Typen: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Den Status der Antwort ändern |
| `ctx.set_header(.content_type, 'text/csv')` | Einen Standard-Header setzen |
| `ctx.set_custom_header('X-Id', '7') or {}` | Einen beliebigen Header setzen |
| `ctx.set_cookie(http.Cookie{ ... })` | Einen `Set-Cookie`-Header hinzufügen |
| `ctx.get_cookie('token') or { '' }` | Ein Cookie aus der Anfrage lesen |

### Nebenläufigkeit und der Server

`veb.run` blockiert, alles, was parallel zum Server passieren muss, muss also davor gestartet werden - oder in einer Middleware oder einem Handler. Handler selbst können die Nebenläufigkeitswerkzeuge aus dem vorigen Kapitel verwenden: Starten Sie Hintergrundarbeit mit `spawn`, teilen Sie App-Zustand mit Vorsicht und denken Sie daran, dass `App` über Anfragen hinweg geteilt wird, `Context` nicht.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `Context` bettet `veb.Context` nicht ein | Kompilierfehler über einen nicht unterstützten Kontexttyp | `veb.Context` einbetten |
| Middleware registrieren, ohne `veb.Middleware[Context]` einzubetten | Kompilierfehler: unknown method `App.use` | Das Middleware-Struct einbetten |
| Den Server ohne `veb.run` starten | Das Programm kompiliert, tut nichts, endet | `veb.run[App, Context](mut app, port)` aufrufen |
| Einen fehlenden Query-Wert ohne `or` lesen | Sie bekommen den Nullwert der Map (`''`), keinen Fehler | `ctx.query['q'] or { default }` verwenden |
| Pfadparameter vom falschen Typ | `400 Bad Request` zur Laufzeit | `string`, eine Ganzzahl oder `bool` verwenden |
| Annehmen, dass eine Datei in einem `v`-Block einen Server startet | Der Block würde für immer blockieren | Server-Beispiele als `v no_run` markieren |
| Ein Verzeichnis mounten, das nicht existiert | `mount_static_folder_at` gibt einen Fehler zurück | Den `or`-Zweig behandeln |

## Referenz

Routen-Attribute:

| Attribut | Bedeutung |
|---|---|
| `@['/path']` | GET-Route unter `/path` |
| `@['/path'; post]` | Nur POST |
| `@['/path'; get; post]` | Beide Methoden |
| `@[get]` | Nur-Methoden-Attribut, Pfad aus dem Funktionsnamen |
| `@['/users/:id']` | Pfadparameter, als Argument übergeben |
| `@['/:path...']` | Catch-all-Parameter |

Context-Mitglieder:

| Mitglied | Typ / Verwendung |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` der URL-Parameter |
| `ctx.form` | `map[string]string` der dekodierten Formularfelder |
| `ctx.files` | Hochgeladene Dateien |
| `ctx.text/html/json/file/no_content` | Die Antwort bauen |
| `ctx.redirect` | Redirect-Antwort |
| `ctx.ip()` | Client-Adresse, wie der Server sie sieht |

App-Structs zum Einbetten:

| Struct | Gibt der App |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Ausliefern statischer Dateien |

## Übungen

1. Fügen Sie eine Route `/hello/:name` hinzu, die `Hello, <name>!` antwortet, und eine Route `/hello`, die `Hello, stranger!` antwortet.
2. Schreiben Sie eine Middleware, die Anfragen in einem `App`-Feld zählt und den Zähler in einem `X-Request-Count`-Header zurückgibt.
3. Liefern Sie einen Ordner `public` unter `/assets` aus, fügen Sie eine `index.html` hinzu und lassen Sie `/` auf `/assets/index.html` umleiten.

## Weiter

[Kapitel 16: C-Interop](ch16-c-interop.md)

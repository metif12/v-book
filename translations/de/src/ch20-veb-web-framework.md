# Kapitel 20: Veb Web Framework

`veb` ist Vs Web-Framework und wird mit der Standardbibliothek ausgeliefert. Es ersetzt das ältere `vweb`-Framework, das nicht mehr Teil von vlib ist. Es bietet Ihnen eine Routentabelle, typisierte Pfadparameter, JSON- und HTML-Antworten, Middleware, das Ausliefern statischer Dateien und Templates zur Kompilierzeit in einer kleinen API. Eine App ist ein Struct, eine Anfrage ist ein Struct, und eine Route ist eine Methode mit einem Attribut. Das Ganze kompiliert zu einer einzigen Binary, Templates inklusive.

Die Beispiele auf dieser Seite, die einen Server starten, werden kompiliert, aber nicht ausgeführt (`v no_run`), weil ein Server blockiert, bis er gestoppt wird.


## In diesem Kapitel

- [Eine erste App](ch20-01-a-first-app.md)
- [Requests und Responses](ch20-02-requests-and-responses.md)
- [Middleware und statische Dateien](ch20-03-middleware-and-static-files.md)
- [Templates](ch20-04-templates.md)
- [Dependency Injection](ch20-05-dependency-injection.md)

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

[Chapter 21: ORM and Databases](ch21-orm.md)

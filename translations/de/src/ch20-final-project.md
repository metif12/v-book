# Kapitel 20: Abschlussprojekt: Webanwendung

Dieses Kapitel baut eine kleine Webanwendung von Anfang bis Ende: ein Benutzerverzeichnis, ausgeliefert von [Veb](ch15-veb-web-framework.md), gestützt auf SQLite. Es ist das Projekt, in dem Routing, JSON, Formulare, eine Datenbank und Fehlerbehandlung in einem Programm zusammentreffen - und in dem die Gewohnheiten aus dem Rest des Buchs entscheiden, wie angenehm das Ergebnis ist.

Die App hat vier Routen:

- `GET /` - eine Willkommensseite
- `GET /hello/:name` - ein Pfadparameter
- `GET /users` - die Benutzerliste als JSON
- `POST /users` - einen Benutzer aus einem Formularfeld anlegen

Die Datenbank ist eine einzige Datei, `app.db`, die beim ersten Lauf erzeugt wird.

## Projekt-Setup

```bash
mkdir myapp
cd myapp
v init
```

`veb` und `db.sqlite` werden beide mit V ausgeliefert, es ist also nichts zu installieren. Behalten Sie die erzeugte `v.mod` und ersetzen Sie `main.v`.

## Die Datenbankschicht

Das V-ORM verwandelt Structs in Tabellen. `@[primary; sql: serial]` macht `id` zu einem automatisch hochzählenden Primärschlüssel:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Ein vollständiges Programm, das die Tabelle erzeugt, einfügt, auswählt, aktualisiert und löscht - `:memory:` hält es aus dem Dateisystem heraus:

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

Drei Regeln zum Einbrennen:

- Der Ausdruck `sql db { ... }` gibt ein Result zurück; `!` reicht den Fehler weiter, `or { ... }` behandelt ihn.
- `insert` nimmt eine Variable, kein Struct-Literal. Weisen Sie zuerst zu.
- `db.q_int('select ...')` erreicht die rohe SQL-Notausstiegsluke, wenn das ORM nicht reicht. Es gibt ebenfalls ein Result zurück.

## Die Web-Schicht

Veb wird in [Kapitel 15](ch15-veb-web-framework.md) behandelt; die Kurzfassung ist ein `Context`-Struct, das `veb.Context` einbettet, ein `App`-Struct, das geteilten Zustand hält, und Methoden mit Routen-Attributen:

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

`veb.run` startet den Server und kehrt nie zurück, deshalb sind diese Blöcke als `v no_run` markiert: `v -check` kompiliert sie trotzdem, aber einen auszuführen würde für immer blockieren.

Das Kontext-Argument muss `mut` sein - die Antwortmethoden schreiben hindurch - und der Handler gibt `veb.Result` zurück, was `ctx.text`, `ctx.json` und Verwandte erzeugen.

## Alles zusammenfügen

Die `App` besitzt das Datenbank-Handle, sodass jeder Handler es verwenden kann:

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

Lesen Sie die Teile der Reihe nach:

- `db: sqlite.connect('app.db')!` öffnet die Datei und erzeugt sie bei Bedarf. In `main` ist ein Fehler fatal, `!` ist also akzeptabel; innerhalb eines Handlers ist es das nicht.
- `create table User` läuft einmal beim Start; es erneut auf einer bestehenden Datenbank auszuführen ist sicher, ein Neustart braucht also keine frische Datei. Echte Apps bauen hier einen Migrationsschritt ein, aber für das Projekt reicht das.
- Ein Pfadparameter kommt als normales Funktionsargument an: `:name` wird zu `name string`.
- `ctx.form['name']` liest das Feld des POST-Bodys. Ein leerer Wert bekommt eine 400-Antwort von `ctx.request_error` statt einer Datenbankzeile.
- `ctx.redirect('/users', typ: .see_other)` antwortet mit einer 303, der Browser macht aus dem POST also ein GET der Liste.

Mit laufendem Server antworten die Routen so:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Tiefer gehen

**JSON ist das Struct.** `ctx.json(users)` serialisiert den `[]User`-Slice mit den Feldnamen als Schlüsseln, ein für die API geformtes Struct ist also die API-Dokumentation.

**Query-Strings sind eine Map.** `ctx.query` hält die URL-Parameter - `/search?q=v` ergibt `ctx.query['q'] == 'v'` - während `ctx.form` den Anfragebody hält. Greifen Sie bei einem GET nicht zu `form`.

**Fehler sind Antworten.** `ctx.request_error(msg)` sendet ein 400, `ctx.server_error(msg)` ein 500, und beide geben `veb.Result` zurück, sodass ein Handler sie `return`en kann. Ein Handler, der `ctx.text` zurückgibt, antwortet standardmäßig mit 200.

**Eine Verbindung, viele Anfragen.** `App` wird von jeder Anfrage geteilt, und `sqlite.DB` ist ein Handle. Öffnen Sie es einmal in `main` statt pro Anfrage und halten Sie Schreibvorgänge kurz - SQLite erlaubt einen Schreiber zur Zeit.

**Rohes SQL ist ein scharfes Werkzeug.** Das ORM parametrisiert Werte. Eine Query mit Benutzereingabe zusammenzubauen - `db.exec("select * from User where name = '${name}'")` - ist, wie SQL-Injection passiert; halten Sie Benutzerdaten aus dem SQL-Text heraus.

**HTML und Dateien ausliefern.** `ctx.html('<h1>Users</h1>')` sendet HTML direkt. Für echte Seiten unterstützt Veb V-Templates mit `$tmpl`, behandelt in Kapitel 15. Ein Verzeichnis mit CSS und Bildern lässt sich mit `app.mount_static_folder_at(dir, '/assets')` mounten.

**Es deployen.** Ein V-Webserver ist eine einzige Binary. Bauen Sie ihn mit `-prod`, legen Sie `app.db` auf ein persistentes Volume und lesen Sie [Kapitel 21](ch21-cross-compilation-and-deployment.md) für Container und Cross-Builds.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Kompilierfehler: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Kompilierfehler: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` dann `insert u into User` |
| Ein `sqlite`-Result ignorieren | Kompilierfehler: Der Aufruf gibt ein Result zurück und muss behandelt werden | `!` oder `or { ... }` ergänzen |
| `create table` vergessen | V-Panic: `no such table: user` | Das Schema beim Start erzeugen |
| `ctx.form` bei einem GET lesen | Es sind keine Formulardaten gesetzt | `ctx.query` für die URL verwenden |
| Eine DB pro Anfrage öffnen | Eine Verbindung pro Anfrage, ohne geteilten Zustand | Ein `sqlite.DB` in `App` |
| SQL mit Benutzereingabe bauen | SQL-Injection | Das ORM oder Parameter verwenden |

## Referenz

| Teil | Form |
|---|---|
| Route | `@['/path']` über einer Methode |
| Route mit Methode | `@['/path'; post]` |
| Pfadparameter | `@['/users/:id']`, Handler-Argument `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Text / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Fehler | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirect | `ctx.redirect(url, typ: .see_other)` |
| Formular / Query | `ctx.form['name']`, `ctx.query['q']` |
| Tabelle | `struct User { id int @[primary; sql: serial] ... }` |
| SQL-Block | `sql db { select from User where id == 1 }!` |
| Rohes SQL | `db.exec(sql)!`, `db.q_int(sql)!` |

## Übungen

1. Fügen Sie `GET /users/:id` hinzu, das einen Benutzer als JSON zurückgibt und 404, wenn die id nicht existiert.
2. Fügen Sie der Create-Route ein Formularfeld `email` hinzu und lehnen Sie eine Adresse ohne `@` mit `ctx.request_error` ab.
3. Rendern Sie die Benutzerliste als HTML-Tabelle mit `ctx.html` und verlinken Sie den JSON-Endpunkt von der Seite aus.

Sie haben jetzt ein echtes Full-Stack-V-Programm gebaut: eine typisierte Datenbankschicht, einen Webserver und eine API. Die nächsten zwei Kapitel bringen es den Rest des Wegs - Binaries für andere Maschinen bauen und sie schnell machen.

# Kapitel 20: Abschlussprojekt: Webanwendung

Dieses Kapitel baut eine kleine Webanwendung von Anfang bis Ende: ein Benutzerverzeichnis, ausgeliefert von [Veb](ch15-veb-web-framework.md), gestützt auf SQLite. Es ist das Projekt, in dem Routing, JSON, Formulare, eine Datenbank und Fehlerbehandlung in einem Programm zusammentreffen - und in dem die Gewohnheiten aus dem Rest des Buchs entscheiden, wie angenehm das Ergebnis ist.

Die App hat vier Routen:

- `GET /` - eine Willkommensseite
- `GET /hello/:name` - ein Pfadparameter
- `GET /users` - die Benutzerliste als JSON
- `POST /users` - einen Benutzer aus einem Formularfeld anlegen

Die Datenbank ist eine einzige Datei, `app.db`, die beim ersten Lauf erzeugt wird.

## In this chapter

- [Project Setup](ch20-01-project-setup.md)
- [The Database Layer](ch20-02-the-database-layer.md)
- [The Web Layer](ch20-03-the-web-layer.md)
- [Putting Them Together](ch20-04-putting-them-together.md)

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

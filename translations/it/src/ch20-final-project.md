# Capitolo 20: Progetto Finale: Applicazione Web

Questo capitolo costruisce una piccola applicazione web da capo a fondo: una directory di utenti
servita da [Veb](ch15-veb-web-framework.md), con SQLite dietro. È il
progetto in cui routing, JSON, form, un database e la gestione degli errori si incontrano in
un unico programma - e in cui le abitudini del resto del libro decidono quanto
piacevole è il risultato.

L'app ha quattro route:

- `GET /` - una pagina di benvenuto
- `GET /hello/:name` - un parametro di percorso
- `GET /users` - la lista utenti come JSON
- `POST /users` - crea un utente da un campo form

Il database è un unico file, `app.db`, creato alla prima esecuzione.

## Setup del progetto

```bash
mkdir myapp
cd myapp
v init
```

Sia `veb` sia `db.sqlite` arrivano con V, quindi non c'è nulla da installare. Tieni
il `v.mod` generato e sostituisci `main.v`.

## Lo strato database

L'ORM di V trasforma le struct in tabelle. `@[primary; sql: serial]` rende `id` una
chiave primaria auto-incrementante:

```v
import db.sqlite

struct User {
	id    int    @[primary; sql: serial]
	name  string
	email string
}
```

Un programma completo che crea la tabella, inserisce, seleziona, aggiorna e
cancella - `:memory:` lo tiene fuori dal filesystem:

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

Tre regole da imprimere:

- L'espressione `sql db { ... }` restituisce un risultato; `!` propaga l'errore,
  `or { ... }` lo gestisce.
- `insert` prende una variabile, non un letterale di struct. Assegna prima.
- `db.q_int('select ...')` raggiunge la via di fuga SQL grezza quando l'ORM
  non basta. Restituisce anch'essa un risultato.

## Lo strato web

Veb è coperto nel [Capitolo 15](ch15-veb-web-framework.md); la versione breve
è una struct `Context` che incorpora `veb.Context`, una struct `App` che contiene lo
stato condiviso, e metodi annotati con attributi di route:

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

`veb.run` avvia il server e non ritorna mai, ecco perché questi blocchi sono
marcati `v no_run`: `v -check` li compila comunque, ma eseguirne uno
bloccherebbe per sempre.

L'argomento context deve essere `mut` - i metodi di risposta scrivono attraverso
di esso - e l'handler restituisce `veb.Result`, che è ciò che producono `ctx.text`, `ctx.json`
e simili.

## Mettere tutto insieme

`App` possiede l'handle del database, così ogni handler può usarlo:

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

Leggi i pezzi in ordine:

- `db: sqlite.connect('app.db')!` apre il file, creandolo se serve. In
  `main` un errore è fatale, quindi `!` è accettabile; dentro un handler no.
- `create table User` gira una volta all'avvio; eseguirla di nuovo su un
  database esistente è sicuro, quindi un riavvio non ha bisogno di un file nuovo. Le vere app
  fanno crescere qui un passo di migrazione, ma questo basta per il progetto.
- Un parametro di percorso arriva come normale argomento di funzione: `:name` diventa
  `name string`.
- `ctx.form['name']` legge il campo del corpo POST. Un valore vuoto ottiene una
  risposta 400 da `ctx.request_error` invece di una riga nel database.
- `ctx.redirect('/users', typ: .see_other)` risponde con un 303, così il
  browser trasforma il POST in un GET della lista.

Con il server in esecuzione, le route rispondono così:

```console
GET /hello/V
Hello, V!

GET /users
[]

POST /users   (form field name=Alice)

GET /users
[{"id":1,"name":"Alice","email":""}]
```

## Approfondimento

**Il JSON è la struct.** `ctx.json(users)` serializza la slice `[]User` con
i nomi dei campi come chiavi, quindi una struct modellata per l'API è la
documentazione dell'API.

**Le query string sono una mappa.** `ctx.query` contiene i parametri URL -
`/search?q=v` dà `ctx.query['q'] == 'v'` - mentre `ctx.form` contiene il
corpo della richiesta. Non ricorrere a `form` su un GET.

**Gli errori sono risposte.** `ctx.request_error(msg)` invia un 400,
`ctx.server_error(msg)` un 500, ed entrambi restituiscono `veb.Result` così un handler può
restituirli con `return`. Un handler che restituisce `ctx.text` risponde 200 per impostazione predefinita.

**Una connessione, molte richieste.** `App` è condiviso da ogni richiesta, e
`sqlite.DB` è un handle. Aprilo una volta in `main` invece che per
richiesta, e tieni corte le scritture - SQLite permette un solo scrittore alla volta.

**L'SQL grezzo è uno strumento affilato.** L'ORM parametrizza i valori. Costruire
una query stringa con input utente - `db.exec("select * from User where name = '${name}'")`
- è come avviene l'SQL injection; tieni i dati utente fuori dal testo SQL.

**Servire HTML e file.** `ctx.html('<h1>Users</h1>')` invia HTML direttamente.
Per vere pagine, Veb supporta i template V con `$tmpl`, coperto nel Capitolo 15.
Una directory di CSS e immagini si può montare con
`app.mount_static_folder_at(dir, '/assets')`.

**Distribuirlo.** Un server web V è un singolo binario. Compilalo con `-prod`,
metti `app.db` su un volume persistente, e leggi
il [Capitolo 21](ch21-cross-compilation-and-deployment.md) per container e
build incrociate.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `fn (mut app App) index(ctx Context)` | Errore di compilazione: `veb app method index must declare context parameter ctx as mutable` | `mut ctx Context` |
| `insert User{...} into User` | Errore di compilazione: `ORM insert requires a variable; assign the struct literal to a variable first` | `u := User{...}` poi `insert u into User` |
| Ignorare un risultato di `sqlite` | Errore di compilazione: la chiamata restituisce un risultato e va gestita | Aggiungi `!` o `or { ... }` |
| Dimenticare `create table` | V panic: `no such table: user` | Crea lo schema all'avvio |
| Leggere `ctx.form` su un GET | Nessun dato form è impostato | Usa `ctx.query` per l'URL |
| Aprire un DB per richiesta | Una connessione per richiesta, senza stato condiviso | Un `sqlite.DB` in `App` |
| Costruire SQL con input utente | SQL injection | Usa l'ORM, o i parametri |

## Riferimento

| Pezzo | Forma |
|---|---|
| Route | `@['/path']` sopra un metodo |
| Route con metodo | `@['/path'; post]` |
| Parametro di percorso | `@['/users/:id']`, argomento handler `id string` |
| App | `veb.run[App, Context](mut app, port)` |
| Testo / HTML / JSON | `ctx.text(s)`, `ctx.html(s)`, `ctx.json(v)` |
| Errori | `ctx.request_error(msg)`, `ctx.server_error(msg)` |
| Redirect | `ctx.redirect(url, typ: .see_other)` |
| Form / query | `ctx.form['name']`, `ctx.query['q']` |
| Tabella | `struct User { id int @[primary; sql: serial] ... }` |
| Blocco SQL | `sql db { select from User where id == 1 }!` |
| SQL grezzo | `db.exec(sql)!`, `db.q_int(sql)!` |

## Esercizi

1. Aggiungi `GET /users/:id` che restituisce un utente come JSON, e 404 quando l'id
   non esiste.
2. Aggiungi un campo form `email` alla route di creazione, e rifiuta un indirizzo senza
   `@` usando `ctx.request_error`.
3. Rendi la lista utenti una tabella HTML con `ctx.html`, e collega l'endpoint JSON
   dalla pagina.

Hai ora costruito un vero programma V full-stack: uno strato database tipizzato, un
server web, e un'API. I prossimi due capitoli lo portano fino in fondo -
compilando binari per altre macchine, e rendendoli veloci.

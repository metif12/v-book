# Capitolo 23: Progetto Finale: Applicazione Web

Questo capitolo costruisce una piccola applicazione web da capo a fondo: una directory di utenti
servita da [Veb](ch20-veb-web-framework.md), con SQLite dietro. È il
progetto in cui routing, JSON, form, un database e la gestione degli errori si incontrano in
un unico programma - e in cui le abitudini del resto del libro decidono quanto
piacevole è il risultato.

L'app ha quattro route:

- `GET /` - una pagina di benvenuto
- `GET /hello/:name` - un parametro di percorso
- `GET /users` - la lista utenti come JSON
- `POST /users` - crea un utente da un campo form

Il database è un unico file, `app.db`, creato alla prima esecuzione.

## In questo capitolo

- [Setup del progetto](ch23-01-project-setup.md)
- [Il livello database](ch23-02-the-database-layer.md)
- [Il livello web](ch23-03-the-web-layer.md)
- [Mettere tutto insieme](ch23-04-putting-them-together.md)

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
Per vere pagine, Veb supporta i template V con `$tmpl`, coperto nel Capitolo 20.
Una directory di CSS e immagini si può montare con
`app.mount_static_folder_at(dir, '/assets')`.

**Distribuirlo.** Un server web V è un singolo binario. Compilalo con `-prod`,
metti `app.db` su un volume persistente, e leggi
il [Capitolo 18](ch18-cross-compilation-and-deployment.md) per container e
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

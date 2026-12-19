# Capitolo 15: Framework Web Veb

`veb` è il framework web di V, distribuito con la libreria standard. Sostituisce il
vecchio framework `vweb`, che non fa più parte di vlib. Ti dà una
tabella di route, parametri di percorso tipizzati, risposte JSON e HTML, middleware, servizio di
file statici, e template a tempo di compilazione in una piccola API. Un'app è una struct, una
richiesta è una struct, e una route è un metodo con un attributo. Il tutto
compila in un singolo binario, template inclusi.

Gli esempi in questa pagina che avviano un server sono compilati ma non eseguiti
(`v no_run`), perché un server blocca finché non viene fermato.


## In this chapter

- [A First App](ch15-01-a-first-app.md)
- [Requests and Responses](ch15-02-requests-and-responses.md)
- [Middleware and Static Files](ch15-03-middleware-and-static-files.md)
- [Templates](ch15-04-templates.md)
- [Dependency Injection](ch15-05-dependency-injection.md)

## Approfondimento

### Stato dell'app e stato della richiesta

`App` è condiviso da ogni richiesta, quindi è il posto per lo stato di lunga durata. Il
receiver dell'handler decide come vi si accede: `fn (app App)` ottiene una copia della
struct (economica per struct piccole), `fn (app &App)` la legge per riferimento, e
`fn (mut app App)` permette all'handler di cambiarla. `Context` è per richiesta: metti
lì i valori che appartengono a una richiesta, come un utente decodificato o un
form parsato.

### Corrispondenza delle route

Le route più specifiche vincono su quelle meno specifiche. Con entrambe `/priority/static`
e `/priority/:name` definite, `/priority/static` va alla route statica e
`/priority/other` va alla route con parametro. Un `:path...` finale corrisponde al
resto dell'URL, slash iniziale incluso:

```v ignore
@['/:path...']
fn (app App) wildcard(mut ctx Context, path string) veb.Result {
	return ctx.text('URL path = ${path}')
}
```

`/a/b/c` arriva come `path == '/a/b/c'`. Le richieste che nessuna route corrisponde ottengono la
pagina 404 di veb; `ctx.not_found()` la invia tu stesso da una route catch-all.

### Handler che possono fallire

Un handler può restituire `!veb.Result`. Restituire un errore invia una
risposta di errore: `500` con content type JSON per impostazione predefinita, lo status che hai
impostato con `ctx.res.set_status` se ne hai impostato uno prima, e uno status portato dall'errore
quando ne ha uno - un file mancante letto con `os.read_file` risponde `404`.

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

Il `!` su `os.read_file(path)` propaga il fallimento a veb; non c'è un
blocco `or` nell'handler.

### `run` versus `run_at`

`veb.run[App, Context](mut app, port)` è la forma breve: chiama `run_at` e
va in panic se il server non può partire. `veb.run_at` prende `RunParams` con nome e
restituisce un Result, così puoi gestire tu una porta occupata:

```v ignore
veb.run_at[App, Context](mut app,
	host: '127.0.0.1'
	port: 8080
) or { panic(err) }
```

### Le risposte in dettaglio

Un `veb.Result` è una struct marcatore opaca: l'handler riempie `ctx.res` (una
`http.Response`), di solito attraverso `ctx.text()` e simili, e la restituisce.

| Chiamata | Effetto |
|---|---|
| `ctx.text(s)` | 200, `text/plain`, corpo `s` |
| `ctx.html(s)` | 200, `text/html`, corpo `s` |
| `ctx.json(v)` / `ctx.json_pretty(v)` | 200, `application/json` |
| `ctx.file(path)` | Invia un file con content type indovinato |
| `ctx.no_content()` | 204 senza corpo |
| `ctx.redirect(url, typ: .see_other)` | 303 verso `url` (altri tipi: `.found`, `.moved_permanently`, `.temporary_redirect`, `.permanent_redirect`) |
| `ctx.res.set_status(.not_found)` | Cambia lo status della risposta |
| `ctx.set_header(.content_type, 'text/csv')` | Imposta un header standard |
| `ctx.set_custom_header('X-Id', '7') or {}` | Imposta un header qualsiasi |
| `ctx.set_cookie(http.Cookie{ ... })` | Aggiunge un header `Set-Cookie` |
| `ctx.get_cookie('token') or { '' }` | Legge un cookie dalla richiesta |

### Concorrenza e il server

`veb.run` blocca, quindi qualsiasi cosa debba avvenire accanto al server deve essere
avviata prima - o in un middleware o handler. Gli handler stessi possono usare
gli strumenti di concorrenza del capitolo precedente: avvia lavoro in background con
`spawn`, condividi lo stato dell'app con attenzione, e ricorda che `App` è condiviso tra le
richieste mentre `Context` no.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `Context` non incorpora `veb.Context` | Errore di compilazione su un tipo di context non supportato | Incorpora `veb.Context` |
| Registrare middleware senza incorporare `veb.Middleware[Context]` | Errore di compilazione: unknown method `App.use` | Incorpora la struct middleware |
| Avviare il server senza `veb.run` | Il programma compila, non fa nulla, esce | Chiama `veb.run[App, Context](mut app, port)` |
| Leggere un valore di query mancante senza `or` | Ottieni il valore zero della mappa (`''`), non un errore | Usa `ctx.query['q'] or { default }` |
| Parametro di percorso del tipo sbagliato | `400 Bad Request` a runtime | Usa `string`, un intero, o `bool` |
| Dare per scontato che un file in un blocco `v` esegua un server | Il blocco bloccherebbe per sempre | Marca gli esempi server `v no_run` |
| Montare una directory che non esiste | `mount_static_folder_at` restituisce un errore | Gestisci il ramo `or` |

## Riferimento

Attributi di route:

| Attributo | Significato |
|---|---|
| `@['/path']` | Route GET su `/path` |
| `@['/path'; post]` | Solo POST |
| `@['/path'; get; post]` | Entrambi i metodi |
| `@[get]` | Attributo solo metodo, percorso dal nome della funzione |
| `@['/users/:id']` | Parametro di percorso passato come argomento |
| `@['/:path...']` | Parametro catch-all |

Membri del Context:

| Membro | Tipo / uso |
|---|---|
| `ctx.req` | `http.Request` |
| `ctx.res` | `http.Response` |
| `ctx.query` | `map[string]string` dei parametri URL |
| `ctx.form` | `map[string]string` dei campi form decodificati |
| `ctx.files` | File caricati |
| `ctx.text/html/json/file/no_content` | Costruisci la risposta |
| `ctx.redirect` | Risposta di redirect |
| `ctx.ip()` | Indirizzo del client come visto dal server |

Struct dell'app da incorporare:

| Struct | Dà all'app |
|---|---|
| `veb.Middleware[Context]` | `use`, `route_use` |
| `veb.StaticHandler` | Servizio di file statici |

## Esercizi

1. Aggiungi una route `/hello/:name` che risponde `Hello, <name>!` e una route `/hello`
   che risponde `Hello, stranger!`.
2. Scrivi un middleware che conta le richieste in un campo di `App` e restituisce il
   conteggio in un header `X-Request-Count`.
3. Servi una cartella `public` su `/assets`, aggiungi un `index.html`, e fai
   reindirizzare `/` a `/assets/index.html`.

## Avanti

[Capitolo 16: Interop con C](ch16-c-interop.md)

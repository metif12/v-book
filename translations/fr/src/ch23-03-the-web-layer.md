# La couche web

Veb est couvert au [Chapitre 20](ch20-veb-web-framework.md) ; la version courte est une struct `Context` qui imbrique `veb.Context`, une struct `App` qui porte l'état partagé, et des méthodes annotées d'attributs de route :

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

`veb.run` démarre le serveur et ne rend jamais la main, c'est pourquoi ces blocs sont marqués `v no_run` : `v -check` les compile quand même, mais en exécuter un bloquerait pour toujours.

L'argument de contexte doit être `mut` - les méthodes de réponse écrivent à travers lui - et le gestionnaire renvoie `veb.Result`, ce que produisent `ctx.text`, `ctx.json` et compagnie.

# Die Web-Schicht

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

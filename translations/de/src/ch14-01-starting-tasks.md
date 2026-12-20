# Aufgaben starten

Setzen Sie `go` vor einen Funktionsaufruf, und der Aufruf läuft nebenläufig zum Rest des Programms:

```v
fn worker(id int) {
	println('worker ${id}')
}

fn main() {
	for i in 0 .. 3 {
		go worker(i)
	}
	println('main done')
}
```

`go` kehrt sofort zurück. Die Reihenfolge der Zeilen oben ist nicht fest, und das Programm kann sogar enden, bevor ein Worker etwas ausgibt. Das ist der Punkt einer Goroutine: Sie ist unabhängige Arbeit, kein Funktionsaufruf, auf den Sie sich verlassen können.

Ein `go`-Aufruf verwirft jeden Rückgabewert. Wenn Sie das Ergebnis brauchen, verwenden Sie `spawn`.

## Eine einzelne Aufgabe mit `spawn` verbinden

`spawn` startet die Funktion ebenfalls, gibt aber ein Thread-Handle zurück. `wait()` auf dem Handle blockiert, bis die Funktion fertig ist, und liefert ihren Rückgabewert:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(6)
	println(t.wait())
}
```
```output
36
```

`wait()` kann pro Handle nur einmal aufgerufen werden (ein zweiter Aufruf scheitert zur Laufzeit), und es ist, was aus einer Hintergrundaufgabe eine verbundene macht. Auch eine Closure funktioniert:

```v
fn main() {
	t := spawn fn () int {
		return 6 * 7
	}()
	println(t.wait())
}
```
```output
42
```

## Auf eine Gruppe mit `sync.WaitGroup` warten

Wenn mehrere Goroutines alle fertig sein müssen, bevor das Programm weiterläuft, verwenden Sie eine `sync.WaitGroup`. Fügen Sie dem Zähler eins hinzu, bevor Sie jede Aufgabe starten, markieren Sie sie als erledigt, wenn sie endet, und warten Sie, bis der Zähler null erreicht:

```v
import sync

fn worker(id int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	println('worker ${id} done')
}

fn main() {
	mut wg := sync.new_waitgroup()
	for i in 0 .. 3 {
		wg.add(1)
		go worker(i, mut wg)
	}
	wg.wait()
	println('all workers finished')
}
```

Das `defer` garantiert `done()` auch dann, wenn der Worker durch ein `return` früh zurückkehrt. `add` aufzurufen, nachdem `wait` begonnen hat, ist ein Bug: Das Warten kann zurückkehren, während die neue Aufgabe noch läuft.

# Lancer des tâches

Placez `go` devant un appel de fonction et l'appel s'exécute en concurrence avec le reste du programme :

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

`go` rend la main immédiatement. L'ordre des lignes ci-dessus n'est pas fixe, et le programme peut même se terminer avant qu'un worker n'affiche quoi que ce soit. C'est le but d'une goroutine : du travail indépendant, pas un appel de fonction sur lequel compter.

Un appel `go` jette toute valeur de retour. Si vous avez besoin du résultat, utilisez `spawn`.

## Rejoindre une seule tâche avec `spawn`

`spawn` démarre aussi la fonction, mais renvoie un descripteur de thread. Appeler `wait()` sur le descripteur bloque jusqu'à ce que la fonction soit finie et vous donne sa valeur de retour :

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

`wait()` ne peut être appelé qu'une fois par descripteur (un second appel échoue à l'exécution), et c'est ce qui transforme une tâche d'arrière-plan en tâche jointe. Une fermeture fonctionne aussi :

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

## Attendre un groupe avec `sync.WaitGroup`

Quand plusieurs goroutines doivent toutes finir avant que le programme continue, utilisez un `sync.WaitGroup`. Ajoutez un au compteur avant de démarrer chaque tâche, marquez-la terminée quand elle finit, et attendez que le compteur atteigne zéro :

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

Le `defer` garantit `done()` même si le worker sort tôt par un `return`. Appeler `add` après que `wait` a commencé est un bug : l'attente peut revenir alors que la nouvelle tâche tourne encore.

# Chapitre 14 : Concurrence

La plupart des programmes passent leur temps à attendre : un disque, une réponse réseau, ou un long calcul. La concurrence permet au programme de faire autre chose pendant cette attente. V vous donne trois outils pour cela :

- `go` démarre une fonction en arrière-plan et l'oublie.
- `spawn` démarre une fonction en arrière-plan et rend un descripteur sur lequel vous pouvez attendre.
- Les canaux et le module `sync` déplacent des valeurs entre les pièces en cours d'exécution et protègent la mémoire qu'elles partagent.

Ce chapitre commence par les formes simples et finit par les détails qui décident si un programme concurrent est correct ou seulement chanceux.

## Les bases

### Démarrer du travail avec `go`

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

### Rejoindre une seule tâche avec `spawn`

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

### Attendre un groupe avec `sync.WaitGroup`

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

### Canaux

Un canal est un tuyau typé entre goroutines. L'envoi utilise `<-` à gauche, la réception l'utilise à droite :

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	println(<-ch)
	println(<-ch)
}
```
```output
1
2
```

`chan int{}` n'est pas tamponné : un envoi bloque jusqu'à ce que quelqu'un reçoive. `chan int{cap: 2}` a de la place pour deux valeurs, donc les envois ci-dessus ne bloquent pas. C'est la façon classique de confier du travail à une autre goroutine :

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

La goroutine principale bloque sur `<-ch` jusqu'à ce que l'expéditeur y mette 42.

### Fermer un canal

`close()` dit qu'aucune valeur ne sera plus envoyée. Une réception depuis un canal fermé renvoie la valeur zéro de l'élément, et la branche `or` vous dit que le canal s'est fermé au lieu qu'une vraie valeur soit arrivée :

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch <- 2
	ch.close()
	for {
		x := <-ch or { break }
		println(x)
	}
	println('channel closed')
}
```
```output
1
2
channel closed
```

Ce motif `for` + `or { break }` est la façon de vider un canal en V : il n'y a pas de forme `for x in ch`.

### Envois et réceptions non bloquants

`try_push` et `try_pop` ne bloquent jamais. Ils renvoient un enum : `.success` quand l'opération a eu lieu, `.not_ready` quand le canal ne pouvait pas accepter ou fournir une valeur pour l'instant :

```v
fn main() {
	ch := chan int{cap: 1}
	println(ch.try_push(7))
	println(ch.try_push(8))
	mut out := 0
	println(ch.try_pop(mut out))
	println(out)
}
```
```output
success
not_ready
success
7
```

### Protéger l'état partagé

Deux goroutines qui écrivent la même variable sans coordination produisent une course de données : le résultat dépend du timing. Un `sync.Mutex` fait que la section de code touchant la valeur s'exécute pour une goroutine à la fois :

```v
import sync

struct Counter {
mut:
	mu    &sync.Mutex
	count int
}

fn (mut c Counter) add(n int) {
	c.mu.lock()
	c.count += n
	c.mu.unlock()
}

fn (c Counter) get() int {
	c.mu.lock()
	defer {
		c.mu.unlock()
	}
	return c.count
}

fn main() {
	mut c := &Counter{
		mu:    sync.new_mutex()
		count: 0
	}
	c.add(5)
	c.add(3)
	println(c.get())
}
```
```output
8
```

Gardez la section verrouillée courte : tout ce qu'elle contient, y compris un `println` lent, fait attendre les autres goroutines.

Quand beaucoup de goroutines lisent et peu écrivent, `sync.RwMutex` laisse les lecteurs s'exécuter en même temps tandis qu'un écrivain obtient l'accès exclusif :

```v
import sync

struct Cache {
mut:
	mu   &sync.RwMutex
	data map[string]int
}

fn (mut c Cache) set(key string, value int) {
	c.mu.lock()
	c.data[key] = value
	c.mu.unlock()
}

fn (c Cache) get(key string) int {
	c.mu.rlock()
	defer {
		c.mu.runlock()
	}
	return c.data[key]
}

fn main() {
	mut c := &Cache{
		mu:   sync.new_rwmutex()
		data: map[string]int{}
	}
	c.set('a', 1)
	c.set('b', 2)
	println(c.get('a'))
	println(c.get('b'))
}
```
```output
1
2
```

`sync.Once` est la troisième primitive du quotidien : elle exécute une fonction exactement une fois, même quand plusieurs goroutines l'appellent :

```v
import sync

fn main() {
	mut once := sync.new_once()
	once.do(fn () {
		println('runs once')
	})
	once.do(fn () {
		println('never printed')
	})
}
```
```output
runs once
```

`sync.arc` est la primitive de propriété partagée : un `Arc[T]` garde une valeur du tas en vie pendant que plusieurs propriétaires en détiennent des clones, et la libère quand le dernier est abandonné. Le compteur est mis à jour atomiquement, donc les clones peuvent traverser les frontières entre goroutines :

```v ignore
import sync.arc

struct Config {
	name string
}

fn main() {
	shared := arc.new(Config{ name: 'server' })
	copy := shared.clone()
	println(copy.get().name)       // both handles see the same value
	println(shared.strong_count()) // 2
}
```

Cela exige le mode propriété (`v -ownership run main.v`) : quand la propriété est suivie, le compilateur sait quand chaque détenteur quitte la portée et l'abandonne. Un `Weak[T]` (`shared.downgrade()`, puis `weak.upgrade()`) peut observer l'allocation sans la garder en vie. Le chapitre 18 couvre le mode propriété lui-même.

### Variables partagées

V a aussi un marqueur `shared` au niveau du langage. Une variable partagée ne peut être touchée que dans des blocs `lock` (écriture) ou `rlock` (lecture), et le compilateur l'impose :

```v
fn main() {
	shared total := 0
	lock total {
		total += 1
	}
	rlock total {
		println(total)
	}
}
```
```output
1
```

Accéder à `total` hors d'un bloc de verrou est une erreur de compilation, pas une surprise à l'exécution. Le même marqueur fonctionne sur les champs de struct :

```v
struct Account {
mut:
	balance shared i64
}

fn (mut a Account) deposit(n i64) {
	lock a.balance {
		a.balance += n
	}
}

fn (a Account) total() i64 {
	rlock a.balance {
		return a.balance
	}
}

fn main() {
	mut a := Account{}
	a.deposit(10)
	a.deposit(5)
	println(a.total())
}
```
```output
15
```

### Atomiques

Pour un seul entier ou pointeur, un verrou est plus lourd que nécessaire. `sync.stdatomic` fournit des opérations atomiques sûres entre goroutines :

```v
import sync.stdatomic

fn main() {
	mut counter := stdatomic.new_atomic(u64(0))
	counter.add(1)
	counter.add(1)
	println(counter.load())
	println(counter.compare_and_swap(2, 10))
	println(counter.load())
}
```
```output
2
true
10
```

### `select`

`select` attend sur plusieurs opérations de canal à la fois et exécute la branche prête en premier. Une branche de timeout s'écrit comme une durée :

```v
import time

fn main() {
	ch := chan int{}
	select {
		x := <-ch {
			println('got ${x}')
		}
		50 * time.millisecond {
			println('timeout')
		}
	}
}
```
```output
timeout
```

`select` peut aussi envoyer, et une branche `else` s'exécute quand rien n'est prêt :

```v
fn main() {
	a := chan int{cap: 1}
	b := chan string{}
	select {
		a <- 42 {
			println('sent ${<-a}')
		}
		x := <-b {
			println('got ${x}')
		}
		else {
			println('nothing ready')
		}
	}
}
```
```output
sent 42
```

## Pour aller plus loin

### Ce que fermer un canal fait vraiment

Après `close()`, les réceptions continuent de réussir avec la valeur zéro jusqu'à ce que le tampon soit vide, puis renvoient immédiatement la valeur zéro. La branche `or` est comment on le détecte :

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	x := <-ch
	println('received ${x}')
	println('closed: ${ch.closed}')
}
```
```output
received 0
closed: true
```

Envoyer sur un canal fermé est une panique à l'exécution (`V panic: push on closed channel`). Quand un expéditeur peut être en course avec un fermeur, utilisez la forme `or` de l'envoi :

```v
fn main() {
	ch := chan int{cap: 1}
	ch.close()
	ch <- 1 or { println('send failed: ${err}') }
	println('still running')
}
```
```output
send failed: channel closed
still running
```

`ch.closed` est une propriété lisible, et `ch.len` rapporte combien de valeurs sont en tampon.

`close()` peut aussi prendre une erreur. Les récepteurs la voient dans la branche `or`, ce qui transforme un canal en moyen de dire pourquoi un producteur s'est arrêté :

```v
fn main() {
	ch := chan int{cap: 2}
	ch <- 1
	ch.close(error('producer finished'))
	for {
		x := <-ch or {
			println('stopped: ${err}')
			break
		}
		println(x)
	}
}
```
```output
1
stopped: producer finished
```

### Règles de canaux à connaître

Les canaux V sont bidirectionnels. Il n'y a pas de types de canal en envoi seul ou en réception seule, donc ceci ne compile pas :

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Un canal n'est pas non plus itérable. C'est une erreur de compilation :

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Utilisez `for { x := <-ch or { break } }` à la place. Les canaux peuvent transporter des structs et même des valeurs de fonction :

```v
fn main() {
	ch := chan fn (){cap: 1}
	ch <- fn () {
		println('called from a channel')
	}
	f := <-ch
	f()
}
```
```output
called from a channel
```

### Les fermetures capturent explicitement

Une fermeture doit lister entre crochets chaque variable externe qu'elle utilise. Le compilateur rejette une capture implicite :

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

La correction est `fn [msg] () {`. Dans une boucle, capturez la variable de boucle pour obtenir une copie par itération :

```v
fn main() {
	mut fns := []fn ()
	for i in 0 .. 3 {
		fns << fn [i] () {
			println(i)
		}
	}
	for f in fns {
		f()
	}
}
```
```output
0
1
2
```

Capturer `i` dans la liste donne à chaque fermeture sa propre copie, donc les trois fonctions affichent `0 1 2`.

### `go`, `spawn` et les récepteurs de méthode

`go` et `spawn` fonctionnent sur des fonctions et des méthodes, mais une méthode avec un récepteur `mut` par valeur ne peut pas être démarrée ainsi :

```v ignore
struct Counter {
mut:
	n int
}

fn (mut c Counter) inc() {
	c.n++
}

fn main() {
	mut c := Counter{}
	go c.inc() // error: method in `spawn` statement cannot have non-reference mutable receiver
}
```

Utilisez un récepteur référence (`fn (c &Counter) read()`) ou passez les données explicitement. Un appel `go` jette aussi silencieusement une valeur de retour ; `spawn` est la forme qui la garde :

```v
fn work() int {
	return 1
}

fn main() {
	go work() // the 1 is thrown away
	t := spawn work()
	println(t.wait())
}
```

### Le processus se termine avec `main`

Quand `main` se termine, le processus sort, même si des goroutines tournent encore :

```v
import time

fn main() {
	go fn () {
		time.sleep(5 * time.second)
		println('never printed')
	}()
	println('main returns now')
}
```

C'est pourquoi `WaitGroup.wait()` ou `handle.wait()` comptent : sans jointure, une tâche d'arrière-plan peut être tuée à mi-travail.

### Pool de workers

Les canaux et un WaitGroup se combinent en pool de workers classique : les producteurs envoient des tâches, les workers les consomment, et fermer le canal de tâches met fin aux workers.

```v
import sync

fn worker(jobs chan int, results chan int, mut wg sync.WaitGroup) {
	defer {
		wg.done()
	}
	for {
		job := <-jobs or { break }
		results <- job * job
	}
}

fn main() {
	jobs := chan int{cap: 10}
	results := chan int{cap: 10}
	mut wg := sync.new_waitgroup()
	for _ in 0 .. 3 {
		wg.add(1)
		go worker(jobs, results, mut wg)
	}
	for i in 1 .. 6 {
		jobs <- i
	}
	jobs.close()
	wg.wait()
	results.close()
	mut sum := 0
	for {
		r := <-results or { break }
		sum += r
	}
	println(sum)
}
```

La somme est toujours 55 (`1 + 4 + 9 + 16 + 25`), mais quel worker calcule quel carré n'est pas fixe.

### Variables partagées et fermetures

Une variable `shared` ne peut pas être capturée dans une fermeture puis verrouillée là : la capture la copie, et la copie n'est plus partagée. Le compilateur dit `` `counter` must be declared as `shared` variable to be locked ``. Passez les données partagées à une fonction déclarée avec un paramètre `shared`, ou utilisez une struct protégée par mutex pour le travail entre goroutines.

### Le module `goroutines`

La bibliothèque standard fournit aussi un module `goroutines`, marqué expérimental dans son README. Il décrit un ordonnanceur GMP à la Go (goroutines multiplexées sur des threads OS), et `import goroutines` compile aux côtés de la syntaxe `go` ordinaire. Comme il est expérimental, les formes `go` et `spawn` montrées dans ce chapitre sont ce sur quoi compter.

### Trouver les courses

Sur les plateformes prises en charge, compilez avec `-race` pour tourner sous ThreadSanitizer :

```bash
v -race run main.v
```

Les compilations avec détection de courses rapportent les accès conflictuels avec des traces de pile. Elles sont plus lentes et consomment plus de mémoire, et elles ne sont pas disponibles sur toutes les cibles - `v -race` sous Windows affiche la liste des plateformes prises en charge. Utilisez-les en CI, pas comme compilation par défaut.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Croire que `main` attend `go` | Le processus peut sortir avant que la goroutine tourne | Utilisez `sync.WaitGroup` ou `spawn(...).wait()` |
| Toucher des données partagées sans verrou | Une course de données : les résultats dépendent du timing | `sync.Mutex`, ou `shared` + `lock`/`rlock` |
| Capturer une variable dans une fermeture implicitement | Erreur de compilation : must be explicitly listed as inherited variable | Écrivez `fn [x] () {` |
| `go c.inc()` sur un récepteur `mut` par valeur | Erreur de compilation : non-reference mutable receiver | Utilisez un récepteur `&T` ou passez des valeurs |
| `for x in ch` | Erreur de compilation : cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Erreur de compilation : les canaux sont bidirectionnels | Utilisez `chan T` simple |
| Envoyer sur un canal fermé sans `or` | Panique à l'exécution : push on closed channel | `ch <- v or { ... }` |
| Verrouiller une variable `shared` copiée | Erreur de compilation : la copie de fermeture n'est pas partagée | Passez-la en paramètre `shared` ou utilisez un mutex |

## Référence

| Opération | Signification |
|---|---|
| `go f()` | Démarre `f` en concurrence, jette son résultat |
| `t := spawn f()` | Démarre `f`, garde un descripteur |
| `t.wait()` | Bloque jusqu'à la fin, renvoie le résultat |
| `ch := chan T{}` | Canal non tamponné |
| `ch := chan T{cap: n}` | Canal tamponné avec de la place pour `n` valeurs |
| `ch <- v` | Envoi (bloque si plein ou non tamponné) |
| `x := <-ch` | Réception (bloque si vide) |
| `x := <-ch or { ... }` | Réception, avec une branche pour un canal fermé |
| `ch <- v or { ... }` | Envoi, avec une branche pour un canal fermé |
| `ch.close()` | Plus aucun envoi |
| `ch.closed` / `ch.len` | Indicateur de fermeture / valeurs en tampon |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Non bloquant, renvoie `.success` ou `.not_ready` |
| `select { ... }` | La première opération de canal prête l'emporte |
| `lock x { ... }` / `rlock x { ... }` | Accès exclusif / partagé à une variable `shared` |

| Élément `sync` | Usage |
|---|---|
| `sync.WaitGroup` | Attendre un groupe de tâches |
| `sync.Mutex` | Un écrivain à la fois |
| `sync.RwMutex` | Beaucoup de lecteurs ou un écrivain |
| `sync.Once` | Exécuter une fonction exactement une fois |
| `sync.stdatomic` | Opérations entières et pointeur sans verrou |

## Exercices

1. Démarrez trois goroutines qui affichent chacune leur id, joignez-les avec un `WaitGroup`, et affichez `done` ensuite.
2. Construisez un pipeline de canaux : une goroutine envoie les nombres de 1 à 10, une seconde les met au carré, et la goroutine principale additionne les résultats.
3. Écrivez un `Counter` avec un `sync.Mutex`, lancez 10 goroutines qui ajoutent chacune 1 mille fois, et vérifiez que la valeur finale est 10000. Puis retirez le verrou et voyez si le résultat est toujours 10000.

## Suivant

[Chapitre 15 : Framework Web Veb](ch15-veb-web-framework.md)

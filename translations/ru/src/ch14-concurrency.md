# Глава 14: Конкурентность

Большинство программ проводят время в ожидании: диска, ответа сети или долгого
вычисления. Конкурентность позволяет программе делать что-то другое во время ожидания.
V даёт для этого три инструмента:

- `go` запускает функцию в фоне и забывает о ней.
- `spawn` запускает функцию в фоне и возвращает дескриптор, которого можно дождаться.
- Каналы и модуль `sync` передают значения между работающими частями и
  защищают разделяемую память.

Эта глава начинается с простых форм и заканчивается деталями, которые решают,
корректна ли конкурентная программа или просто удачлива.

## Основы

### Запуск работы через `go`

Поставьте `go` перед вызовом функции, и вызов выполнится одновременно с
остальной программой:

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

`go` возвращается немедленно. Порядок строк выше не фиксирован, и
программа может даже завершиться раньше, чем worker что-нибудь напечатает. В этом и смысл
горутины: это независимая работа, а не вызов функции, на который можно полагаться.

Вызов `go` отбрасывает возвращаемое значение. Если нужен результат, используйте `spawn`.

### Присоединение одной задачи через `spawn`

`spawn` тоже запускает функцию, но возвращает дескриптор потока. Вызов `wait()`
на дескрипторе блокирует до завершения функции и даёт её возвращаемое значение:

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

`wait()` можно вызвать только один раз на дескриптор (второй вызов падает во время выполнения),
и именно он превращает фоновую задачу в присоединённую. Замыкание тоже работает:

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

### Ожидание группы через `sync.WaitGroup`

Когда несколько горутин должны все завершиться до продолжения программы, используйте
`sync.WaitGroup`. Увеличьте счётчик перед запуском каждой задачи, отметьте её выполненной,
когда задача закончится, и ждите, пока счётчик дойдёт до нуля:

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

`defer` гарантирует `done()` даже если worker выйдет раньше через
`return`. Вызов `add` после начала `wait` - баг: ожидание может вернуться,
пока новая задача ещё выполняется.

### Каналы

Канал - это типизированная труба между горутинами. Отправка использует `<-` слева,
получение - справа:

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

`chan int{}` небуферизован: отправка блокируется, пока кто-то не получит. У `chan int{cap: 2}`
есть место для двух значений, поэтому отправки выше не блокируются. Это классический
способ передать работу другой горутине:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

Главная горутина блокируется на `<-ch`, пока отправитель не положит 42.

### Закрытие канала

`close()` говорит, что больше значений не будет. Получение из закрытого канала
возвращает нулевое значение элемента, а ветвь `or` сообщает, что канал
закрылся, а не пришло настоящее значение:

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

Этот шаблон `for` + `or { break }` - способ опустошить канал в V: формы
`for x in ch` нет.

### Неблокирующие отправка и получение

`try_push` и `try_pop` никогда не блокируются. Они возвращают перечисление: `.success`, когда
операция произошла, `.not_ready`, когда канал не мог сейчас принять или выдать
значение:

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

### Защита общего состояния

Две горутины, пишущие одну переменную без координации, создают гонку данных:
результат зависит от момента времени. `sync.Mutex` заставляет участок кода,
который трогает значение, выполняться для одной горутины за раз:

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

Держите заблокированный участок коротким: всё внутри него, включая медленный
`println`, заставляет другие горутины ждать.

Когда читают многие горутины, а пишут немногие, `sync.RwMutex` позволяет читателям работать
одновременно, пока писатель получает эксклюзивный доступ:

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

`sync.Once` - третий повседневный примитив: он выполняет функцию ровно один раз,
даже когда её вызывают несколько горутин:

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

`sync.arc` - примитив совместного владения: `Arc[T]` держит одно значение в куче
живым, пока несколько владельцев хранят его клоны, и освобождает его, когда
последний отброшен. Счётчик обновляется атомарно, поэтому клоны могут пересекать
границы горутин:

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

Для этого нужен режим владения (`v -ownership run main.v`): при отслеживании владения
компилятор знает, когда каждый дескриптор покидает область видимости, и освобождает его.
`Weak[T]` (`shared.downgrade()`, затем `weak.upgrade()`) может наблюдать за
выделением, не удерживая его живым. Глава 18 посвящена самому режиму владения.

### Общие переменные

В V есть и языковой маркер `shared`. Общую переменную можно трогать только
внутри блоков `lock` (запись) или `rlock` (чтение), и компилятор это
обеспечивает:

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

Обращение к `total` вне блока блокировки - ошибка компиляции, а не сюрприз во время выполнения.
Тот же маркер работает и у полей структур:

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

### Атомарные операции

Для одного целого или указателя блокировка тяжелее, чем нужно. `sync.stdatomic`
предоставляет атомарные операции, безопасные между горутинами:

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

`select` ждёт несколько операций с каналами сразу и выполняет ветвь, которая
готова первой. Ветвь таймаута записывается как длительность:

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

`select` также может отправлять, а ветвь `else` выполняется, когда ничего не готово:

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

## Глубже

### Что на самом деле делает закрытие канала

После `close()` получения продолжают успешно возвращать нулевое значение, пока буфер
не опустеет, а затем сразу возвращают нулевое значение. Ветвь `or` - способ
это обнаружить:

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

Отправка в закрытый канал - паника во время выполнения (`V panic: push on closed
channel`). Когда отправитель может соревноваться с закрывающим, используйте `or`-форму отправки:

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

`ch.closed` - читаемое свойство, а `ch.len` сообщает, сколько значений
в буфере.

`close()` может также принимать ошибку. Получатели видят её в ветви `or`, что
превращает канал в способ сообщить, почему производитель остановился:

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

### Правила каналов, о которых стоит знать

Каналы V двунаправленные. Нет типов «только отправка» или «только получение»,
поэтому это не компилируется:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

Канал также не итерируем. Это ошибка компиляции:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

Используйте вместо этого `for { x := <-ch or { break } }`. Каналы могут нести структуры и
даже значения функций:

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

### Замыкания захватывают явно

Замыкание должно перечислить в квадратных скобках каждую внешнюю переменную, которую использует. Компилятор
отвергает неявный захват:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

Исправление - `fn [msg] () {`. Внутри цикла захватите переменную цикла, чтобы получить одну
копию на итерацию:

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

Захват `i` в списке даёт каждому замыканию собственную копию, поэтому три
функции печатают `0 1 2`.

### `go`, `spawn` и приёмники методов

`go` и `spawn` работают с функциями и методами, но метод с `mut`
приёмником-значением нельзя запустить так:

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

Используйте приёмник-ссылку (`fn (c &Counter) read()`) или передайте данные явно.
Вызов `go` также молча отбрасывает возвращаемое значение; `spawn` - форма, которая его
сохраняет:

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

### Процесс завершается вместе с `main`

Когда `main` возвращается, процесс завершается, даже если горутины ещё работают:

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

Поэтому важны `WaitGroup.wait()` или `handle.wait()`: без присоединения
фоновая задача может быть убита на полпути.

### Пул воркеров

Каналы и WaitGroup вместе дают стандартный пул воркеров: производители отправляют
задачи, воркеры их забирают, а закрытие канала задач завершает воркеров.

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

Сумма всегда 55 (`1 + 4 + 9 + 16 + 25`), но какой воркер вычисляет какой
квадрат - не фиксировано.

### Общие переменные и замыкания

Переменную `shared` нельзя захватить в замыкание и заблокировать там: захват её копирует,
и копия больше не общая. Компилятор говорит
`` `counter` must be declared as `shared` variable to be locked ``. Передавайте общие
данные в функцию, объявленную с параметром `shared`, или используйте структуру, защищённую мьютексом,
для работы между горутинами.

### Модуль `goroutines`

Стандартная библиотека также поставляет модуль `goroutines`, помеченный экспериментальным в
своём README. Он описывает планировщик GMP в стиле Go (горутины, мультиплексированные поверх
потоков ОС), и `import goroutines` компилируется рядом с обычным синтаксисом `go`.
Поскольку он экспериментальный, полагайтесь на формы `go` и `spawn`, показанные в этой
главе.

### Поиск гонок

На поддерживаемых платформах компилируйте с `-race`, чтобы запустить под ThreadSanitizer:

```bash
v -race run main.v
```

Сборки с проверкой гонок сообщают о конфликтующих обращениях со стек-трейсами. Они медленнее и
требуют больше памяти, и доступны не на каждой цели - `v -race` в
Windows выводит список поддерживаемых платформ. Используйте их в CI, а не как
сборку по умолчанию.

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| Ожидание, что `main` дождётся `go` | Процесс может завершиться раньше, чем горутина отработает | Используйте `sync.WaitGroup` или `spawn(...).wait()` |
| Обращение к общим данным без блокировки | Гонка данных: результаты зависят от момента времени | `sync.Mutex` или `shared` + `lock`/`rlock` |
| Неявный захват переменной в замыкании | Ошибка компиляции: must be explicitly listed as inherited variable | Напишите `fn [x] () {` |
| `go c.inc()` при `mut`-приёмнике-значении | Ошибка компиляции: non-reference mutable receiver | Используйте приёмник `&T` или передавайте значения |
| `for x in ch` | Ошибка компиляции: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | Ошибка компиляции: каналы двунаправленны | Используйте обычный `chan T` |
| Отправка в закрытый канал без `or` | Паника во время выполнения: push on closed channel | `ch <- v or { ... }` |
| Блокировка скопированной переменной `shared` | Ошибка компиляции: копия в замыкании не общая | Передайте её параметром `shared` или используйте мьютекс |

## Справочник

| Операция | Значение |
|---|---|
| `go f()` | Запустить `f` параллельно, отбросив результат |
| `t := spawn f()` | Запустить `f`, сохранив дескриптор |
| `t.wait()` | Блокироваться до завершения, вернуть результат |
| `ch := chan T{}` | Небуферизованный канал |
| `ch := chan T{cap: n}` | Буферизованный канал с местом на `n` значений |
| `ch <- v` | Отправить (блокируется при заполнении или без буфера) |
| `x := <-ch` | Получить (блокируется, когда пусто) |
| `x := <-ch or { ... }` | Получить с ветвью для закрытого канала |
| `ch <- v or { ... }` | Отправить с ветвью для закрытого канала |
| `ch.close()` | Больше отправок не будет |
| `ch.closed` / `ch.len` | Флаг закрытия / значения в буфере |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | Неблокирующие, возвращают `.success` или `.not_ready` |
| `select { ... }` | Побеждает первая готовая операция с каналом |
| `lock x { ... }` / `rlock x { ... }` | Эксклюзивный / общий доступ к `shared`-переменной |

| Элемент `sync` | Для чего |
|---|---|
| `sync.WaitGroup` | Ждать группу задач |
| `sync.Mutex` | Один писатель за раз |
| `sync.RwMutex` | Много читателей или один писатель |
| `sync.Once` | Выполнить функцию ровно один раз |
| `sync.stdatomic` | Безблокировочные операции над целыми и указателями |

## Упражнения

1. Запустите три горутины, каждая из которых печатает свой id, соедините их через
   `WaitGroup` и после этого напечатайте `done`.
2. Постройте конвейер каналов: одна горутина отправляет числа от 1 до 10, вторая
   возводит их в квадрат, а главная суммирует результаты.
3. Напишите `Counter` с `sync.Mutex`, запустите 10 горутин, каждая из которых добавляет 1
   тысячу раз, и проверьте, что итог равен 10000. Затем уберите блокировку и
   посмотрите, останется ли результат 10000.

## Далее

[Глава 15: Веб-фреймворк Veb](ch15-veb-web-framework.md)

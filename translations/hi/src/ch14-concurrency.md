# अध्याय 14: कॉनकरेंसी

ज़्यादातर प्रोग्राम अपना समय इंतज़ार में बिताते हैं: किसी डिस्क, नेटवर्क के जवाब, या लंबी
गणना का। कॉनकरेंसी उस इंतज़ार के दौरान प्रोग्राम को कुछ और करने देती है।
V इसके लिए तीन औज़ार देता है:

- `go` किसी फ़ंक्शन को पृष्ठभूमि में शुरू करता है और उसे भूल जाता है।
- `spawn` किसी फ़ंक्शन को पृष्ठभूमि में शुरू करता है और एक हैंडल देता है जिस पर आप इंतज़ार कर सकते हैं।
- चैनल्स और `sync` मॉड्यूल चलते हिस्सों के बीच वैल्यूज़ ले जाते हैं और
  उनकी साझा मेमोरी की रक्षा करते हैं।

यह अध्याय सरल रूपों से शुरू होकर उन ब्यौरों पर खत्म होता है जो तय करते हैं
कि कोई कॉनकरेंट प्रोग्राम सही है या बस भाग्यशाली।

## मूल बातें

### `go` से काम शुरू करना

किसी फ़ंक्शन कॉल के आगे `go` लगाएँ और वह कॉल प्रोग्राम के बाकी हिस्से के साथ समवर्ती चलती है:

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

`go` तुरंत लौट आता है। ऊपर की लाइनों का क्रम तय नहीं है, और प्रोग्राम
शायद इससे भी पहले खत्म हो जाए कि कोई worker कुछ प्रिंट करे। यही goroutine का मतलब है:
यह स्वतंत्र काम है, ऐसा फ़ंक्शन कॉल नहीं जिस पर आप निर्भर कर सकें।

`go` कॉल कोई भी रिटर्न वैल्यू छोड़ देता है। अगर नतीजा चाहिए, तो `spawn` इस्तेमाल करें।

### `spawn` से एक अकेला काम जोड़ना

`spawn` फ़ंक्शन को भी शुरू करता है, लेकिन थ्रेड हैंडल लौटाता है। हैंडल पर `wait()`
कॉल करना तब तक ब्लॉक करता है जब तक फ़ंक्शन पूरा न हो और आपको उसकी रिटर्न वैल्यू देता है:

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

`wait()` हर हैंडल पर सिर्फ़ एक बार कॉल हो सकता है (दूसरी कॉल रनटाइम पर फ़ेल होती है),
और यही पृष्ठभूमि के काम को जुड़ा हुआ बनाता है। क्लोज़र भी चलता है:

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

### `sync.WaitGroup` से एक समूह का इंतज़ार

जब कई goroutines का काम प्रोग्राम के आगे बढ़ने से पहले पूरा होना चाहिए, तो
`sync.WaitGroup` इस्तेमाल करें। हर टास्क शुरू करने से पहले काउंटर में एक जोड़ें, टास्क खत्म होने पर
उसे done चिह्नित करें, और काउंटर के शून्य होने का इंतज़ार करें:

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

`defer` गारंटी देता है कि `done()` तब भी चलेगा जब worker `return` से जल्दी लौट जाए।
`wait` शुरू होने के बाद `add` कॉल करना बग है: इंतज़ार तब भी लौट सकता है
जब नया टास्क अभी चल रहा हो।

### चैनल्स

चैनल goroutines के बीच एक टाइप्ड पाइप है। भेजना बाईं ओर `<-` से होता है,
लेना दाईं ओर से:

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

`chan int{}` अनबफ़र्ड है: भेजना तब तक ब्लॉक करता है जब तक कोई ले न ले। `chan int{cap: 2}`
में दो वैल्यूज़ की जगह है, इसलिए ऊपर के सेंड ब्लॉक नहीं करते। काम दूसरी goroutine को
देने का यह क्लासिक तरीका है:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

main goroutine `<-ch` पर ब्लॉक करता है जब तक भेजने वाला 42 न डाले।

### चैनल बंद करना

`close()` कहता है कि अब कोई वैल्यू नहीं भेजी जाएगी। बंद चैनल से लेना
एलिमेंट की ज़ीरो वैल्यू लौटाता है, और `or` ब्रांच बताती है कि असली वैल्यू आने के बजाय चैनल
बंद हो गया:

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

`for` + `or { break }` का यही पैटर्न V में चैनल खाली करने का तरीका है: कोई
`for x in ch` रूप नहीं है।

### बिना ब्लॉक होने वाले सेंड और रिसीव

`try_push` और `try_pop` कभी ब्लॉक नहीं करते। वे एक enum लौटाते हैं: `.success` जब
ऑपरेशन हो गया, `.not_ready` जब चैनल अभी वैल्यू न ले सका या न दे सका:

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

### साझा स्थिति की रक्षा

जो दो goroutines बिना तालमेल के एक ही वेरिएबल में लिखते हैं वे data
race पैदा करते हैं: नतीजा टाइमिंग पर निर्भर होता है। `sync.Mutex` उस कोड हिस्से को, जो
वैल्यू छूता है, एक बार में एक goroutine के लिए चलाता है:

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

लॉक किया हिस्सा छोटा रखें: उसके अंदर की हर चीज़, धीमा
`println` भी, दूसरी goroutines को इंतज़ार कराती है।

जब कई goroutines पढ़ें और कम लिखें, `sync.RwMutex` पाठकों को एक साथ चलने देता है
जबकि लेखक को खास पहुँच मिलती है:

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

`sync.Once` तीसरा रोज़मर्रा का प्रिमिटिव है: यह किसी फ़ंक्शन को ठीक एक बार चलाता है,
भले ही कई goroutines उसे कॉल करें:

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

`sync.arc` साझा-स्वामित्व का प्रिमिटिव है: एक `Arc[T]` एक हीप वैल्यू को तब तक जीवित रखता है जब तक कई मालिक उसके क्लोन रखे रहते हैं, और आखिरी क्लोन ड्रॉप होने पर उसे फ्री कर देता है। काउंट एटॉमिकली अपडेट होता है, इसलिए क्लोन goroutine सीमाओं के पार जा सकते हैं:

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

इसके लिए ओनरशिप मोड चाहिए (`v -ownership run main.v`): ओनरशिप ट्रैक होने पर कंपाइलर जानता है कि हर हैंडल स्कोप कब छोड़ता है और उसे ड्रॉप कर देता है। एक `Weak[T]` (`shared.downgrade()`, फिर `weak.upgrade()`) एलोकेशन को जीवित रखे बिना उसे देख सकता है। अध्याय 18 ओनरशिप मोड को खुद कवर करता है।

### साझा वेरिएबल्स

V में भाषा-स्तर का `shared` मार्कर भी है। साझा वेरिएबल को सिर्फ़
`lock` (लिखना) या `rlock` (पढ़ना) ब्लॉकों के अंदर छुआ जा सकता है, और कंपाइलर इसे लागू करता है:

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

लॉक ब्लॉक के बाहर `total` तक पहुँचना कंपाइल एरर है, रनटाइम का आश्चर्य नहीं। वही मार्कर
struct फ़ील्ड्स पर भी चलता है:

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

### Atomics

एक इंटीजर या पॉइंटर के लिए लॉक ज़रूरत से भारी है। `sync.stdatomic`
ऐसे एटॉमिक ऑपरेशन देता है जो goroutines के बीच सुरक्षित हैं:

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

`select` एक साथ कई चैनल ऑपरेशनों का इंतज़ार करता है और वह ब्रांच चलाता है जो
पहले तैयार हो। टाइमआउट ब्रांच अवधि के रूप में लिखी जाती है:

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

`select` भेज भी सकता है, और जब कुछ तैयार न हो तो `else` ब्रांच चलती है:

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

## गहराई में जाना

### चैनल बंद करने का असली मतलब

`close()` के बाद रिसीव लगातार सफल होते रहते हैं ज़ीरो वैल्यू के साथ जब तक बफ़र
खाली न हो, फिर तुरंत ज़ीरो वैल्यू लौटाते हैं। `or` ब्रांच से यह पता चलता है:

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

बंद चैनल पर भेजना रनटाइम पैनिक है (`V panic: push on closed
channel`). जब भेजने वाला और बंद करने वाला होड़ कर सकें, तो सेंड का `or` रूप इस्तेमाल करें:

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

`ch.closed` एक पढ़ने योग्य प्रॉपर्टी है, और `ch.len` बताता है कि बफ़र में कितनी वैल्यूज़ हैं।

`close()` एक एरर भी ले सकता है। रिसीवर्स उसे `or` ब्रांच में देखते हैं, जो
चैनल को यह बताने का तरीका बना देता है कि प्रोड्यूसर क्यों रुका:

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

### जानने लायक चैनल नियम

V के चैनल दो-दिशीय हैं। सिर्फ़ भेजने या सिर्फ़ लेने वाले चैनल
टाइप नहीं हैं, इसलिए यह कंपाइल नहीं होता:

```v ignore
fn sender(ch chan<- int) {
	ch <- 42
}

fn receiver(ch <-chan int) {
	println(<-ch)
}
```

चैनल इटरेबल भी नहीं है। यह कंपाइल एरर है:

```v ignore
fn main() {
	ch := chan int{}
	for x in ch {
		println(x)
	}
}
```

इसके बजाय `for { x := <-ch or { break } }` इस्तेमाल करें। चैनल structs और
फ़ंक्शन वैल्यूज़ तक ले जा सकते हैं:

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

### क्लोज़र स्पष्ट रूप से कैप्चर करते हैं

क्लोज़र को अपने इस्तेमाल किए हर बाहरी वेरिएबल को वर्ग कोष्ठकों में सूचीबद्ध करना पड़ता है।
कंपाइलर छिपे कैप्चर को रद्द कर देता है:

```v ignore
fn main() {
	msg := 'hello'
	f := fn () {
		println(msg) // error: `msg` must be explicitly listed as inherited variable
	}
	f()
}
```

समाधान है `fn [msg] () {`। लूप के अंदर, लूप वेरिएबल पकड़ें ताकि हर इटरेशन की एक
कॉपी मिले:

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

सूची में `i` पकड़ने से हर क्लोज़र को अपनी कॉपी मिलती है, इसलिए तीनों
फ़ंक्शन `0 1 2` प्रिंट करते हैं।

### `go`, `spawn`, और मेथड रिसीवर

`go` और `spawn` फ़ंक्शनों और मेथड्स पर चलते हैं, लेकिन `mut`
वैल्यू रिसीवर वाला मेथड इस तरह शुरू नहीं हो सकता:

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

रेफरेंस रिसीवर (`fn (c &Counter) read()`) इस्तेमाल करें या डेटा स्पष्ट रूप से दें।
`go` कॉल रिटर्न वैल्यू भी चुपचाप छोड़ देता है; `spawn` वह रूप है जो उसे रखता है:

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

### प्रोसेस `main` के साथ खत्म होता है

`main` लौटते ही प्रोसेस बाहर निकल जाता है, भले ही goroutines अभी चल रही हों:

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

इसलिए `WaitGroup.wait()` या `handle.wait()` मायने रखता है: बिना जोड़े, कोई
पृष्ठभूमि टास्क अपने काम के बीच में ही मार दिया जा सकता है।

### Worker pool

चैनल्स और एक WaitGroup मिलकर मानक worker pool बनाते हैं: प्रोड्यूसर
जॉब्स भेजते हैं, workers उन्हें लेते हैं, और जॉब चैनल बंद करने से workers खत्म होते हैं।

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

योग हमेशा 55 है (`1 + 4 + 9 + 16 + 25`), लेकिन कौन सा worker कौन सा
वर्ग निकालेगा, यह तय नहीं।

### साझा वेरिएबल्स और क्लोज़र्स

`shared` वेरिएबल को क्लोज़र में पकड़कर वहाँ लॉक नहीं किया जा सकता: कैप्चर उसे कॉपी कर लेता है,
और वह कॉपी अब साझा नहीं। कंपाइलर कहता है
`` `counter` must be declared as `shared` variable to be locked ``। साझा
डेटा उस फ़ंक्शन को दें जो `shared` पैरामीटर के साथ घोषित हो, या goroutines के पार के काम के लिए
mutex से सुरक्षित struct इस्तेमाल करें।

### `goroutines` मॉड्यूल

स्टैंडर्ड लाइब्रेरी में `goroutines` मॉड्यूल भी आता है, जिसे उसका README प्रयोगात्मक बताता है।
यह Go-शैली के GMP शेड्यूलर (OS थ्रेड्स पर मल्टीप्लेक्स की गई goroutines) का वर्णन करता है, और
`import goroutines` सामान्य `go`
सिंटैक्स के साथ ही कंपाइल होता है। चूँकि यह प्रयोगात्मक है, इस अध्याय में दिखाए `go` और `spawn` रूप ही
वह हैं जिन पर भरोसा करना चाहिए।

### रेस खोजना

समर्थित प्लेटफ़ॉर्मों पर, `-race` से कंपाइल करें ताकि ThreadSanitizer के नीचे चले:

```bash
v -race run main.v
```

रेस बिल्ड्स टकराते एक्सेसों को स्टैक ट्रेस के साथ रिपोर्ट करते हैं। वे धीमे हैं और
ज़्यादा मेमोरी लेते हैं, और हर टार्गेट पर उपलब्ध नहीं - Windows पर `v -race`
समर्थित प्लेटफ़ॉर्मों की सूची बताता है। उन्हें CI में इस्तेमाल करें, अपने डिफ़ॉल्ट बिल्ड के रूप में नहीं।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| `main` `go` का इंतज़ार करेगा ऐसा मानना | goroutine चलने से पहले प्रोसेस बाहर निकल सकता है | `sync.WaitGroup` या `spawn(...).wait()` इस्तेमाल करें |
| बिना लॉक साझा डेटा छूना | Data race: नतीजे टाइमिंग पर निर्भर | `sync.Mutex`, या `shared` + `lock`/`rlock` |
| क्लोज़र में वेरिएबल छिपे तौर पर पकड़ना | कंपाइल एरर: must be explicitly listed as inherited variable | `fn [x] () {` लिखें |
| `mut` वैल्यू रिसीवर पर `go c.inc()` | कंपाइल एरर: non-reference mutable receiver | `&T` रिसीवर इस्तेमाल करें या वैल्यूज़ दें |
| `for x in ch` | कंपाइल एरर: cannot index `chan T` | `for { x := <-ch or { break } }` |
| `chan<- int` / `<-chan int` | कंपाइल एरर: चैनल दो-दिशीय हैं | सादा `chan T` इस्तेमाल करें |
| बंद चैनल पर बिना `or` भेजना | रनटाइम पैनिक: push on closed channel | `ch <- v or { ... }` |
| कॉपी किए `shared` वेरिएबल को लॉक करना | कंपाइल एरर: closure कॉपी साझा नहीं है | उसे `shared` पैरामीटर के रूप में दें या mutex इस्तेमाल करें |

## रेफरेंस

| ऑपरेशन | अर्थ |
|---|---|
| `go f()` | `f` समवर्ती रूप से शुरू करें, उसका नतीजा छोड़ दें |
| `t := spawn f()` | `f` शुरू करें, हैंडल रखें |
| `t.wait()` | पूरा होने तक ब्लॉक करें, नतीजा लौटाएँ |
| `ch := chan T{}` | अनबफ़र्ड चैनल |
| `ch := chan T{cap: n}` | `n` वैल्यूज़ की जगह वाला बफ़र्ड चैनल |
| `ch <- v` | भेजें (भरा या अनबफ़र्ड हो तो ब्लॉक करता है) |
| `x := <-ch` | लें (खाली हो तो ब्लॉक करता है) |
| `x := <-ch or { ... }` | लें, बंद चैनल के लिए ब्रांच के साथ |
| `ch <- v or { ... }` | भेजें, बंद चैनल के लिए ब्रांच के साथ |
| `ch.close()` | अब कोई सेंड नहीं |
| `ch.closed` / `ch.len` | बंद का फ़्लैग / बफ़र की वैल्यूज़ |
| `ch.try_push(v)` / `ch.try_pop(mut x)` | बिना ब्लॉक के, `.success` या `.not_ready` लौटाएँ |
| `select { ... }` | पहला तैयार चैनल ऑपरेशन जीतता है |
| `lock x { ... }` / `rlock x { ... }` | `shared` वेरिएबल तक खास / साझा पहुँच |

| `sync` आइटम | किसके लिए |
|---|---|
| `sync.WaitGroup` | टास्कों के समूह का इंतज़ार |
| `sync.Mutex` | एक बार में एक लेखक |
| `sync.RwMutex` | कई पाठक या एक लेखक |
| `sync.Once` | फ़ंक्शन ठीक एक बार चलाएँ |
| `sync.stdatomic` | लॉक-मुक्त इंटीजर और पॉइंटर ऑपरेशन |

## एक्सरसाइज़

1. तीन goroutines शुरू करें जो अपना id प्रिंट करें, उन्हें
   `WaitGroup` से जोड़ें, और बाद में `done` प्रिंट करें।
2. एक चैनल पाइपलाइन बनाएँ: एक goroutine 1 से 10 तक नंबर भेजे, दूसरी
   उनका वर्ग निकाले, और main goroutine नतीजों का योग करे।
3. `sync.Mutex` वाला `Counter` लिखें, 10 goroutines चलाएँ जो हर एक हज़ार बार
   1 जोड़ें, और जाँचें कि अंतिम वैल्यू 10000 है। फिर लॉक हटाकर
   देखें कि नतीजा अब भी 10000 आता है या नहीं।

## अगला

[अध्याय 15: Veb वेब फ्रेमवर्क](ch15-veb-web-framework.md)

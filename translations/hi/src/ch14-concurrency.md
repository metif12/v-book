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


## इस अध्याय में

- [टास्क शुरू करना](ch14-01-starting-tasks.md)
- [चैनल](ch14-02-channels.md)
- [साझा स्टेट और लॉक](ch14-03-shared-state-and-locks.md)
- [एटॉमिक्स और select](ch14-04-atomics-and-select.md)
- [स्ट्रक्चर्ड कॉन्करेंसी](ch14-05-structured-concurrency.md)
- [कॉनकरेंसी](ch14-06-by-example-concurrency.md)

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

[अध्याय 15: C इंटरॉप](ch15-c-interop.md)

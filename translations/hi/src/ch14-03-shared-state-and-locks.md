# Shared State and Locks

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

## साझा वेरिएबल्स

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

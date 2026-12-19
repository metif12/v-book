# Starting Tasks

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

## `spawn` से एक अकेला काम जोड़ना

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

## `sync.WaitGroup` से एक समूह का इंतज़ार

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

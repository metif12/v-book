# एटॉमिक्स और select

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

## `select`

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

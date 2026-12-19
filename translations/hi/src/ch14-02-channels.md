# Channels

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

## चैनल बंद करना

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

## बिना ब्लॉक होने वाले सेंड और रिसीव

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

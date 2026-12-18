# कॉनकरेंसी

गोरूटीन्स, चैनल्स और शेयर्ड स्टेट। पूरी व्याख्या और सावधानियाँ [कॉनकरेंसी](ch14-concurrency.md) में हैं।

## एक गोरूटीन और एक चैनल

चैनल दोनों को सिंक करता है, इसलिए आउटपुट तय होता है:

```v
fn worker(done chan bool) {
	println('worker done')
	done <- true
}

fn main() {
	done := chan bool{}
	go worker(done)
	_ := <-done
}
```
```output
worker done
```

## spawn और wait

`spawn` रिटर्न वैल्यू रखता है; `wait()` उसे इकट्ठा करता है:

```v
fn square(n int) int {
	return n * n
}

fn main() {
	t := spawn square(7)
	println(t.wait())
}
```
```output
49
```

## एक बफ़र्ड चैनल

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

## शेयर्ड स्टेट और lock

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

`lock` राइट लॉक लेता है और `rlock` रीड लॉक; कंपाइलर `shared` वैल्यू को इनके बाहर छूने को अस्वीकार कर देता है।

## अगला

वापस [उदाहरणों के ज़रिए V](by-example-01-hello-world.md), या गहराई में [अध्याय 14: कॉनकरेंसी](ch14-concurrency.md)।

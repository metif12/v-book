# Channels

چینل گورٹینز کے درمیان ایک ٹائپ شدہ پائپ ہے۔ بھیجنے میں `<-` بائیں،
وصول کرنے میں دائیں استعمال ہوتا ہے:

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

`chan int{}` بغیر بفر ہے: بھیجنا تب تک روکتا ہے جب تک کوئی وصول نہ کرے۔ `chan int{cap: 2}`
میں دو قدروں کی جگہ ہے، اس لیے اوپر والے بھیجنے نہیں روکتے۔ یہ کام دوسری گورٹین کو دینے کا کلاسیک طریقہ ہے:

```v
fn main() {
	ch := chan int{}
	go fn (ch chan int) {
		ch <- 42
	}(ch)
	println(<-ch)
}
```

مرکزی گورٹین `<-ch` پر تب تک رکتی ہے جب تک بھیجنے والا 42 اندر نہ رکھے۔

## چینل بند کرنا

`close()` کہتا ہے کہ مزید قدریں نہیں بھیجی جائیں گی۔ بند چینل سے وصولی عنصر کی صفر قدر
واپس کرتی ہے، اور `or` شاخ بتاتی ہے کہ حقیقی قدر آنے کے بجائے چینل بند ہوا:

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

یہ `for` + `or { break }` پیٹرن V میں چینل خالی کرنے کا طریقہ ہے: کوئی
`for x in ch` شکل نہیں ہے۔

## بغیر رکاوٹ بھیجنا اور وصول کرنا

`try_push` اور `try_pop` کبھی نہیں روکتے۔ وہ ایک enum واپس کرتے ہیں: `.success` جب
عمل ہو گیا، `.not_ready` جب چینل ابھی قدر قبول یا مہیا نہ کر سکا:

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

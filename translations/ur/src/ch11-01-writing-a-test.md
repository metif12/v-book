# Writing a Test

ٹیسٹ ایسی فائل میں رہتا ہے جس کا نام `_test.v` پر ختم ہو، ایسے فنکشن میں جو
`test_` سے شروع ہو:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

فائل، یا ڈائریکٹری چلائیں:

```bash
v math_test.v
v test .
```

`_test.v` فائل اپنے الگ پروگرام کے طور پر کمپائل ہوتی ہے، اس لیے عام بلڈ پر بالکل اثر نہیں ڈالتی۔
`v test .` ڈائریکٹری درخت میں چلتا ہے اور اس کے نیچے ہر
`_test.v` فائل چلاتا ہے۔

## assert کیا پرنٹ کرتا ہے

`assert` جانچتا ہے کہ اس کا اظہار سچ ہے، اور ناکام ہونے پر پروگرام
ختم ہو جاتا ہے۔ موازنے کے دونوں طرف کی قدریں پرنٹ ہوتی ہیں، اس لیے غیر متوقع
قدر خود اپنا نام بتا دیتی ہے:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

یہ کامیاب ہوتا ہے۔ ناکام assert اظہار، دونوں قدریں، اور آپ کا پیغام رپورٹ کرتا ہے۔
`i = 1` کے ساتھ `assert i < 1, 'assertion failed for i: ${i}'` کے لیے:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

پیغام کوئی بھی اسٹرنگ اظہار ہو سکتا ہے، اس لیے یہ لوپ متغیر کو انٹرپولیت کر سکتا ہے۔

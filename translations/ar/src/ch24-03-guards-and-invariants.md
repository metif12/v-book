# الشروط الحراسة والثوابت

`$if` تعمل أثناء التصريف، و`$compile_error` تحوّل شرطاً مخالفاً
إلى فشل بناء - شكل بسيط من عقد على الكود المعمم:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## الثوابت مع assert

`assert` يعلن ثابتاً يجب أن يتحقق حيث كُتب. يُفحص
وقت التشغيل (ويُزال في بناءات `-prod`)، فهو يوثّق ويلتقط الأخطاء
عند الحدود - لكنه لا يُبرهن الثابت.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## فحص الملكية

`v -ownership` تحليل ساكن اختياري يرفض استخدام قيمة بعد
نقلها - استخدام بعد تحرير يُلتقط وقت التصريف:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

راجع [جمع القمامة](ch04-02-garbage-collection.md) للأوضاع.

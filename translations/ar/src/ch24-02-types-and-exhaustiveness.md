# Types and Exhaustiveness

enum مع `match` يجعل الحالة الناقصة خطأ تصريف:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

أضف متغيراً رابعاً فتتوقف هذه الدالة عن التصريف حتى تعالجه كل `match`.
هذا إثبات بالإنشاء: المصرِّف يرفض البرنامج الناقص.

## Options بدلاً من null

نظام الأنواع يجبر على معالجة الحالة الغائبة:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

لا توجد طريقة لاستخدام القيمة دون تقرير ماذا تعني `none`.

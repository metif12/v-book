# एरर: Option और Result

V में exceptions नहीं हैं। कोई वैल्यू या तो मौजूद है (`?T`) या कॉल विफल हुआ (`!T`), और कंपाइलर आपसे इसे हैंडल करवाता है। देखें [एरर हैंडलिंग](ch09-error-handling.md)।

## Option: ऐसी वैल्यू जो मौजूद न हो सकती है

```v
fn find(items []int, needle int) ?int {
	for i, item in items {
		if item == needle {
			return i
		}
	}
	return none
}

fn main() {
	println(find([10, 20, 30], 20) or { -1 })
	println(find([10, 20, 30], 99) or { -1 })
}
```
```output
1
-1
```

## Result: एक वैल्यू या एक एरर

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('cannot halve an odd number')
	}
	return n / 2
}

fn main() {
	println(half(10) or { 0 })
	println(half(7) or { 0 })
}
```
```output
5
0
```

## ? के साथ प्रोपेगेट करना

`!T` लौटाने वाले फ़ंक्शन के अंदर `?` विफलता को कॉल चेन में ऊपर पास कर देता है:

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('odd')
	}
	return n / 2
}

fn halve_twice(n int) !int {
	a := half(n)!
	return half(a)!
}

fn main() {
	println(halve_twice(8) or { -1 })
	println(halve_twice(7) or { -1 })
}
```
```output
2
-1
```

## एरर की जाँच

```v
fn risky(n int) !int {
	if n < 0 {
		return error('negative: ${n}')
	}
	return n
}

fn main() {
	if value := risky(-1) {
		println(value)
	} else {
		println('failed: ${err.msg()}')
	}
}
```
```output
failed: negative: -1
```

## अगला

[जेनरिक्स और कंपाइल-टाइम](by-example-08-generics-and-comptime.md)।

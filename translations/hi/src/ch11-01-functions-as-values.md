# फ़ंक्शन मान के रूप में

फ़ंक्शन टाइप उसके सिग्नेचर जैसा लिखा जाता है - `fn (int) int` मतलब "एक फ़ंक्शन
जो `int` लेता है और `int` लौटाता है":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## अनाम फ़ंक्शन

फ़ंक्शन लिटरल का कोई नाम नहीं होता:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

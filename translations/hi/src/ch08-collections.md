# अध्याय 8: कलेक्शन

## ऐरे

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums[0])
}
```
```output
[1, 2, 3, 4]
4
1
```

## मैप

```v
fn main() {
    mut ages := {
        'Alice': 30
        'Bob':   25
    }
    ages['Charlie'] = 35
    println(ages)
    println(ages['Alice'])
}
```
```output
{'Alice': 30, 'Bob': 25, 'Charlie': 35}
30
```

## स्ट्रिंग

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s[0])
    println(s.contains('World'))
    println(s.to_upper())
}
```
```output
13
72
true
HELLO, WORLD!
```

## सारांश

इस अध्याय में, आपने ऐरे, मैप, और स्ट्रिंग के बारे में सीखा। अगले अध्याय में, हम एरर हैंडलिंग का पता लगाएंगे।

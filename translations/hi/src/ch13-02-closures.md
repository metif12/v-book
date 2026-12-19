# Closures

क्लोज़र वह फ़ंक्शन है जो बाहर के वेरिएबल्स इस्तेमाल करता है। V चाहता है कि वे
`fn` के बाद वर्ग कोष्ठकों में सूचीबद्ध हों:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

कैप्चर एक **कॉपी** है। `inc` का अपना `count` है और वह उसे बढ़ाता है, इसलिए
वह 1 और 2 प्रिंट करता है - जबकि `main` में `count` अब भी 0 है। कैप्चर करना
स्थिति पीछे साझा नहीं करता।

जो क्लोज़र लौटाया जाता है वह अपनी पकड़ी कॉपी जीवित रखता है:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

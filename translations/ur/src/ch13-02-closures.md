# Closures

کلوزر وہ فنکشن ہے جو باہر کے متغیرات استعمال کرتا ہے۔ V چاہتا ہے کہ وہ
`fn` کے بعد مربع بریکٹس میں درج ہوں:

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

کیپچر ایک **کاپی** ہے۔ `inc` اپنا الگ `count` رکھتا ہے اور اسے بڑھاتا ہے، اسی لیے
یہ 1 اور 2 پرنٹ کرتا ہے - جبکہ `main` میں `count` اب بھی 0 ہے۔ کیپچر کرنا
حالت واپس شیئر نہیں کرتا۔

واپس کیا گیا کلوزر اپنی پکڑی ہوئی کاپی زندہ رکھتا ہے:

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

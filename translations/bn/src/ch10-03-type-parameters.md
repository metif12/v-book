# টাইপ প্যারামিটার

V-তে constraint সিনট্যাক্স নেই: `fn sum[T: int]` সিনট্যাক্স এরর। বদলে, যে টাইপগুলো দিয়ে ইনস্ট্যান্টিয়েট করেন তারা যা সমর্থন করে `T` তাই করতে পারে:

- অপারেটর: `>` `int`, `f64` আর `string`-এ কাজ করে, তাই `max[T]` তাদের জন্য কাজ করে। `>` ছাড়া struct ইনস্ট্যান্টিয়েশনে ফেল করে।
- মেথড: জেনেরিক ফাংশন `T`-এর উপর মেথড কল করতে পারে যদি যে প্রতিটি টাইপ দিয়ে কল হয় তার কাছে সেটি থাকে:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- রূপান্তর আর reflection: `T(0)` একটি লিটারাল রূপান্তর করে (সংখ্যাসূচক টাইপের জন্য), আর `T.name` কম্পাইল টাইমে টাইপের নাম:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- কম্পাইল-টাইম শাখা: `$if T is int` প্রতি ইনস্ট্যান্টিয়েশনে রিজলভ হয়:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

# struct সংজ্ঞায়িত করা

একটি struct সম্পর্কিত মানগুলোকে একটি নামের নিচে গোষ্ঠীবদ্ধ করে। এটি V-এর
নতুন টাইপ বানানোর উপায় যা ডেটা বহন করে, আর প্রোগ্রামের ডেটার বেশিরভাগই এই
আকৃতি নেয়। এই পৃষ্ঠায় ঘোষণাটি নিজে: ফিল্ড, লিটারাল, ডিফল্ট, আপডেট
সিনট্যাক্স, আর যে attribute-গুলো struct কীভাবে গড়া বা সাজানো হয় তা বদলায়।

## মূল বিষয়

ঘোষণায় ফিল্ড `name type` হিসেবে লেখা হয়:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

লিটারাল পজিশনালও হতে পারে - মান ঘোষণার ক্রম অনুসরণ করে - আর খালি লিটারাল
প্রতিটি বাদ দেওয়া ফিল্ড তার ডিফল্ট দিয়ে পূরণ করে:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

পজিশনাল লিটারাল সংক্ষিপ্ত, কিন্তু ফিল্ড পুনঃক্রম বা সন্নিবেশ করলে নিঃশব্দে
ভেঙে পড়ে। এক জোড়ার চেয়ে বড় যেকোনো কিছুর জন্য নামসহ ফিল্ড ব্যবহার করুন।

ফিল্ড ডিফল্টভাবে অপরিবর্তনীয়, `mut` ভেরিয়েবলের মধ্য দিয়েও। ফিল্ডে অ্যাসাইন
করতে ফিল্ডটি নিজেই `mut:`-এর নিচে (বা inline `mut` দিয়ে) ঘোষিত হতে হবে, আর
ভেরিয়েবলটিকেও `mut` হতে হবে:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## ডিফল্ট মান

ফিল্ডের ডিফল্ট ঘোষণাতেই লেখা হয় আর যখনই কোনো লিটারাল সেই ফিল্ড সেট না করে
তখনই প্রযোজ্য:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

ডিফল্ট না থাকলে ফিল্ড তার টাইপের শূন্য মান পায়: `0`, `false`, `''`,
`[]int{}` ইত্যাদি। এজন্যই `Point{}` কম্পাইল হয় যদিও এটি কোনো ফিল্ডের নাম দেয় না।

## বাধ্যতামূলক ফিল্ড

`@[required]` সেই সুবিধাটি তুলে নেয়: প্রতিটি লিটারালে ফিল্ডটি সেট করতে হবে।

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## নেস্টেড লিটারাল

যে ফিল্ডের টাইপ আরেকটি struct, সেটি আরেকটি লিটারাল দিয়ে পূরণ হয়। ভেতরের
ফিল্ডের নাম বাঁয়ে, মান ডানে:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` লিটারালের ফিল্ড নামগুলো সারিবদ্ধ করে, এজন্যই উদাহরণে কোলনগুলো একটি
কলামে দেখা যায়।

## struct আপডেট সিনট্যাক্স

`...u` `u`-এর প্রতিটি ফিল্ড নতুন লিটারালে কপি করে, তারপর এর পরে লেখা ফিল্ডগুলো
যা বদলাতে চান তা ওভাররাইড করে:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

এটি V-তে ঐচ্ছিক constructor আর্গুমেন্টের বিকল্প: সোর্স struct একঘেয়ে
ফিল্ডগুলো জোগায়, আর কলের জায়গা শুধু যা বদলায় তার নাম দেয়।

## শেষের struct আর্গুমেন্ট

`@[params]` চিহ্নিত struct শেষের লিটারাল হিসেবে পাঠানো যায়, যার নাম আর
ব্রেস বাদ দেওয়া হয়:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]` ছাড়া শেষ কলটিতে অন্তত একটি ফিল্ড লাগত:
`make_button(text: '')`। এভাবেই V ভাষায় যোগ না করেই নামসহ ও ঐচ্ছিক
আর্গুমেন্ট পায়।

## রেফারেন্স লিটারাল আর অ্যানোনিমাস struct

`&T{...}` একটি struct মান গড়ে তার রেফারেন্স দেয়; ফিল্ড অ্যাক্সেস একই
দেখায়:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

একবার ব্যবহারের জন্য struct-এর নাম লাগে না, যেমন প্যারামিটার বা ফিল্ড
টাইপ হিসেবে:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

এক-বারের আকৃতির জন্য সুবিধাজনক; আকৃতিটি পুনরায় ব্যবহার শুরু হলে তাকে নাম দিন।

## পরবর্তী

[মেথড](ch05-02-methods.md)

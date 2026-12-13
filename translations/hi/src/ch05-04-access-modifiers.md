# एक्सेस मॉडिफायर

V डिफ़ॉल्ट रूप से सब कुछ छिपा देता है। आप ठीक उतना ही खोलते हैं जितना साझा करना चाहते हैं, दो
स्तरों पर: पूरे डिक्लेरेशन, और अलग-अलग struct फ़ील्ड्स।

## डिक्लेरेशन अपने मॉड्यूल के लिए प्राइवेट होते हैं

कोई फ़ंक्शन, struct, enum, कॉन्स्टेंट या टाइप अपने ही
मॉड्यूल के अंदर दिखता है जब तक उसे `pub` चिह्नित न किया जाए:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

पब्लिक फ़ंक्शन प्राइवेट टाइप लौटा सकता है: कॉलर वैल्यू और
उसकी पब्लिक फ़ील्ड्स बिना टाइप का नाम लिए इस्तेमाल कर सकता है। मॉड्यूल कैसे बिछते हैं यह
[मॉड्यूल सिस्टम](ch07-01-module-system.md) में देखें।

## Struct फ़ील्ड्स: पाँच विकल्प

Struct फ़ील्ड्स डिफ़ॉल्ट रूप से प्राइवेट और इम्यूटेबल होती हैं। `pub` और `mut` इसे बदलते हैं,
सेक्शन हेडर के रूप में या एक फ़ील्ड से पहले इनलाइन:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

इनलाइन मॉडिफायर्स डिक्लेरेशन क्रम बनाए रखते हैं:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

इनलाइन मॉडिफायर सिर्फ़ उसी फ़ील्ड (या कॉमा से अलग समूह) पर लागू होता है; उसके बाद की
फ़ील्ड्स सेक्शन के नियमों पर लौट जाती हैं।

## हर संयोजन क्या देता है

| फ़ील्ड मॉडिफायर | वही मॉड्यूल | दूसरा मॉड्यूल |
|---|---|---|
| (कोई नहीं) | पढ़ें | कोई एक्सेस नहीं |
| `mut` | पढ़ें + लिखें | कोई एक्सेस नहीं |
| `pub` | पढ़ें | पढ़ें |
| `pub mut` | पढ़ें + लिखें | पढ़ें + लिखें |
| `__global` | पढ़ें + लिखें | पढ़ें + लिखें |

कोई फ़ील्ड तभी लिखने योग्य है जब वह `mut` या `pub mut` (या `__global`) हो:
*वेरिएबल* को `mut` घोषित करना काफ़ी नहीं। अकेला `pub` हर जगह रीड-ओनली है, अपने ही मॉड्यूल
के अंदर भी।

`__global` जान-बूझकर बदसूरत है - यह ग्लोबल-जैसा एस्केप हैच है और इसकी
सिफ़ारिश नहीं की जाती।

## एक उदाहरण

नीचे सब कुछ एक ही मॉड्यूल है, इसलिए हर फ़ील्ड पहुँच में है:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

किसी और मॉड्यूल से वही struct अलग पढ़ा जाता है:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## मेथड्स की भी विज़िबिलिटी होती है

मेथड किसी भी फ़ंक्शन की तरह `pub` होता है:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## गहराई में जाना

- विज़िबिलिटी हर मॉड्यूल पर जाँची जाती है, हर फ़ाइल पर नहीं: एक ही मॉड्यूल की दो फ़ाइलें एक्सेस साझा करती हैं।
- struct पर `pub` उसकी फ़ील्ड्स पर `pub` से अलग है - पब्लिक struct की फ़ील्ड्स अब भी प्राइवेट हो सकती हैं।
- प्राइवेट फ़ील्ड्स मॉड्यूल के अंदर से struct लिटरल से इनिशियलाइज़ हो सकती हैं; बाहर से लिटरल उनका नाम नहीं ले सकता।
- हाल का V इनलाइन फ़ील्ड मॉडिफायर्स (`pub mut d int`) भी मानता है, जिन्हें vfmt बनाए रखता है।

## आम गलतियाँ

| गलती | क्यों | ठीक करें |
|---|---|---|
| दूसरे मॉड्यूल से `u.name` | प्राइवेट फ़ील्ड्स सिर्फ़ मॉड्यूल की हैं | एक पब्लिक मेथड जोड़ें |
| Struct `pub` है, फ़ील्ड्स नहीं | फ़ील्ड्स की अपनी विज़िबिलिटी होती है | फ़ील्ड्स को भी चिह्नित करें |
| `mut` से फ़ील्ड एक्सपोर्ट होने की उम्मीद | `mut` मॉड्यूल-प्राइवेट है | `pub mut` इस्तेमाल करें |
| `pub` फ़ील्ड में लिखना | `pub` हर जगह रीड-ओनली है | `pub mut` इस्तेमाल करें |

## एक्सरसाइज़

1. एक `BankAccount` परिभाषित करें जिसका balance प्राइवेट हो, और `pub` मेथड्स `balance()` तथा `deposit()` हों।
2. समझाएँ कि struct पर `pub` क्या उजागर करता है और क्या नहीं।
3. `__global` की वर्तनी ऐसी क्यों है?

## अगला

[अध्याय 6: Enums और Sum Types](ch06-enums-and-sum-types.md)

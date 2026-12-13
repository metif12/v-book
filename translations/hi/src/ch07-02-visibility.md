# विज़िबिलिटी

मॉड्यूल एक सीमा है, और विज़िबिलिटी तय करती है कि उसके पार क्या जाता है। V
डिफ़ॉल्ट रूप से सब कुछ छिपा देता है: कोई डिक्लेरेशन अपने ही मॉड्यूल के अंदर तब तक इस्तेमाल योग्य है
जब तक आप उसे `pub` चिह्नित न करें। यह डिफ़ॉल्ट जान-बूझकर है - मॉड्यूल की सतह छोटी बनी रहती है
जब तक उसका लेखक उसे न खोले - और कंपाइलर इसे हर इस्तेमाल की जगह पर लागू करता है।

## मूल बातें

एक छोटे लाइब्रेरी मॉड्यूल और उसे इम्पोर्ट करने वाले प्रोग्राम से शुरू करें:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` फिर भी चलता है - `answer` उसे मॉड्यूल के अंदर कॉल करता है - लेकिन `lib` के बाहर
का कोड उसका नाम नहीं ले सकता।

### टाइप्स की भी विज़िबिलिटी होती है

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

`main` से `lib.User` और `lib.Role` चलते हैं; `lib.Session` और
`lib.Secret` नहीं:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### मेथड्स

मेथड रिसीवर वाला फ़ंक्शन है, इसलिए यह किसी भी और की तरह `pub` लेता है:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

दूसरे मॉड्यूल से `inc` कॉल योग्य है और `reset` नहीं
(`method 'lib.Counter.reset' is private`)।

### फ़ील्ड्स

Struct फ़ील्ड्स की अपनी विज़िबिलिटी होती है, struct से स्वतंत्र। मॉडिफायर्स
सेक्शन हेडर हैं या इनलाइन उपसर्ग:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

मालिक मॉड्यूल के अंदर हर फ़ील्ड पहुँच में है। किसी और मॉड्यूल से वही struct
बहुत अलग पढ़ा जाता है:

| फ़ील्ड मॉडिफायर | वही मॉड्यूल | दूसरा मॉड्यूल |
|---|---|---|
| (कोई नहीं) | पढ़ें + लिखें | कोई एक्सेस नहीं |
| `mut` | पढ़ें + लिखें | कोई एक्सेस नहीं |
| `pub` | पढ़ें + लिखें | पढ़ें |
| `pub mut` | पढ़ें + लिखें | पढ़ें + लिखें |

दो पंक्तियाँ लोगों को चौंकाती हैं:

- `pub` पब्लिक है लेकिन मॉड्यूल के बाहर **रीड-ओनली**। उसमें असाइन करना
  `field 'b' of struct 'lib.Mixed' is immutable` के साथ फ़ेल होता है।
- `pub mut` पब्लिक **और मॉड्यूल के बाहर लिखने योग्य** है। इसका मतलब "सिर्फ़
  मूल मॉड्यूल में म्यूटेबल" नहीं है।

Struct लिटरल भी वही नियम मानते हैं। दूसरे मॉड्यूल से आप `pub`
और `pub mut` फ़ील्ड्स सेट कर सकते हैं, लेकिन प्राइवेट फ़ील्ड का नाम लेना
`cannot access private field 'a' on 'lib.Mixed'` के साथ फ़ेल होता है।

## गहराई में जाना

- **विज़िबिलिटी हर मॉड्यूल की है, हर फ़ाइल की नहीं।** `lib/` की दो फ़ाइलें एक ही
  एक्सेस साझा करती हैं। `lib.v` का प्राइवेट फ़ंक्शन उसी डायरेक्टरी की `other.v` से
  कॉल किया जा सकता है।
- **`v doc` API का दृश्य है।** `v doc lib` सिर्फ़ एक्सपोर्ट किए
  डिक्लेरेशन प्रिंट करता है: पब्लिक कॉन्स्टेंट्स, फ़ंक्शन, टाइप्स, फ़ील्ड्स और मेथड्स। अगर
  उस आउटपुट में कुछ नहीं है, तो दूसरे मॉड्यूल उसे इस्तेमाल नहीं कर सकते।
- **एरर्स मॉड्यूल पाथ का नाम लेते हैं।** संदेशों में पूरा पाथ होता है, जैसे
  `function 'modC.lib.priv_fn' is private`, जो सटीक है पर लंबा।
- **टाइप पर `pub` उसकी फ़ील्ड्स पर `pub` से अलग है।** प्राइवेट फ़ील्ड्स वाला पब्लिक struct
  सामान्य है: कॉलर उसे रख और पास कर सकते हैं, लेकिन छिपी स्थिति सिर्फ़ आपका
  मॉड्यूल पढ़ या लिख सकता है।
- **टाइप एलियास पारदर्शी हैं।** 0.5.3 में बिना एक्सपोर्ट किया `type Alias = string`
  दूसरे मॉड्यूल से फिर भी हल होता है, क्योंकि एलियास को उसके अंडरलाइंग टाइप से बदल दिया जाता है। फिर भी उसे `pub` चिह्नित करें: `v doc` प्राइवेट एलियास छोड़ देता है, इसलिए
  वह डॉक्युमेंटेड API का हिस्सा नहीं है।
- **`pub mut` फ़ील्ड्स से मेथड्स को प्राथमिकता दें।** पब्लिक म्यूटेबल फ़ील्ड किसी भी
  इम्पोर्टर को आपके इनवेरिएंट तोड़ने देती है। प्राइवेट फ़ील्ड और `pub fn` मेथड्स
  जाँचें एक ही जगह रखते हैं।

## आम गलतियाँ

| गलती | क्या होता है | ठीक करें |
|---|---|---|
| दूसरे मॉड्यूल से प्राइवेट फ़ंक्शन कॉल करना | `function 'lib.priv_fn' is private` | उसे `pub` चिह्नित करें, या पब्लिक रैपर उजागर करें |
| प्राइवेट कॉन्स्टेंट पढ़ना | `constant 'lib.priv_c' is private` | `pub` जोड़ें |
| प्राइवेट struct इस्तेमाल करना | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | उसे `pub struct` घोषित करें |
| प्राइवेट फ़ील्ड पढ़ना | `field 'lib.Mixed.a' is not public` | फ़ील्ड को `pub` चिह्नित करें |
| `pub` फ़ील्ड में लिखना | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` या सेटर मेथड इस्तेमाल करें |
| `mut` से फ़ील्ड एक्सपोर्ट होने की उम्मीद | दूसरे मॉड्यूल फिर भी उसे नहीं देख सकते | `pub mut` इस्तेमाल करें |
| लिटरल में प्राइवेट फ़ील्ड का नाम लेना | `cannot access private field 'a' on 'lib.Mixed'` | कंस्ट्रक्टर फ़ंक्शन इस्तेमाल करें |
| प्राइवेट मेथड कॉल करना | `method 'lib.PubStruct.priv_method' is private` | मेथड में `pub` जोड़ें |

## रेफरेंस

| डिक्लेरेशन | मॉड्यूल के बाहर दिखता है? |
|---|---|
| `fn f()` | नहीं |
| `pub fn f()` | हाँ |
| `const c = 1` | नहीं |
| `pub const c = 1` | हाँ |
| `struct S {}` | नहीं |
| `pub struct S {}` | हाँ |
| `enum E {}` / `pub enum E {}` | नहीं / हाँ |
| `type A = int` / `pub type A = int` | एलियास दोनों तरह हल होता है; `pub` उसे डॉक्युमेंट करता है |
| `fn (s S) m()` | नहीं |
| `pub fn (s S) m()` | हाँ |

## एक्सरसाइज़

1. प्राइवेट `balance` फ़ील्ड और पब्लिक
   `balance()` तथा `deposit()` मेथड्स वाला `bank` मॉड्यूल बनाएँ। `main` से balance बदलने की कोशिश करें
   और एरर पढ़ें।
2. उसी struct में एक `pub` फ़ील्ड और एक `pub mut` फ़ील्ड जोड़ें। दूसरे
   मॉड्यूल से पता करें कि किसमें आप असाइन कर सकते हैं और किसमें नहीं।
3. अपने मॉड्यूल पर `v doc` चलाएँ और उसका आउटपुट सोर्स से तुलना करें। कौन से
   डिक्लेरेशन गायब हो गए?

## अगला

[VPM](ch07-03-vpm.md)

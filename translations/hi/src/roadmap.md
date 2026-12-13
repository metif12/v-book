# V रोडमैप

इस पुस्तक से होकर जाने का एक रास्ता, पहले `println` से लेकर उस प्रोग्राम तक जो आप किसी और के सामने रख सकें। हर चरण उस अध्याय का नाम बताता है जो उसे सिखाता है, इसलिए रोडमैप और पुस्तक साथ-साथ पढ़े जा सकते हैं।

## एक V डेवलपर क्या बनाता है

V रखरखाव योग्य सॉफ़्टवेयर के लिए एक स्टैटिकली टाइप्ड कंपाइल्ड भाषा है, जिसकी स्टैंडर्ड लाइब्रेरी एक प्रोग्राम की ज़्यादातर ज़रूरतें पूरी कर देती है। यह C में कंपाइल होती है, इसलिए बाइनरी C जितनी तेज़ होती हैं और इंस्टॉल करने के लिए कोई रनटाइम नहीं चाहिए। डेवलपर इसे कमांड-लाइन टूल्स, वेब सर्विसेस, क्रॉस-प्लेटफ़ॉर्म यूटिलिटीज़ और ऐसे सॉफ़्टवेयर के लिए इस्तेमाल करते हैं जिसे C से बात करनी होती है — ड्राइवर्स, कर्नेल, ग्राफ़िक्स, एम्बेडेड।

यह भूमिका ज़्यादातर किसी भी कंपाइल्ड भाषा का काम है: कोड लिखो, संरचना सरल रखो, टेस्ट करो, प्रोफ़ाइल करो, एक बाइनरी शिप करो। V में जो बदलता है वह यह है कि इरादे और मशीन कोड के बीच कितना कम होता है।

## रास्ता

चरणों को क्रम से पूरा करें। हर चरण कुछ ऐसे पर खत्म होता है जिसे आप चला सकते हैं।


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## एक ट्रैक चुनें

ऊपर के चरण हर V प्रोग्राम के लिए सामान्य हैं। आगे आप क्या बनाएँगे यह इस पर निर्भर है कि आप V को किस काम के लिए इस्तेमाल करना चाहते हैं, और हर ट्रैक पुस्तक के अलग-अलग हिस्सों का फिर से उपयोग करता है।

| ट्रैक | इसे क्या चाहिए | इस पुस्तक में कहाँ |
|-------|---------------|--------------------|
| CLI टूल्स | `os` मॉड्यूल, आर्गुमेंट्स, एग्ज़िट कोड, टेस्ट | [I/O प्रोजेक्ट](ch12-io-project.md), [टेस्टिंग](ch11-testing.md) |
| वेब सर्विसेस | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| सिस्टम्स और लो लेवल | मेमोरी, unsafe, C इंटरॉप | [C इंटरॉप](ch16-c-interop.md), [मेमोरी मैनेजमेंट](ch18-memory-management.md) |
| ग्राफ़िक्स और गेम्स | `gg`, `sokol`, UI मॉड्यूल | [एडवांस्ड फ़ीचर्स](ch17-advanced-features.md) |
| स्क्रिप्ट्स और ऑटोमेशन | `.vsh`, `os.exec`, `os.system` | [टूलिंग](ch19-tooling.md) |
| कंपाइलर और मेटाप्रोग्रामिंग | comptime `$for`, `$if`, रिफ़्लेक्शन | [एडवांस्ड फ़ीचर्स](ch17-advanced-features.md), [जेनरिक्स](ch10-generics.md) |

## प्रोजेक्ट, कठिनाई के क्रम में

1. **एक वर्ड काउंटर** — फ़ाइल अंदर, टेबल बाहर। चरण 3।
2. **veb और SQLite के साथ एक JSON API** — राउट्स, परसिस्टेंस, एरर हैंडलिंग।
   चरण 3।
3. **एक स्टैटिक साइट जेनरेटर** — Markdown अंदर, HTML बाहर, चारों ओर एक CLI। यह
   पुस्तक ऐसा ही एक है।
4. **एक चैट सर्वर** — goroutines, चैनल्स, एक पोर्ट।
5. **एक बेंचमार्क हार्नेस** — स्टॉपवॉच, `v -profile`, और एक रिपोर्ट जो आप किसी को
   दिखा सकें। चरण 4।

## अक्सर पूछे जाने वाले प्रश्न

**क्या V प्रोडक्शन में इस्तेमाल होता है?** V 1.0 से पहले है और भाषा स्थिर है, लेकिन 1.0 फ़्रीज़ से पहले ब्रेकिंग बदलाव अब भी होते हैं, और स्टैंडर्ड लाइब्रेरी उसके बाद बिना ब्रेकिंग बढ़ती रहती है। अगर आप किसी वर्ज़न पर निर्भर हैं तो उसे पिन करें, और चेंजलॉग पढ़ने के लिए तैयार रहें।

**V असल में किसमें अच्छा है?** छोटी बाइनरी के साथ तेज़ प्रोग्राम, ऐसा कोड जो पढ़ने योग्य बना रहे, और C को कॉल करना। अगर प्रोजेक्ट एक कमांड-लाइन टूल, एक सर्विस, या ऐसी मशीनरी का हिस्सा है जिसे किसी मौजूदा C लाइब्रेरी से बात करनी हो, तो V वहीं सबसे बेहतर है।

**क्या मैं V को <चीज़> के लिए इस्तेमाल कर सकता हूँ?** V में लिखे veb ऐप्स, टर्मिनल UIs, ग्राफ़िक्स प्रोग्राम और ऑपरेटिंग सिस्टम कंपोनेंट मौजूद हैं। जो अभी नहीं है वह है गहरा पैकेज इकोसिस्टम: स्टैंडर्ड लाइब्रेरी बहुत कुछ कवर करती है, और VPM छोटा है, इसलिए जो कोड आपको वरना इंस्टॉल करना पड़ता, उसके लिए समय निकालकर रखें।

**इस पुस्तक में कितना समय लगेगा?** V का डॉक्युमेंटेशन एक सप्ताहांत में पढ़ने के लिए बनाया गया है; यह पुस्तक आगे जाती है, ज़्यादा उदाहरणों और उनके पीछे की सोच के साथ। हर अध्याय को पढ़ना और चलाना कुछ शामों का काम है, कुछ घंटों का नहीं।

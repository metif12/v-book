# किसी टारगेट के लिए बिल्ड

बिना फ़्लैग, `v file.v` सोर्स के बगल में एक्ज़ीक्यूटेबल लिखता है, और `-o` बताता है कहाँ:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` का `build/` बनाना कोई अंदाज़ा नहीं: V आउटपुट पाथ बना देता है।

## टार्गेट चुनना

`-os` ऑपरेटिंग सिस्टम चुनता है और `-arch` CPU आर्किटेक्चर:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

लगातार जाँचे जाने वाले टार्गेट `windows`, `linux` और `macos` हैं। `v help
build-c` बाकी की सूची देता है - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` और और भी - लेकिन उनका सपोर्ट समय के साथ बदलता है, इसलिए आपके अपने `v` का
हेल्प आउटपुट ही अधिकार है।

V के अपने रिलीज़ों में नेटिव Windows ARM64 बाइनरीज़ शामिल हैं, इसलिए कंपाइलर उस
प्लेटफ़ॉर्म पर भी नेटिव रूप से चलता है। किसी आर्किटेक्चर *के लिए* क्रॉस-कंपाइल करना अब
भी नीचे दिए होस्ट टूलचेन नियमों के अधीन है।

असल में क्या होता है यह होस्ट पर निर्भर है। जो प्रोग्राम सिर्फ़ शुद्ध V इस्तेमाल करता है उसे कोड *जनरेट* करने के लिए टार्गेट लाइब्रेरी नहीं चाहिए, लेकिन आखिरी लिंक फिर भी टार्गेट के लिए एक C कंपाइलर चलाता है। डिफ़ॉल्ट कंपाइलर वाले Windows होस्ट पर, Linux टार्गेट लिंक पर रुक जाता है:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

संदेश ही निर्देश है। C जनरेट करें और उसे ऐसे टूलचेन को दें जो टार्गेट जानता हो:

```bash
v -os linux -o app.c main.v
```

जिस होस्ट पर मिलता क्रॉस कंपाइलर इंस्टॉल हो, वही कमांड सीधे लिंक भी कर सकती है; `-cc` C कंपाइलर चुनता है, और `VCROSS_COMPILER_NAME` एनवायरनमेंट वेरिएबल एक सेशन के लिए डिफ़ॉल्ट क्रॉस
कंपाइलर को ओवरराइड करता है (हेल्प Windows टार्गेट के लिए `x86_64-w64-mingw32-gcc` और Linux टार्गेट के लिए `clang` का ज़िक्र करता है)।

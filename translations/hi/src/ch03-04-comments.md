# कमेंट्स

कोड खुद को एक बार समझाता है, उसे लिखने वाले को। कमेंट्स उसे बाद में दोबारा समझाते हैं, उसे
पढ़ने वाले को जो बिना संदर्भ आता है। V का कमेंट सिंटैक्स न्यूनतम है, और नीचे की परंपराएँ वही हैं
जो स्टैंडर्ड लाइब्रेरी मानती है।

## लाइन कमेंट्स

`//` एक ऐसा कमेंट शुरू करता है जो लाइन के अंत तक चलता है:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V में कोई ब्लॉक कमेंट नहीं है। जो कमेंट चार लाइनों का होगा वह इस बात का संकेत है कि कोड को
नाम बदलने की ज़रूरत है, या वह समझाना README में जाना चाहिए।

## डॉक्यूमेंटेशन कमेंट्स

किसी डिक्लेरेशन के ठीक ऊपर रखा `//` कमेंट उसका डॉक्यूमेंटेशन है। `v doc` और `v missdoc`
इसे पढ़ते हैं, और एडिटर्स हॉवर पर यही दिखाते हैं:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

डॉक कमेंट्स उस चीज़ के नाम से शुरू होते हैं जिसे वे डॉक्युमेंट करते हैं, तीसरे पुरुष वर्तमान काल में:
"returns", "Return" नहीं। वे बताते हैं कि कॉलर को क्या मिलता है, यह नहीं कि फ़ंक्शन अंदर से कैसे काम करता है।

एक मॉड्यूल का एक ही डॉक्यूमेंटेशन कमेंट होता है, फ़ाइल के ऊपर, `module` लाइन के बाद:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

मॉड्यूल कमेंट `module` लाइन और पहले डिक्लेरेशन के बीच बैठता है, और किसी एक फ़ंक्शन के बजाय
पूरे मॉड्यूल का वर्णन करता है।

> **नोट**
> `module main` फ़ाइल में `fn main` के ऊपर वाला डॉक कमेंट प्रोग्राम का अपना विवरण है, इसलिए उसे एक वाक्य में रखें।

## अधूरा काम चिह्नित करना

`TODO` या `FIXME` कमेंट अगले पाठक के लिए एक नोट है, और एडिटर्स उसे अंडरलाइन करते हैं:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

उन्हें उसी लाइन के पास रखें जिसे वे बताते हैं, और कारण शामिल करें — "TODO: support negative widths (#42)" एक काम है, "TODO" एक सजावट।

## वे कमेंट्स जो अपनी जगह कमाते हैं

काम का कमेंट क्यों बताता है, क्योंकि क्या तो कोड खुद कह चुका है:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

अगला पाठक देख सकता है कि देरी दोगुनी होती है। वह यह नहीं देख सकता कि यह जान-बूझकर है।

## एक्सरसाइज़

1. ऐसा कमेंट लें जो कोड को दोहराता है (`i++ // increment i`) और उसे मिटा दें। तब तक दोहराएँ जब तक कोई कमेंट कोड दोहराता न रहे।
2. पहले लिखे किसी फ़ंक्शन के लिए डॉक कमेंट लिखें, उसी शैली में जिसकी `v doc` उम्मीद करता है।
3. अपने किसी मॉड्यूल पर `v doc` चलाएँ और जाँचें कि हर एक्सपोर्ट किए डिक्लेरेशन का कमेंट है।

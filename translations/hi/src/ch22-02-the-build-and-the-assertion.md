# The Build and the Assertion

सबसे बड़ा फ़ायदा आम तौर पर रिलीज़ बिल्ड है:

```bash
v -prod -o bench bench.v
```

दूसरा, छोटा नॉब गार्बेज कलेक्टर है, जो `-gc` से चुना जाता है। डिफ़ॉल्ट Boehm अपने मानक मोड में है; `v help build-c` रूपों की सूची देता है:

| मोड | हेल्प क्या कहता है |
|---|---|
| (डिफ़ॉल्ट) `-gc boehm` | डिफ़ॉल्ट गार्बेज कलेक्टर |
| `-gc boehm_full` / `boehm_full_opt` | फ़ुल कलेक्शन, चाहें तो ऑप्टिमाइज़्ड |
| `-gc boehm_incr` / `boehm_incr_opt` | इंक्रीमेंटल/जेनरेशनल, चाहें तो ऑप्टिमाइज़्ड |
| `-gc boehm_leak` | लीक डिटेक्शन मोड, डिबगिंग के लिए |
| `-gc none` | कोई गार्बेज कलेक्टर नहीं |

कोड की एक लाइन छूने से पहले, उसी क्रम में मिले नंबरों की तुलना करें:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## एक असर्शन रखें

जो बेंचमार्क गलत जवाब जल्दी निकालता है वह बेकार है। हर उदाहरण जो दो इम्प्लीमेंटेशनों की तुलना करता है, `assert` पर खत्म होता है:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```

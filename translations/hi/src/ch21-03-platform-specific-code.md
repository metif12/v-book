# प्लेटफ़ॉर्म-विशिष्ट कोड

`$if` कंपाइल-टाइम है: टार्गेट के लिए सिर्फ़ मिलती ब्रांच निकलती है।

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

यह ब्लॉक `v no_run` है क्योंकि इसका आउटपुट प्लेटफ़ॉर्म के अनुसार अलग होता है, लेकिन बात यही है: गलत
प्लेटफ़ॉर्म की ब्रांच कभी निकलती ही नहीं, इसलिए क्रॉस बिल्ड को Linux पर रजिस्ट्री कॉल या Windows पर `epoll`
कॉल कभी कंपाइल नहीं करनी पड़ती।

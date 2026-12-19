# अध्याय 24: फ़ॉर्मल वेरिफ़िकेशन और V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## रेफरेंस

| आपको चाहिए | V देता है |
|---|---|
| Enum की हर वैल्यू के लिए प्रॉपर्टी | एक्सहॉस्टिव `match` |
| कोई null क्रैश नहीं | `?T` |
| संभाले एरर्स | `!T` |
| कंपाइल-टाइम प्रीकंडीशन | `$if` + `$compile_error` |
| रन-टाइम इनवेरिएंट | `assert` |
| स्टैटिकली जाँचा गया मूव | `-ownership` |
| टेस्टिंग में मिली रेस | `-race` |

## एक्सरसाइज़

1. तीन आकृतियों के enum पर `match` लिखें और चौथा वेरिएंट जोड़ें - कंपाइलर एरर पढ़ें।
2. एक जेनरिक फ़ंक्शन लिखें जिसकी `$else` ब्रांच `$compile_error` कॉल करे, और उसे `bool` से इंस्टैंशिएट करने की कोशिश करें।
3. किसी फ़ंक्शन जो अधिकतम निकालता है, में `assert` जोड़ें, और समझाएँ कौन सा इनपुट उसे तोड़ेगा।

## अगला

[अपेंडिक्स A: कीवर्ड](appendix-a-keywords.md)

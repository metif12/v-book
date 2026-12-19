# Reading Results and Queries

- `select from Customer` `[]Customer` लौटाता है - एक टाइप्ड ऐरे जिस पर आप लूप कर सकते हैं।
- `select count from Customer` एक `int` लौटाता है।
- `select id, name from Customer` फिर भी `[]Customer` लौटाता है; जो फ़ील्ड्स चुनी नहीं
  गईं वे अपनी ज़ीरो वैल्यू रखती हैं।
- Optional फ़ील्ड `Option(...)` में लिपटकर प्रिंट होती है - सेट वैल्यू के लिए `Option('uk')`।

## क्वेरी रेफरेंस

| स्टेटमेंट | उदाहरण |
|---|---|
| टेबल बनाना | `create table Customer` |
| एक पंक्ति डालना | `insert customer into Customer` |
| अपडेट | `update Customer set nr_orders = nr_orders + 1 where name == 'Bob'` |
| हटाना | `delete from Customer where name == 'Bob'` |
| सब चुनना | `select from Customer` |
| फ़िल्टर और सॉर्ट | `select from Customer where nr_orders > 0 order by id desc limit 10` |
| गिनना | `select count from Customer` |
| कुछ कॉलम | `select id, name from Customer` |

शर्तें V ऑपरेटर्स इस्तेमाल करती हैं: `==`, `!=`, `<`, `>`, `&&`, `||`।

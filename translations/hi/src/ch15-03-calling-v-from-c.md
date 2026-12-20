# C से V को कॉल करना

जो फ़ंक्शन C को दिखने चाहिए उन्हें `@[export: 'name']` से चिह्नित करें:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

इसे शेयर्ड लाइब्रेरी के रूप में बनाएँ:

```bash
v -shared -o libvmath.so mylib.v
```

C की तरफ़, एक्सपोर्ट किया सिंबल `v_add` है:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

लाइब्रेरी में सिर्फ़ `@[export]` फ़ंक्शन दिखते हैं - सादा V फ़ंक्शन नहीं।
अगर C की तरफ़ किसी बड़े बिल्ड का हिस्सा है, तो V से C सोर्स माँगकर खुद कंपाइल भी कर सकते हैं:

```bash
v -o out.c mylib.v
```

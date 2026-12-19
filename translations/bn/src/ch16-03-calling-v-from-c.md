# Calling V from C

C যে ফাংশন দেখবে সেগুলো `@[export: 'name']` দিয়ে চিহ্নিত করুন:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

এটি শেয়ার্ড লাইব্রেরি হিসেবে বিল্ড করুন:

```bash
v -shared -o libvmath.so mylib.v
```

C দিকে এক্সপোর্ট করা symbol হল `v_add`:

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

লাইব্রেরিতে শুধু `@[export]` ফাংশন দেখা যায় - সাধারণ V ফাংশন নয়। C দিকটি বড় বিল্ডের অংশ হলে V-এর কাছে C সোর্সও চাইতে পারেন আর নিজে কম্পাইল করতে পারেন:

```bash
v -o out.c mylib.v
```

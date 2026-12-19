# The cross Target

`-os cross` asks for portable C instead of a binary:

```bash
v -os cross -o app.c main.v
```

The help text is precise about it: V does not resolve a target-dependent
`$if` while generating; it keeps every branch and emits the condition as a C
preprocessor guard. You can see the effect in the generated files - a
`-os linux` build contains only the Linux branch's literals, while a
`-os cross` build contains all of them. The guards have this shape:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

This is how the bootstrap `vc/v.c` is produced: one C file that any platform's
compiler can finish.

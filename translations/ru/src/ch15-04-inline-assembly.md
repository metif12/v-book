# Встроенный ассемблер

For the rare routine V cannot express, V has `asm` blocks:

```v ignore
a := 100
mut c := 0
asm amd64 {
	mov rax, a
	mov c, rax
	; =r (c) as c // output
	; r (a) as a  // input
}
println(c)
```

Structured blocks are supported for `amd64` and `x86`, and the C backend lowers structured blocks for several other architectures (`arm32`, `arm64`, `riscv64`, `ppc64`, `s390x`, `loongarch64` and more) when the target matches; `raw` blocks hold GNU assembler templates. Prefer plain V or a C wrapper: assembly is architecture-specific and only partly checked by the compiler.

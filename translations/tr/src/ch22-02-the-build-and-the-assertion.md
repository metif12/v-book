# The Build and the Assertion

Tek en büyük kazanç genellikle sürüm derlemesidir:

```bash
v -prod -o bench bench.v
```

İkinci, daha küçük düğme `-gc` ile seçilen çöp toplayıcıdır. Varsayılan, standart moduyla Boehm'dir; `v help build-c` varyantları listeler:

| Mod | Yardım metninin dediği |
|---|---|
| (varsayılan) `-gc boehm` | Varsayılan çöp toplayıcı |
| `-gc boehm_full` / `boehm_full_opt` | Tam toplama, isteğe bağlı optimize |
| `-gc boehm_incr` / `boehm_incr_opt` | Artımlı/nesilsel, isteğe bağlı optimize |
| `-gc boehm_leak` | Sızıntı tespit modu, hata ayıklama için |
| `-gc none` | Hiç çöp toplayıcı yok |

Kodun tek satırına dokunmadan önce elde ettiğiniz sayıları bu sırayla karşılaştırın:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Bir assert tutun

Yanlış yanıtı hızlıca hesaplayan bir benchmark değersizdir. İki uygulamayı karşılaştıran her örnek `assert` ile biter:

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

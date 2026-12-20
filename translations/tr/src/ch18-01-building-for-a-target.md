# Bir hedef için derlemek

Bayraksız `v file.v`, kaynağın yanına bir çalıştırılabilir dosya yazar ve `-o` nereye yazılacağını söyler:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`'in `build/` oluşturması bir tahmin değildir: V çıktı yolunu oluşturur.

## Bir hedef seçme

`-os` işletim sistemini, `-arch` CPU mimarisini seçer:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Sürekli test edilen hedefler `windows`, `linux` ve `macos`'tur. `v help
build-c` gerisini listeler - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` ve daha fazlası - ama onlar için destek zamanla değişir, bu yüzden
kendi `v`'nizin yardım çıktısı yetkilidir.

V'nin kendi sürümleri yerel Windows ARM64 ikili dosyaları içerir, yani derleyici o platformda da yerel olarak çalışır. Bir mimariye *çapraz* derleme yapmak yine de aşağıdaki ana makine araç zinciri kurallarına tabidir.

Gerçekte ne olacağı ana makineye bağlıdır. Yalnızca saf V kullanan bir programın kod *üretmek* için hedef kütüphanelere ihtiyacı yoktur, ama son bağlama yine hedef için bir C derleyicisi çalıştırır. Varsayılan derleyiciye sahip bir Windows ana makinede Linux hedefi bağlama adımında durur:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Mesaj talimatın kendisidir. C üretin ve onu hedefi bilen bir araç zincirine verin:

```bash
v -os linux -o app.c main.v
```

Uygun çapraz derleyicinin kurulu olduğu bir ana makinede aynı komut doğrudan bağlayabilir; `-cc` C derleyicisini seçer ve `VCROSS_COMPILER_NAME` ortam değişkeni bir oturum için varsayılan çapraz derleyiciyi geçersiz kılar (yardım Windows hedefleri için `x86_64-w64-mingw32-gcc` ve Linux hedefleri için `clang` not eder).

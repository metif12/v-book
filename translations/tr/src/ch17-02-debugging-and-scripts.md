# Hata ayıklama ve script'ler

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Tanılama: v doctor ve v env

`v doctor` bir hata raporunun ihtiyaç duyduğu ayrıntıları yazdırır: derleyici sürümü, git durumu, ortam ve bulduğu C araç zinciri. Ayrıca `v` çalıştırılabilir dosyasına ait olmayan bir `vlib` ya da V'nin derlendiği commit'te olmayan bir checkout'u işaretler.

```bash
v doctor
```

`v env` derleyicinin kullandığı ayarları satır başına bir tane olarak, bir değişken ayarlanmamışken V'nin döneceği değerle yazdırır - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Tek bir ad yalnızca değerini verir, bir kabuk değişikliğinin istediği şey budur ve `-json` hepsini tek bir nesne olarak verir:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Kapsam

Kapsam iki adımlı bir süreçtir: `-coverage` ile derleyin, çalıştırın, sonra sayaçları okuyun.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Çalıştırmalar arasında kapsam dizinini silin: sayaçlar eklenir, yani eskimiş bir dizin artık var olmayan bir kapsamı bildirir. Yalnızca reflection üzerinden ulaşılabilen fonksiyonların derlenip sayılması için bazen `-no-skip-unused` gerekir.

## Bir derleyici hatasını küçültme

`v reduce` başarısız bir programı, hatayı hâlâ yeniden üreten en küçük kaynağa indirger:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` olmadan yalnızca bir C derleme hatası arar, yani bir denetleyici hatasının metni geçirilmelidir. Sonuç geçerli klasördeki `rpdc_<file>.v` içine düşer. Onu GitHub'da önceden doldurulmuş bir issue açan `v bug` ile eşleştirin, böylece rapor o sırada düzenlemekte olduğunuz dosya yerine minimal bir yeniden üretici taşır.

## Zamanlama ve tekrarlama

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time`, iki komuttan hangisinin gerçekten daha ucuz olduğunu merak ettiğinizde yanıttır. `v repeat` bir komutu birkaç kez çalıştırır ve bir ortalama ve yayılım bildirir; `-w` ısınma çalıştırmaları, `-s` seriler ve CI için `-m`/`-f` regresyon sınırlarıyla. `v retry` dengesiz ağ çağrıları ya da meşgul bir port içindir; `-r` ve `-t` sınırlarını değiştirir ve komuttan önceki `--` onun kendi bayraklarını V'nin ayrıştırıcısından uzak tutar.

## Profil çıkarma

Profil çıkarma bir komut değil, bir derleme bayrağıdır. `-profile` programı enstrümante eder, çıkarken bir profil yazar ve `-prof` daha kısa yazımıdır:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Raporun beş sütunu vardır: çağrı sayısı, toplam süre, dışlayıcı süre, ortalama süre ve fonksiyon adı. Programın zamanını gerçekten nerede harcadığını gösteren dışlayıcı süre sütunudur ve sıralamanız gereken odur:

```bash
sort -n -k3 profile.txt | tail
```

Faydalı yardımcılar:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Hızlı bir ölçüm için programın içindeki bir kronometre çoğunlukla yeterlidir -
[Performans ve Benchmarking](ch19-performance-and-benchmarking.md) deseni içerir.


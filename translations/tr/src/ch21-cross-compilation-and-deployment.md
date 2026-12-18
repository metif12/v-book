# Çapraz Derleme ve Dağıtım

Derlenmiş bir dil, hattın sonunda karşılığını verir: tek bir komut, kurulacak çalışma zamanı olmayan bir ikili dosya üretir. Bu bölüm başka işletim sistemlerini hedeflemeyi, bir sürüm ikili dosyası derlemeyi ve ortaya çıkanı paketlemeyi kapsar.

Buradaki her şeyin arkasındaki tek fikir: V *hedef* için C üretir ve bir C araç zinciri onu bağlar. `-os` ve `-arch` hedefi seçer; bir çalıştırılabilir dosya alıp almayacağınız uygun bir bağlayıcının mevcut olup olmadığına bağlıdır.

## Temeller

### Ana makine için derleme

Bayraksız `v file.v`, kaynağın yanına bir çalıştırılabilir dosya yazar ve `-o` nereye yazılacağını söyler:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app`'in `build/` oluşturması bir tahmin değildir: V çıktı yolunu oluşturur.

### Bir hedef seçme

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

### `cross` sözde hedefi

`-os cross` bir ikili dosya yerine taşınabilir C ister:

```bash
v -os cross -o app.c main.v
```

Yardım metni bu konuda kesindir: V üretim sırasında hedefe bağlı bir `$if`'i çözmez; her dalı korur ve koşulu bir C ön işlemci koruması olarak yayar. Etkiyi üretilen dosyalarda görebilirsiniz - `-os linux` derlemesi yalnızca Linux dalının sabitlerini içerir, `-os cross` derlemesi ise hepsini içerir. Korumalar şu şekildedir:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

Bootstrap `vc/v.c` böyle üretilir: her platformun derleyicisinin bitirebileceği tek bir C dosyası.

### Platforma özgü kod

`$if` derleme zamanıdır: hedef için yalnızca eşleşen dal yayılır.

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

Blok `v no_run`'dur çünkü çıktısı platforma göre değişir, ama mesele tam da budur: yanlış platforma ait dal hiç yayılmaz, yani bir çapraz derleme Linux'ta registry çağrısını ya da Windows'ta `epoll` çağrısını asla derlemek zorunda kalmaz.

## Derinlemesine

### Üretim derlemeleri

`-prod` V'nin optimizasyonlarını etkinleştirir ve uyarıların çoğunu hataya dönüştürür:

```bash
v -prod -o app main.v
```

Pratikte faydalı olan ikinci yarısıdır: normal bir derlemede uyarı olan kullanılmayan bir değişken üretim derlemesini durdurur, yani `-prod` aynı zamanda bir kalite kapısıdır. Uyarıyı susturmak yerine düzeltin.

Ona güvenmeden önce bilmeye değer:

- Derleme süresi artar.
- `-prod` bir çalışma modu değil, bir derleme bayrağıdır: önce derleyin, sonra ikili dosyayı çalıştırın.
- TinyCC bir `-prod` derleyicisi değildir; V `tcc is not allowed with
  -prod` ile durur.
- Optimize edilmiş C yine C derleyicinizden geçer. Araç zinciri kendisi yanlış yapılandırılmışsa hata bir C hatasıdır, V hatası değil.

### Derleme zamanı yapılandırması

`-d flag=value` bir derleme zamanı bayrağı tanımlar, `$d('flag', default)` ile okunur:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

Aynı mekanizma `$if`'i yürütür, yalnızca bazı derlemelerde var olan bayraklar dahil. `?` soneki "tanımsız olabilir" demektir:

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Düz çalıştırın ve `trace off` yazdırır; `v -d trace run trace.v` `trace on` yazdırır. İki önceden tanımlı bayrak derleme modundan gelir: `$if prod` bir `-prod` derlemesinde doğrudur ve `$if debug` bir `-g` derlemesinde doğrudur.

### Debug derlemeleri ve profiller

`-g` hata ayıklama bilgisini korur ve `$if debug`'ı ayarlar, pahalı kontrollerin yeri burasıdır:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` `checks enabled` yazdırır; düz bir derleme `checks disabled` yazdırır. `-profile file.txt` ile aynı ayrım fonksiyon başına süreleri kaydeder - bkz. [Bölüm 22](ch22-performance-and-benchmarking.md).

### Arka uçlar

Varsayılan arka uç `c`'dir. `v help build` diğerlerini listeler ve olgunlukları değişir:

- `-b native` C olmadan makine koduna derler. Bir amd64 ana makinede Linux/amd64 ile sınırlıdır: Windows'ta `the amd64 backend currently
  supports only linux/amd64` ile durur.
- `-b js` Node gibi bir JS çalışma zamanı için JavaScript üretir. Derlemenizin neyi desteklediği için `v help
  build-js` kontrol edin - arka uç deneyseldir ve her V yapısı yolculuktan sağ çıkmaz.

Dağıtım için güvenli varsayılan C arka ucu olmaya devam eder: V'nin desteklediği her platforma ulaşır ve ikili dosya normal bir yerel çalıştırılabilirdir.

### İkili dosyayı gönderme

Küçük bir CLI için bir sürüm hattı:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` bir dosya biçimlendirme gerektirdiğinde başarısız olur ve `v vet` şüpheli yapıları bildirir - ikisi de iyi kapılardır. Her ikili dosyayı bir sağlama toplamıyla arşivleyin ve dosyalara bir kullanıcının README olmadan kurabileceği adlar verin.

Üretim V ikili dosyası V çalışma zamanını içinde taşır; hâlâ bağlandığı şey işletim sisteminin C kütüphanesidir. Statik bağlama o bağımlılığı bile kaldırır ve V'nin geçirdiği C araç zincirinin işidir:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` ve `-ldflags` C derleyicisine olduğu gibi geçirilir. musl tabanlı bir Linux'ta libc'yi `-musl` ile de sabitleyebilirsiniz, kütüphane kodundaki `$if musl ?` dalının kontrol ettiği şey budur.

### Container imajları

Sürüm ikili dosyası kendi kendine yeterli olduğundan çalışma zamanı aşaması önemsizdir. Çok aşamalı bir derleme derleyiciyi son imajın dışında tutar:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Varlıkları gömme

Bir CSS dosyasına ve bir favicon'a ihtiyaç duyan bir sunucu, ikili dosyanın içinde yaşadıklarında göndermesi daha kolaydır. `v bin2v` dosyaları V kaynağına çevirir:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

Üretilen dosya her dosyayı bir sabit olarak tutar:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` bayt dizisini tekrar bir `string`'e çevirir. Üretilen sabitler modüllerine özeldir, bu yüzden onları kullanan modüle üretin - yukarıdaki gibi genellikle `main`. Ardından ikili dosyanın çalışma dizini sürprizi olmaz: varlıklar her zaman oradadır.

### Araç zincirini güncelleme

`v up` derleyiciyi V deposundan en son sürüme günceller ve bu arada gömülü TinyCC'yi de kontrol eder:

```bash
v up
```

Onu sürümler arasında çalıştırın, bir sürümün ortasında değil - yeni bir derleyici, `-prod` derlemesinin hataya çevirdiği uyarılar ekleyebilir.

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| Hedef araç zinciri olmadan başka bir işletim sistemine çapraz bağlama | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` ve hedef araç zinciriyle derleyin, ya da hedefte derleyin |
| Bir Windows ana makineden `-os linux -arch arm64` | Gömülü sysroot yalnızca x86_64 çalışma zamanı dosyalarına sahiptir | arm64 için hedefte ya da CI'da derleyin |
| `-os`'un ikili dosyayı çalıştıracağını beklemek | Bir çapraz derleme ana makinede çalıştıramayacağınız bir dosya üretir | Onu hedefte (ya da bir emülatörde) çalıştırın |
| Varsayılan TinyCC ile `-prod` | `tcc is not allowed with -prod` | gcc ya da clang kullanın |
| Bir testte platforma bağlı çıktı | Beklenen çıktı işletim sistemine göre değişir | Platforma özgü dalları `$if` ile test edin ve dal başına assert yapın |
| Biçimlendirmeden önce commit etmek | `v fmt -verify` hattı başarısız kılar | `v fmt -w .` çalıştırın |

## Başvuru

| Bayrak / komut | Anlamı |
|---|---|
| `-o path` | Çıktı yolu; üst dizinler oluşturulur |
| `-os <os>` | Hedef işletim sistemi |
| `-os cross` | Taşınabilir C, tüm `$if` dalları koruma olarak korunur |
| `-arch <arch>` | Hedef CPU mimarisi |
| `-cc <compiler>` | Kullanılacak C derleyicisi |
| `-prod` | Optimize derleme; uyarıların çoğu hataya dönüşür |
| `-g` | Debug derlemesi; `$if debug` ayarlar |
| `-d flag[=value]` | Derleme zamanı tanımı, `$d` ile okunur |
| `-gc <mode>` | Çöp toplayıcı seçimi; `-gc none` onu kapatır |
| `-cflags <flag>` | C derleyicisine bir bayrak geçir |
| `-ldflags <flag>` | Bağlayıcıya bir bayrak geçir |
| `-musl` / `-glibc` | Hedef libc'yi sabitle |
| `-b <backend>` | `c` (varsayılan), `native`, `js`, ... |
| `v bin2v` | Dosyaları V kaynağı olarak göm |
| `v up` | V derleyicisini güncelle |
| `v fmt -verify .` / `v vet .` | Biçimlendirme ve lint kapıları |

## Alıştırmalar

1. Makinenizden Windows için bir "hello, world" çapraz derleyin ve ikili
   dosyanın tipini `file app.exe` ile kontrol edin.
2. Bir programa `-d version=` tanımı ekleyin ve onu `$d`'den yazdırın.
3. Derlendiği işletim sistemini yazdıran bir program yazın, onu iki hedef için
   `.c` çıktısına derleyin ve her üretilen dosyada seçilen dalı bulun.

# Kurulum

V kaynaktan derlenerek kurulur. V deposu bunu yapan derleme betiğini içerir ve sonuç, kurulacak çalışma zamanı olmayan tek bir çalıştırılabilir dosyadır. Bu bölüm [V deposundaki](https://github.com/vlang/v#installing-v-from-source) resmi talimatları izler.

## Neye ihtiyacınız var

- Bir C araç zinciri: `make` sizin için Tiny C Compiler'ı indirir, yani genellikle çalışan bir `git` ve bir kabuk yeterlidir. Ubuntu ve Debian'da önce derleme araçlarına ihtiyacınız olabilir:

```bash
sudo apt install git build-essential make
```

- Windows'ta `make` yerine `makev.bat` çalıştırın — CMD'de ya da PowerShell'de `./makev.bat`. `makev.bat -msvc` Visual Studio ile derler.
- FreeBSD, OpenBSD, NetBSD, DragonFly ve Solaris'te GNU `make` kurun ve `gmake` olarak çalıştırın.

## V'yi kurma

Tercih edilen yöntem, Linux, macOS, Windows, BSD'ler ve WSL'de aynı şekilde:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Bu birkaç saniye sürer. Bittiğinde derleyici o dizindeki `v` çalıştırılabilir dosyasıdır ve `[path to V repo]` herhangi bir yerde olabilir.

İlk örneği çalıştırın ve derleyici kendini kanıtlamış olur:

```bash
./v run examples/hello_world.v
```

Windows'ta CMD kabuğunda `v run examples/hello_world.v` ya da PowerShell'de `.\v run examples/hello_world.v`.

> **Not**
> Kaynaktan derleme, V dokümantasyonunun önerdiği yöntemdir ve her zaman çalışan bir derleyici üreten yöntemdir. Bir dağıtımın paketi - `pkg`, `gmake` hariç - geride kalabilir ve insanların karşılaştığı sorunlar neredeyse her zaman kaynak derlemesiyle değil eski bir paketle ilgilidir.

## V'yi PATH'inize ekleme

Her seferinde tam yolu yazmak yorucu olur, bu yüzden V'yi PATH'e ekleyin. V bunun için bir komut sunar: `v symlink`.

Unix'te `/usr/local/bin` içinde bir `v` sembolik bağlantısı oluşturur:

```bash
sudo ./v symlink
```

Başka bir dizin de olur: `./v symlink ~/.local/bin`.

Windows'ta yönetici olarak bir kabuk açın, V dizinine `cd` yapın ve şunu çalıştırın:

```bat
v symlink
```

Ardından kabuğunuzu ve editörünüzü yeniden başlatın, böylece ikisi de yeni PATH'i alır. `v symlink`'i tekrar çalıştırmaya gerek yoktur — V `v up` ve yeniden başlatmalar boyunca PATH'te kalır. Yalnızca V deposunu taşırsanız tekrar çalıştırın.

## Çalıştığını kontrol etme

```bash
v version
```

```console
V 0.5.3
```

`v version` sürümü yazdırır ve çıkar. Bir sürüm yazdırıyorsa hem derleyici hem de C araç zinciri çalışıyor demektir.

Daha güçlü bir kontrol için `v self`, derleyiciyi az önce derlediği derleyiciyle derler:

```bash
v self
```

## V'yi güncelleme

V sık güncellenir. `v up` en son kaynakları çeker ve yerinde yeniden derler; ayrıca paketlenmiş TCC ikili dosyalarını da tazeler:

```bash
v up
```

Sonrasında PATH değişikliği gerekmez — sembolik bağlantı hâlâ aynı çalıştırılabilir dosyayı gösterir.

## Bir şeyler ters gittiğinde

V ekibi bir [Kurulum Sorunları](https://github.com/vlang/v/discussions/categories/installation-issues) tartışma panosu tutar. Bir konu açmadan önce işletim sisteminiz için orada arama yapın ve bir bakımcının ihtiyaç duyduğu derleyici sürümünü, git durumunu ve C araç zinciri ayrıntılarını yazdıran `v doctor` çıktısını ekleyin.

## Alıştırmalar

1. V'yi kaynaktan kurun, `v version` çalıştırın, sonra `v up` çalıştırın ve tekrar `v version`.
2. `sudo ./v symlink` (Windows'ta `v symlink`) çalıştırın, kabuğunuzu yeniden başlatın ve `v`'nin ana dizininizden çalıştığını kontrol edin.
3. Örneklerden birini, `v examples/word_counter/word_counter.v`, derleyin ve örnek dosyasıyla çalıştırın.

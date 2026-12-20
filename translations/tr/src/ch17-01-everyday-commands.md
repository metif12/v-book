# Günlük komutlar

V kaynak kodunu biçimlendirir. `v fmt` biçimlendirilmiş kaynağı standart çıktıya yazar, yani dosyayı değiştiren şey `-w`'dir:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` ve `-c` ikisi de kontrol eder; `-c` ikisinin daha hızlısı, `-verify` ise daha kesinidir. Kaydetmede istediğiniz `-w`'dir. Bir kod bloğunu yazıldığı gibi bırakmak için `// vfmt off` ve `// vfmt on` ile sarın.

Varsayılan olarak `v fmt` kaldırılmış `json` modülünü `json2`'ye de taşır; import'lara dokunmamak için `-no-migrate-json2` geçin.

## v vet

Şüpheli kod yapılarını bildirir. Derleme değil doğruluk ve şekille ilgilidir, bu yüzden `v test`'ten önce çalıştırın:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Boşluk girintisi gibi stil kaymalarını da işaretler, bu da onu henüz `v fmt`'ten geçmemiş bir dosya için ucuz bir ikinci göz yapar.

## v test

Bir dizinin ya da dosyanın `_test.v` dosyalarını çalıştırır:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` fonksiyonları otomatik olarak çağrılır ve içlerindeki `assert` başarısızlığı konumuyla birlikte kaydeder.

### Belirli bir testi çalıştırma

`-run-only` bir glob deseni alır ve yalnızca eşleşen `test_` fonksiyonları çalışır. Eşleşen fonksiyonu olmayan bir dosya atlanır:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob'lar `*` ve `?` destekler - düzenli ifade değildirler. Desendeki bir yazım hatası hiçbir şeyle eşleşmez ve V yine başarı bildirir, bu yüzden toplamı kontrol edin.

### Daha fazla test seçeneği

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### Takip etme: v up ve v clean

`v up` V derleyicisini GitHub'dan günceller, sonra gömülü TinyCC'yi güncelleme için kontrol eder ve bir şey değiştiyse eski cache'leri temizler:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Bir derleme çalıştırılabilir dosyasını kaynakların yanına, onların adıyla bırakır. `v clean` tam olarak o adı kaldırır, başka hiçbir şeyi değil:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Derlemeler varsayılan olarak modül başına önbelleğe alınır: değişmeyen modüller ayrıştırılmış bildirimlerini ve yerel nesnelerini yeniden kullanır, bir projenin ikinci derlemesinin çok daha hızlı olmasının nedeni budur. `-nocache` bunu tek bir derleme için devre dışı bırakır ve önbelleğin eskimiş olduğundan şüphelendiğinizde `v wipe-cache` onu kaldırır. (Eski `-usecache` bayrağı gitti: önbellekleme artık öylece açık.)

## v doc

Bir modülün dokümantasyonunu doc yorumlarından üretir. Bir modül işaret edilmez, adlandırılır:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` her standart kütüphane modülünün dokümantasyonunu bir anda oluşturur. `-all` özel bildirimleri dahil eder, `-os cross` her platformun sembollerini belgeler ve `-check-examples` doc yorumlarındaki örnekleri çalıştırmadan derler.
## Derleyici aracılığıyla kod okuma

Üç komut her dosyayı okumadan bir kod tabanı hakkında soruları yanıtlar:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` olmadan `v ast` yazdırmak yerine `site/main.json` yazar. `v where` bir tür (`fn`, `struct`, `method`, `enum`, `const`, ...) ve bir ad alır ve `-mod main` onu projeye sınırlamadıkça vlib'de de arar. `v mod why` satır başına bir modül yazdırır, projeden sorduğunuz modüle kadar; hiçbir şeyin import etmediği bir modül için bunu söyler, harekete geçmeye değer durum budur.

## Proje hijyeni

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` dokümantasyon eksik olduğunda sıfırdan farklı çıkar, CI biçimi budur. `v check-md` bir markdown dosyasındaki V örneklerini derler - bu kitabın kendi `tools/code_check.vsh`'iyle aynı fikir - ve bozuk ya da biçimlendirilmemiş blokları bildirir. `v bump` `v.mod` içindeki (ya da adlandırdığınız dosyalardaki) sürüme benzeyen ilk satırı bulur ve onu artırır.

## Dosyaları gömme

`v bin2v` rastgele dosyaları V sabitlerine dönüştürür, böylece bir program görsellerini ve fontlarını diskten okumak yerine taşıyabilir:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Üretilen dosya `logo_png` ve `logo_png_len` tutar (özel sabitler, bu yüzden onları kullanan modüle üretin). `-w` olmadan kaynak stdout'a gider. Tek bir dosya için `$embed_file('logo.png')` aynısını derleme zamanında yapar.

## Bir derlemeyi kontrol etme

`-check` bir derleme bayrağıdır: her fonksiyonu tarar, ayrıştırır ve kontrol eder, bir ikili dosya üretmez.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"Bu hâlâ derleniyor mu" sorusunun hızlı yanıtıdır ve bir editörün kaydetmede çalıştırdığı şeydir. Yalnızca C derlemesi ya da bağlama sırasında ortaya çıkan hataları yakalamaz - onun için gerçek bir derleme gerekir.

## Çapraz derleme

V tek bir makineden başka işletim sistemleri ve mimariler için kod derleyebilir:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Çapraz Derleme ve Dağıtım](ch18-cross-compilation-and-deployment.md) üretim derlemelerini ve sürüm hattını kapsar.


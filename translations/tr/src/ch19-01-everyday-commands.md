# Everyday Commands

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

## v doc

Bir modülün dokümantasyonunu doc yorumlarından üretir. Bir modül işaret edilmez, adlandırılır:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` her standart kütüphane modülünün dokümantasyonunu bir anda oluşturur. `-all` özel bildirimleri dahil eder, `-os cross` her platformun sembollerini belgeler ve `-check-examples` doc yorumlarındaki örnekleri çalıştırmadan derler.

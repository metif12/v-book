# Bölüm 17: Araçlar

`v` komutu yalnızca bir derleyici değil, bir araç zinciridir. Bu bölüm gerçekten başvuracağınız komutları, her birinin ne yaptığını ve ne yazdırdığını kapsar.


## Bu bölümde

- [Günlük komutlar](ch17-01-everyday-commands.md)
- [Hata ayıklama ve script'ler](ch17-02-debugging-and-scripts.md)
- [Bir ifadeyi dump etmek](ch17-03-dumping-an-expression.md)
- [GPU shader'ları](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Paketler ve araçlar

Modüller [VPM](https://vpm.url4e.com)'den `~/.vmodules` içine kurulur:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Bir proje için çözümlenen bağımlılıklar `v.mod.lock` içinde kaydedilir ve `v install --locked` onları farklı çözümlemeyi reddeder.

`v link` geçerli projeyi `~/.vmodules` içine sembolik bağlar, bir modülü geliştirip aynı anda kullanmanın yolu budur. `v unlink` bunu geri alır.

`v tool NAME` adıyla bir araç modülünü derler ve çalıştırır, bir import onu nasıl çözerse öyle - hatırlanacak yol yok:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Yaygın hatalar

| Hata | Ne olur | Çözüm |
|---|---|---|
| `v fmt` çalıştırıp dosyanın değişmesini beklemek | Biçimlendirilmiş kaynak yazdırılır | `v fmt -w` kullanın |
| `v fmt -c`'yi tek CI kapısı olarak kullanmak | `-verify`'dan hızlı ama daha az kesindir | CI'da `-verify` kullanın |
| `-run-only` içinde bir yazım hatası | Hiçbir şey eşleşmez ve V 0 testle başarı bildirir | Deseni ve toplamı kontrol edin |
| `v -check`'in C hatalarını yakalamasını beklemek | Yalnızca V kodu ayrıştırılır ve kontrol edilir | Gerçek bir derleme de yapın |
| Bir CI hattında `v up` | Derlemenin altındaki derleyiciyi değiştirir | Bir sürümü sabitleyin |
| `v doctor`'u bir hata raporunda isteğe bağlı sanmak | vlib/derleyici uyuşmazlığı uyarılarını taşır | Tamamını yapıştırın |
| Bir script'te `v watch` çalıştırmak | Çalışmaya devam eder ve her değişiklikte yeniden çalışır | Bir terminalde çalıştırın |
| Kapsam dizinini yeniden kullanmak | Sayaçlar eklenir, yani rapor eskimiştir | Çalıştırmalar arasında silin |
| Bir script'te renkli tanılamaları ayrıştırmak | ANSI kaçış dizileri metni kirletir | `-nocolor`, ya da yapı için `-json-errors` |
| `v mcp install`'ın bir token gerektirmesini beklemek | Girdi derleyiciyi adlandırır, başka bir şeyi değil | Yapılandırılacak bir şey yok |

## Başvuru

| Komut | Neyi yanıtlar |
|---|---|
| `v fmt` | Kaynak biçimlendirilmiş mi? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Bir şeyler şüpheli görünüyor mu? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Testler geçiyor mu? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Bu modül neyi belgeliyor? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Bu dosyanın şekli ne? (`-p` stdout'a JSON için) |
| `v where` | Bu sembol nerede bildirilmiş? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Bu modülü ne import ediyor? |
| `v reduce` | Hâlâ başarısız olan en küçük kaynak ne? |
| `v cover` | Test çalıştırması neyi yürüttü? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Hangi genel fonksiyonların doc yorumu yok? (`-p`, `--verify`) |
| `v check-md` | Bu Markdown'daki V blokları derleniyor mu? |
| `v bump` | `v.mod` içindeki sürümü ilerlet (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Bu dosyaları V sabitleri olarak göm |
| `v time`, `v repeat`, `v retry` | Ne kadar sürüyor ve dengesiz mi? |
| `v mcp` | Bir kodlama ajanı bu derleyiciyle nasıl konuşur? (`serve`, `tools`, `install`) |
| `v skills` | Bu derleyici hangi ajan skill'lerini taşır? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | V kodu hâlâ derleniyor mu? |
| `v -json-errors`, `v -agent-errors` | Bir araç tanılamaları JSON olarak okuyabilir mi? (ajan biçimi JSON biçimini içerir) |
| `v -color`, `v -nocolor` | Tanılamalar ANSI renklerini korumalı mı? |
| `v -profile` | Program zamanını nerede harcıyor? |
| `v doctor`, `v env` | Bu kurulum ne yapıyor? |
| `v up`, `v clean` | Derleyiciyi güncelle, derleme artıklarını kaldır |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Paket yönetimi |
| `v link`, `v unlink` | Yerel bir checkout'u kurulu modül olarak kullan |
| `v tool` | Bir araç modülünü adıyla çalıştır |

## Alıştırmalar

1. Bir projede `v fmt -l .` çalıştırın, listedeki bir dosyayı `-w` ile biçimlendirin ve listeden kaybolduğunu doğrulayın.
2. İki `test_` fonksiyonu ekleyin, birini başarısız yapın ve yalnızca diğerini `-run-only` ile çalıştırın.
3. Küçük bir programı `-profile profile.txt` ile derleyin, sonra raporu dışlayıcı süreye göre sıralayın ve en yavaş fonksiyonu adlandırın.

## Sonraki

[Bölüm 18: Çapraz Derleme ve Dağıtım](ch18-cross-compilation-and-deployment.md)

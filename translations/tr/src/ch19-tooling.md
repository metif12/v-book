# Bölüm 19: Araçlar

`v` komutu yalnızca bir derleyici değil, bir araç zinciridir. Bu bölüm gerçekten başvuracağınız komutları, her birinin ne yaptığını ve ne yazdırdığını kapsar.

## Temeller

### v fmt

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

### v vet

Şüpheli kod yapılarını bildirir. Derleme değil doğruluk ve şekille ilgilidir, bu yüzden `v test`'ten önce çalıştırın:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Boşluk girintisi gibi stil kaymalarını da işaretler, bu da onu henüz `v fmt`'ten geçmemiş bir dosya için ucuz bir ikinci göz yapar.

### v test

Bir dizinin ya da dosyanın `_test.v` dosyalarını çalıştırır:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` fonksiyonları otomatik olarak çağrılır ve içlerindeki `assert` başarısızlığı konumuyla birlikte kaydeder.

#### Belirli bir testi çalıştırma

`-run-only` bir glob deseni alır ve yalnızca eşleşen `test_` fonksiyonları çalışır. Eşleşen fonksiyonu olmayan bir dosya atlanır:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob'lar `*` ve `?` destekler - düzenli ifade değildirler. Desendeki bir yazım hatası hiçbir şeyle eşleşmez ve V yine başarı bildirir, bu yüzden toplamı kontrol edin.

#### Daha fazla test seçeneği

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Bir modülün dokümantasyonunu doc yorumlarından üretir. Bir modül işaret edilmez, adlandırılır:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` her standart kütüphane modülünün dokümantasyonunu bir anda oluşturur. `-all` özel bildirimleri dahil eder, `-os cross` her platformun sembollerini belgeler ve `-check-examples` doc yorumlarındaki örnekleri çalıştırmadan derler.

## Derinlemesine

### Derleyici aracılığıyla kod okuma

Üç komut her dosyayı okumadan bir kod tabanı hakkında soruları yanıtlar:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`-p` olmadan `v ast` yazdırmak yerine `site/main.json` yazar. `v where` bir tür (`fn`, `struct`, `method`, `enum`, `const`, ...) ve bir ad alır ve `-mod main` onu projeye sınırlamadıkça vlib'de de arar. `v mod why` satır başına bir modül yazdırır, projeden sorduğunuz modüle kadar; hiçbir şeyin import etmediği bir modül için bunu söyler, harekete geçmeye değer durum budur.

### Kapsam

Kapsam iki adımlı bir süreçtir: `-coverage` ile derleyin, çalıştırın, sonra sayaçları okuyun.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Çalıştırmalar arasında kapsam dizinini silin: sayaçlar eklenir, yani eskimiş bir dizin artık var olmayan bir kapsamı bildirir. Yalnızca reflection üzerinden ulaşılabilen fonksiyonların derlenip sayılması için bazen `-no-skip-unused` gerekir.

### Bir derleyici hatasını küçültme

`v reduce` başarısız bir programı, hatayı hâlâ yeniden üreten en küçük kaynağa indirger:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` olmadan yalnızca bir C derleme hatası arar, yani bir denetleyici hatasının metni geçirilmelidir. Sonuç geçerli klasördeki `rpdc_<file>.v` içine düşer. Onu GitHub'da önceden doldurulmuş bir issue açan `v bug` ile eşleştirin, böylece rapor o sırada düzenlemekte olduğunuz dosya yerine minimal bir yeniden üretici taşır.

### Proje hijyeni

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` dokümantasyon eksik olduğunda sıfırdan farklı çıkar, CI biçimi budur. `v check-md` bir markdown dosyasındaki V örneklerini derler - bu kitabın kendi `tools/code_check.vsh`'iyle aynı fikir - ve bozuk ya da biçimlendirilmemiş blokları bildirir. `v bump` `v.mod` içindeki (ya da adlandırdığınız dosyalardaki) sürüme benzeyen ilk satırı bulur ve onu artırır.

### Dosyaları gömme

`v bin2v` rastgele dosyaları V sabitlerine dönüştürür, böylece bir program görsellerini ve fontlarını diskten okumak yerine taşıyabilir:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Üretilen dosya `logo_png` ve `logo_png_len` tutar (özel sabitler, bu yüzden onları kullanan modüle üretin). `-w` olmadan kaynak stdout'a gider. Tek bir dosya için `$embed_file('logo.png')` aynısını derleme zamanında yapar.

### Zamanlama ve tekrarlama

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time`, iki komuttan hangisinin gerçekten daha ucuz olduğunu merak ettiğinizde yanıttır. `v repeat` bir komutu birkaç kez çalıştırır ve bir ortalama ve yayılım bildirir; `-w` ısınma çalıştırmaları, `-s` seriler ve CI için `-m`/`-f` regresyon sınırlarıyla. `v retry` dengesiz ağ çağrıları ya da meşgul bir port içindir; `-r` ve `-t` sınırlarını değiştirir ve komuttan önceki `--` onun kendi bayraklarını V'nin ayrıştırıcısından uzak tutar.

### Kodlama ajanlarıyla konuşma: v mcp

V, derleyicinin kendisini araç olarak sunan bir Model Context Protocol (MCP) sunucusuyla gelir. MCP, kodlama ajanlarının ve editörlerin konuştuğu protokoldür; sunucu, bir ajanın tahmin etmek yerine V'ye soru sormasının yoludur.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Araçlar yalnızca derleyicinin yanıtlayabileceği soruları yanıtlar: bu projenin ne olduğunu (`v_project_info`), bir dosyanın ne bildirdiğini (`v_symbols`), bir konumda ne olduğunu (`v_symbol_at`), bir sembolün nerede kullanıldığını (`v_references`), bir stdlib imzasını (`v_stdlib_doc`), kodun tip kontrolünden geçip geçmediğini (`v_check`), testlerin geçip geçmediğini (`v_test_run`), bir veb uygulamasının rotalarını (`v_veb_routes`), artı biçimlendirici, yeniden adlandırma ve korumalı düzenleme araçlarını (`v_format`, `v_rename_symbol`, `v_edit_replace`). Ayrıştırıcı ve biçimlendirici süreç içinde çalışır, yani henüz derlenmeyen kod hakkında doğru yanıt verirler; `v_check` derleyiciyi çalıştırır, yani onun yanıtı bir derlemenin vereceği yanıttır.

Sunucuyu istemcinin JSON'unu elle düzenlemek yerine bir istemciye kaydedin:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Bildiği istemciler:

| İstemci | Kullanıcı dosyası | Proje dosyası | Anahtar |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed'in `settings.json`'u | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

`v mcp install`'ın yazdığı şekliyle bir opencode girdisi şöyle görünür:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Diğer istemciler tek bir `command` dizisi yerine bir `command` string'i artı bir `args` dizisi alır. Girdi, yükleyiciyi çalıştıran derleyiciyi tam yoluyla adlandırır, böylece `PATH` değiştiğinde çalışmaya devam eder. Yükleyici dosyayı metinsel olarak düzenler: girdinin etrafındaki yorumlar korunur, diğer ayarlara dokunulmaz ve geçersiz JSON yeniden yazılmak yerine bildirilir. Hiçbir token ya da kimlik bilgisi yazmaz - kimlik doğrulaması gereken bir şey yoktur.

Sunucu bağlandıktan sonra işe yarar bir döngü:

1. Bir kez `v_project_info`, modülü, derleyiciyi ve kökü öğrenmek için.
2. Bir dosyayı okumadan önce `v_symbols`; doc yorumlarını taşır.
3. Her değişiklikten sonra `v_check`; dosya, satır ve sütun döndürür.
4. Davranış için `v_test_run` - `v_check` yanlış bir sonucu yakalayamaz.

Sunucu ayrıca kaynaklar yayımlar: kurulu her yardım metni `v://help/<topic>` olarak okunabilir ve birlikte gelen skill'ler `skill://<name>/<path>` olarak okunabilir.

### Ajan skill'leri: v skills

Derleyici ayrıca ajan skill'leri - bir ajanın bir görevle eşleştiğinde yüklediği kısa talimat kümeleri - taşır. Bir skill, `SKILL.md` giriş noktası olan bir dizindir; kodlama ajanlarının zaten okuduğu düzen budur.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Proje skill'leri `.agents/skills/<name>/` içinde, global olanlar `~/.agents/skills/<name>/` içinde yaşar. Yalnızca işin ihtiyaç duyduğunu kurun: bir ajan adları ve açıklamaları bağlamında taşıyıp tam skill'i gerektiğinde yükleyebilir. Kurulum yazdıklarını skill dizinlerinin yanındaki `origin.json` içine kaydeder; `update` değişmemiş eski bir kopyayı (`stale`) yerel olarak düzenlenmiş olandan (`edited or unrecorded`) böyle ayırt eder. `--force` yerel düzenlemelerin üzerine yazar, `--dry-run` önizleme yapar ve `v up -skills` V'yi güncellerken global skill'leri tazeler.

### Ajana uygun derleyici çıktısı

Derleyici çıktısını okuyan bir ajan kaynak alıntısı değil yapı ister. Bunu üç bayrak kontrol eder:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` her hatayı, uyarıyı ve bildirimi stderr üzerinde satır başına bir JSON nesnesi olarak yazdırır; `file`, `line`, `col`, `end_line`, `end_col`, `severity` ve `message` alanlarıyla. Satırlar ve sütunlar 1'den başlar ve sütunlar bayt sayar.

`-agent-errors` `-json-errors`'ı içerir ve `error_code` (örneğin `E_CHECK_UNDEFINED_VAR` gibi kararlı bir kod), `context_snippet` (hatalı kaynak satırı), `explanation`, `suggested_fix`, `doc_url` ve `location` ekler. Kodlar V deposunun kökündeki `SKILL.md` içinde belgelenmiştir. `-ai-diagnostics` ve `-agent-diagnostics` takma ad olarak kabul edilir. `v mcp`, bu biçimi `v_check` ve `v_test_run` için otomatik olarak ister, yani MCP sunucusunu kullanan bir ajan bayrağı geçmeden onu alır.

`y`'nin tanımsız olduğu `x := y + 1` içeren bir dosya için `-agent-errors` şunu yazdırır (burada güzel biçimlendirilmiş; derleyici tek satırda yazdırır):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` ve `-nocolor` ANSI renklendirmeyi açık ya da kapalı zorlar; bir log dosyası ya da bir pipe `-nocolor` ister. `-W` uyarıları hataya dönüştürür, bir CI işinin istediği budur. Tanılamalar stderr'e gider, böylece stdout programın kendi çıktısı için temiz kalır.

### Bir derlemeyi kontrol etme

`-check` bir derleme bayrağıdır: her fonksiyonu tarar, ayrıştırır ve kontrol eder, bir ikili dosya üretmez.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

"Bu hâlâ derleniyor mu" sorusunun hızlı yanıtıdır ve bir editörün kaydetmede çalıştırdığı şeydir. Yalnızca C derlemesi ya da bağlama sırasında ortaya çıkan hataları yakalamaz - onun için gerçek bir derleme gerekir.

### Çapraz derleme

V tek bir makineden başka işletim sistemleri ve mimariler için kod derleyebilir:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Çapraz Derleme ve Dağıtım](ch21-cross-compilation-and-deployment.md) üretim derlemelerini ve sürüm hattını kapsar.

### Profil çıkarma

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
[Performans ve Benchmarking](ch22-performance-and-benchmarking.md) deseni içerir.

### Tanılama: v doctor ve v env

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

### Takip etme: v up ve v clean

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

[Bölüm 20: Final Projesi: Web Uygulaması](ch20-final-project.md)

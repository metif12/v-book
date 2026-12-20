# Working with Coding Agents

## Kodlama ajanlarıyla konuşma: v mcp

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

## Ajan skill'leri: v skills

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

## Ajana uygun derleyici çıktısı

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

## Next

[Bölüm 18: Çapraz Derleme ve Dağıtım](ch18-cross-compilation-and-deployment.md)

# Working with Coding Agents

## Berbicara dengan agen coding: v mcp

V menyertakan server Model Context Protocol (MCP) yang mengekspos kompiler itu sendiri sebagai tool. MCP adalah protokol yang dipakai agen coding dan editor; server inilah cara agen bertanya kepada V alih-alih menebak.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Tool-nya menjawab pertanyaan yang hanya bisa dijawab kompiler: proyek apa ini (`v_project_info`), apa yang dideklarasikan sebuah file (`v_symbols`), apa yang ada di sebuah posisi (`v_symbol_at`), di mana sebuah simbol dipakai (`v_references`), signature stdlib (`v_stdlib_doc`), apakah kode lolos type-check (`v_check`), apakah test-nya lulus (`v_test_run`), route aplikasi veb (`v_veb_routes`), plus tool formatter, rename dan guarded-edit (`v_format`, `v_rename_symbol`, `v_edit_replace`). Parser dan formatter berjalan dalam proses, jadi mereka menjawab dengan benar tentang kode yang belum bisa dikompilasi; `v_check` menjalankan kompiler, jadi jawabannya sama dengan yang diberikan sebuah build.

Daftarkan server ke klien alih-alih mengedit JSON-nya secara manual:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Klien yang dikenal:

| Klien | File pengguna | File proyek | Key |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` milik Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Entri opencode, seperti yang ditulis `v mcp install`, terlihat seperti ini:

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

Klien lain menerima string `command` plus array `args`, bukan satu array `command`. Entri itu menyebut kompiler yang menjalankan installer, dengan path lengkapnya, sehingga tetap bekerja ketika `PATH` berubah. Installer mengedit file secara tekstual: komentar di sekitar entri tetap ada, pengaturan lain tidak tersentuh, dan JSON yang tidak valid dilaporkan, bukan ditulis ulang. Ia tidak menulis token atau kredensial - tidak ada yang perlu diautentikasi.

Alur yang berguna setelah server terhubung:

1. `v_project_info` sekali, untuk mengetahui modul, kompiler dan root.
2. `v_symbols` sebelum membaca file; ia membawa komentar dokumentasinya.
3. `v_check` setelah setiap perubahan; ia mengembalikan file, baris dan kolom.
4. `v_test_run` untuk perilaku - `v_check` tidak bisa menangkap hasil yang salah.

Server juga menerbitkan resource: setiap teks help yang terpasang bisa dibaca sebagai `v://help/<topic>`, dan skill yang dibundel bisa dibaca sebagai `skill://<name>/<path>`.

## Skill agen: v skills

Kompiler juga membawa skill agen - kumpulan instruksi pendek yang dimuat agen ketika sebuah tugas cocok dengannya. Sebuah skill adalah direktori dengan titik masuk `SKILL.md`, tata letak yang sudah dibaca agen coding.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Skill proyek tinggal di `.agents/skills/<name>/` dan yang global di `~/.agents/skills/<name>/`. Pasang hanya yang dibutuhkan pekerjaan: agen bisa membawa nama dan deskripsinya di konteksnya dan memuat skill lengkap sesuai kebutuhan. Instalasi mencatat apa yang ditulisnya di `origin.json` di samping direktori skill, yang dengannya `update` membedakan salinan lama yang tidak berubah (`stale`) dari yang diedit lokal (`edited or unrecorded`). `--force` menimpa editan lokal, `--dry-run` menampilkan pratinjau, dan `v up -skills` menyegarkan skill global saat memperbarui V.

## Output kompiler yang ramah agen

Agen yang membaca output kompiler menginginkan struktur, bukan potongan sumber. Tiga flag mengatur itu:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` mencetak setiap error, peringatan dan notice sebagai satu objek JSON per baris ke stderr, dengan `file`, `line`, `col`, `end_line`, `end_col`, `severity` dan `message`. Baris dan kolom mulai dari 1 dan kolom dihitung per byte.

`-agent-errors` menyiratkan `-json-errors` dan menambahkan `error_code` (kode stabil seperti `E_CHECK_UNDEFINED_VAR`), `context_snippet` (baris sumber yang bermasalah), `explanation`, `suggested_fix`, `doc_url` dan `location`. Kode-kodenya didokumentasikan di `SKILL.md` di akar repositori V. `-ai-diagnostics` dan `-agent-diagnostics` diterima sebagai alias. `v mcp` meminta bentuk ini untuk `v_check` dan `v_test_run` secara otomatis, jadi agen yang memakai server MCP mendapatkannya tanpa memberikan flag.

Untuk file yang berisi `x := y + 1` di mana `y` tidak terdefinisi, `-agent-errors` mencetak ini (dirapikan di sini; kompiler mencetaknya dalam satu baris):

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

`-color` dan `-nocolor` memaksa pewarnaan ANSI menyala atau mati; file log atau pipe menginginkan `-nocolor`. `-W` mengubah peringatan menjadi error, yang diinginkan sebuah job CI. Diagnostik menuju stderr, jadi stdout tetap bersih untuk output program itu sendiri.

## Next

[Bab 18: Kompilasi Silang dan Deployment](ch18-cross-compilation-and-deployment.md)

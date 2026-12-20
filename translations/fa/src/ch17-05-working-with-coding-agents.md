# کار با ایجنت‌های کدنویسی

## صحبت با عامل‌های کدنویسی: v mcp

V یک سرور Model Context Protocol (MCP) دارد که خود کامپایلر را به عنوان ابزار در معرض می‌گذارد. MCP پروتکلی است که عامل‌های کدنویسی و ویرایشگرها با آن صحبت می‌کنند؛ سرور راهی است که یک عامل به جای حدس زدن از V پرسش می‌کند.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

ابزارها به پرسش‌هایی پاسخ می‌دهند که فقط کامپایلر می‌تواند: این چه پروژه‌ای است (`v_project_info`)، یک فایل چه اعلان می‌کند (`v_symbols`)، در یک موقعیت چیست (`v_symbol_at`)، یک نماد کجا استفاده می‌شود (`v_references`)، امضای یک تابع کتابخانه استاندارد (`v_stdlib_doc`)، آیا کد از نظر نوع درست است (`v_check`)، آیا تست‌ها پاس می‌شوند (`v_test_run`)، مسیرهای یک برنامه veb (`v_veb_routes`)، به علاوه ابزارهای قالب‌بند، تغییر نام و ویرایش گارددار (`v_format`، `v_rename_symbol`، `v_edit_replace`).
تجزیه‌کننده و قالب‌بند در همان فرایند اجرا می‌شوند، پس درباره کدی که هنوز کامپایل نمی‌شود هم درست پاسخ می‌دهند؛ `v_check` کامپایلر را اجرا می‌کند، پس پاسخش همان چیزی است که یک ساخت می‌داد.

سرور را با یک کلاینت ثبت کنید به جای ویرایش دستی JSON آن:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

کلاینت‌هایی که می‌شناسد:

| کلاینت | فایل کاربر | فایل پروژه | کلید |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` خود Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

یک ورودی opencode، همان‌طور که `v mcp install` می‌نویسدش، این‌طور است:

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

کلاینت‌های دیگر به جای یک آرایه `command`، یک رشته `command` به علاوه یک آرایه `args` می‌گیرند. ورودی کامپایلری را که نصب‌کننده را اجرا کرده با مسیر کاملش نام می‌برد، پس وقتی `PATH` تغییر کند هم کار می‌کند. نصب‌کننده فایل را متنی ویرایش می‌کند: کامنت‌های اطراف ورودی زنده می‌مانند، تنظیمات دیگر دست‌نخورده می‌مانند، و JSON نامعتبر گزارش می‌شود نه بازنویسی. هیچ توکن یا اعتبارنامه‌ای نمی‌نویسد - چیزی برای احراز هویت وجود ندارد.

یک حلقه مفید پس از اتصال سرور:

1. `v_project_info` یک بار، برای شناخت ماژول، کامپایلر و ریشه.
2. `v_symbols` پیش از خواندن یک فایل؛ کامنت‌های مستندات را با خود دارد.
3. `v_check` پس از هر تغییر؛ فایل، خط و ستون را برمی‌گرداند.
4. `v_test_run` برای رفتار - `v_check` نمی‌تواند یک نتیجه اشتباه را بگیرد.

سرور منابع هم منتشر می‌کند: هر متن راهنمای نصب‌شده به صورت `v://help/<topic>` خواندنی است و مهارت‌های همراه به صورت `skill://<name>/<path>`.

## مهارت‌های عامل: v skills

کامپایلر مهارت‌های عامل را هم حمل می‌کند - مجموعه‌های دستور کوتاه که یک عامل وقتی کاری با آن‌ها منطبق باشد بارگذاری می‌کند. یک مهارت پوشه‌ای با نقطه ورود `SKILL.md` است، همان چیدمانی که عامل‌های کدنویسی از قبل می‌خوانند.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

مهارت‌های پروژه در `.agents/skills/<name>/` و مهارت‌های سراسری در `~/.agents/skills/<name>/` زندگی می‌کنند. فقط آنچه کار لازم دارد را نصب کنید: یک عامل می‌تواند نام‌ها و توضیحات را در context خود حمل کند و مهارت کامل را در صورت نیاز بارگذاری کند. نصب آنچه نوشته را در `origin.json` کنار پوشه‌های مهارت ثبت می‌کند، که `update` با آن یک کپی قدیمی تغییرنکرده (`stale`) را از یک کپی ویرایش‌شده محلی (`edited or unrecorded`) تشخیص می‌دهد. `--force` ویرایش‌های محلی را بازنویسی می‌کند، `--dry-run` پیش‌نمایش می‌دهد، و `v up -skills` هنگام به‌روزرسانی V مهارت‌های سراسری را تازه می‌کند.

## خروجی کامپایلر دوستدار عامل

عاملی که خروجی کامپایلر را می‌خواند ساختار می‌خواهد، نه تکه‌ای از سورس. سه فلگ این را کنترل می‌کنند:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` هر خطا، هشدار و اعلان را به صورت یک شیء JSON در هر خط روی stderr چاپ می‌کند، با `file`، `line`، `col`، `end_line`، `end_col`، `severity` و `message`. خطوط و ستون‌ها از ۱ شروع می‌شوند و ستون‌ها بایت می‌شمارند.

`-agent-errors` مستلزم `-json-errors` است و `error_code` (کدی پایدار مثل `E_CHECK_UNDEFINED_VAR`)، `context_snippet` (خط سورس خطادار)، `explanation`، `suggested_fix`، `doc_url` و `location` را اضافه می‌کند. کدها در `SKILL.md` در ریشه مخزن V مستند شده‌اند. `-ai-diagnostics` و `-agent-diagnostics` به عنوان نام‌های مستعار پذیرفته می‌شوند. `v mcp` این شکل را برای `v_check` و `v_test_run` خودکار درخواست می‌کند، پس عاملی که از سرور MCP استفاده می‌کند آن را بدون پاس دادن فلگ می‌گیرد.

برای فایلی شامل `x := y + 1` که `y` در آن تعریف نشده، `-agent-errors` این را چاپ می‌کند (اینجا چاپ‌آراسته؛ کامپایلر آن را در یک خط چاپ می‌کند):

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

`-color` و `-nocolor` رنگ‌آمیزی ANSI را روشن یا خاموش تحمیل می‌کنند؛ یک فایل لاگ یا یک pipe `-nocolor` می‌خواهد. `-W` هشدارها را به خطا تبدیل می‌کند، که چیزی است یک کار CI می‌خواهد. تشخیص‌ها به stderr می‌روند، پس stdout برای خروجی خود برنامه پاک می‌ماند.

## Next

[فصل ۱۸: کامپایل متقابل و انتشار](ch18-cross-compilation-and-deployment.md)

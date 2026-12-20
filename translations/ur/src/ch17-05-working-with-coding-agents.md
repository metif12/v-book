# Working with Coding Agents

## کوڈنگ ایجنٹس سے بات: v mcp

V ایک Model Context Protocol (MCP) سرور دیتا ہے جو خود کمپائلر کو ٹولز کے طور پر ظاہر کرتا ہے۔ MCP وہ پروٹوکول ہے جو کوڈنگ ایجنٹس اور ایڈیٹرز بولتے ہیں؛ سرور وہ طریقہ ہے جس سے ایجنٹ اندازہ لگانے کے بجائے V سے سوال پوچھتا ہے۔

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

یہ ٹولز وہ سوالات حل کرتے ہیں جو صرف کمپائلر جواب دے سکتا ہے: یہ کون سا پروجیکٹ ہے (`v_project_info`)، فائل کیا اعلان کرتی ہے (`v_symbols`)، کسی مقام پر کیا ہے (`v_symbol_at`)، کوئی علامت کہاں استعمال ہوتی ہے (`v_references`)، stdlib کا سگنیچر (`v_stdlib_doc`)، کوڈ ٹائپ چیک ہوتا ہے یا نہیں (`v_check`)، ٹیسٹ پاس ہوتے ہیں یا نہیں (`v_test_run`)، veb ایپ کے راستے (`v_veb_routes`)، نیز فارمیٹر، رینیم اور گارڈڈ ایڈٹ ٹولز (`v_format`، `v_rename_symbol`، `v_edit_replace`)۔
پارسر اور فارمیٹر اسی عمل میں چلتے ہیں، اس لیے وہ ایسے کوڈ کے بارے میں بھی درست جواب دیتے ہیں جو ابھی کمپائل نہیں ہوتا؛ `v_check` کمپائلر چلاتا ہے، اس لیے اس کا جواب وہی ہے جو بلڈ دیتا۔

کلائنٹ کی JSON ہاتھ سے ایڈٹ کرنے کے بجائے سرور کو رجسٹر کریں:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

جن کلائنٹس کو یہ جانتا ہے:

| کلائنٹ | صارف فائل | پروجیکٹ فائل | کی |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed's `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

ایک opencode اندراج، جیسا `v mcp install` لکھتا ہے، ایسا دکھتا ہے:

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

باقی کلائنٹس ایک `command` ارے کے بجائے ایک `command` اسٹرنگ اور ایک `args` ارے لیتے ہیں۔ اندراج اس کمپائلر کو اس کے مکمل راستے سے نام دیتا ہے جس نے انسٹالر چلایا، اس لیے `PATH` بدلنے پر بھی یہ کام کرتا رہتا ہے۔ انسٹالر فائل کو متنی طور پر ایڈٹ کرتا ہے: اندراج کے آس پاس کے تبصرے بچ جاتے ہیں، باقی سیٹنگز کو ہاتھ نہیں لگتا، اور غلط JSON دوبارہ لکھنے کے بجائے رپورٹ ہوتی ہے۔ یہ کوئی ٹوکن یا کریڈنشل نہیں لکھتا - تصدیق کرنے کو کچھ نہیں۔

سرور جڑ جانے کے بعد ایک مفید لوپ:

1. `v_project_info` ایک بار، ماڈیول، کمپائلر اور روٹ جاننے کے لیے۔
2. فائل پڑھنے سے پہلے `v_symbols`؛ یہ ڈاک تبصرے ساتھ رکھتا ہے۔
3. ہر تبدیلی کے بعد `v_check`؛ یہ فائل، لائن اور کالم دیتا ہے۔
4. رویے کے لیے `v_test_run` - `v_check` غلط نتیجہ نہیں پکڑ سکتا۔

سرور وسائل بھی شائع کرتا ہے: ہر انسٹال شدہ ہیلپ متن `v://help/<topic>` کے طور پر پڑھا جا سکتا ہے، اور شامل ہنر `skill://<name>/<path>` کے طور پر۔

## ایجنٹ ہنر: v skills

کمپائلر ایجنٹ ہنر بھی رکھتا ہے - مختصر ہدایات کے مجموعے جو ایجنٹ اس وقت لوڈ کرتا ہے جب کوئی کام ان سے مطابق ہو۔ ہنر ایک ڈائریکٹری ہے جس کا اندراجی نقطہ `SKILL.md` ہے، وہی ترتیب جو کوڈنگ ایجنٹس پہلے ہی پڑھتے ہیں۔

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

پروجیکٹ ہنر `.agents/skills/<name>/` میں رہتے ہیں اور عالمی `~/.agents/skills/<name>/` میں۔ صرف وہی انسٹال کریں جس کی کام کو ضرورت ہو: ایجنٹ نام اور وضاحتیں اپنے کانٹیکسٹ میں رکھ کر پورا ہنر ضرورت پر لوڈ کر سکتا ہے۔ انسٹالیشن جو کچھ لکھا وہ ہنر ڈائریکٹریز کے ساتھ `origin.json` میں ریکارڈ کرتی ہے، اسی سے `update` بغیر تبدیلی والی پرانی کاپی (`stale`) کو مقامی طور پر ایڈٹ شدہ (`edited or unrecorded`) سے پہچانتا ہے۔ `--force` مقامی ایڈٹس اوور رائٹ کرتا ہے، `--dry-run` پیش منظر دکھاتا ہے، اور `v up -skills`، V اپ ڈیٹ کرتے ہوئے عالمی ہنر تازہ کرتا ہے۔

## ایجنٹ کے لیے موزوں کمپائلر آؤٹ پٹ

کمپائلر آؤٹ پٹ پڑھنے والا ایجنٹ ڈھانچہ چاہتا ہے، سورس کا اقتباس نہیں۔ تین فلیگز اسے کنٹرول کرتے ہیں:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` ہر خرابی، وارننگ اور نوٹس کو stderr پر ایک JSON آبجیکٹ فی لائن پرنٹ کرتا ہے، `file`، `line`، `col`، `end_line`، `end_col`، `severity` اور `message` کے ساتھ۔ لائنیں اور کالم 1 سے شروع ہوتے ہیں اور کالم بائٹس گنتے ہیں۔

`-agent-errors` کا مطلب `-json-errors` بھی ہے اور یہ `error_code` (ایک مستحکم کوڈ جیسا `E_CHECK_UNDEFINED_VAR`)، `context_snippet` (خرابی والی سورس لائن)، `explanation`، `suggested_fix`، `doc_url` اور `location` مزید کرتا ہے۔ کوڈز V ریپوزٹری کی جڑ میں `SKILL.md` میں دستاویز شدہ ہیں۔ `-ai-diagnostics` اور `-agent-diagnostics` بطور عرف قبول کیے جاتے ہیں۔ `v mcp`، `v_check` اور `v_test_run` کے لیے یہ شکل خودکار طور پر مانگتا ہے، اس لیے MCP سرور استعمال کرنے والے ایجنٹ کو فلیگ دیے بغیر مل جاتی ہے۔

ایسی فائل کے لیے جس میں `x := y + 1` ہو اور `y` غیر متعین ہو، `-agent-errors` یہ پرنٹ کرتا ہے (یہاں خوبصورت انداز میں؛ کمپائلر اسے ایک لائن میں پرنٹ کرتا ہے):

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

`-color` اور `-nocolor` ANSI رنگت کو زبردستی چالو یا بند کرتے ہیں؛ لاگ فائل یا پائپ کو `-nocolor` چاہیے۔ `-W` وارننگز کو خرابیوں میں بدلتا ہے، جو CI جاب چاہتی ہے۔ تشخیص stderr پر جاتی ہے، اس لیے stdout پروگرام کے اپنے آؤٹ پٹ کے لیے صاف رہتا ہے۔

## Next

[باب ۱۸: کراس کمپائلیشن اور تعیناتی](ch18-cross-compilation-and-deployment.md)

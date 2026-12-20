# Working with Coding Agents

## التحدث إلى وكلاء البرمجة: v mcp

تشحن V خادم Model Context Protocol (MCP) يعرّض المصرِّف نفسه
كأدوات. MCP هو البروتوكول الذي تتحدثه وكلاء البرمجة والمحررات؛ والخادم
هو كيف يسأل الوكيل V بدلاً من التخمين.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

الأدوات تجيب عن أسئلة يعرفها المصرِّف فقط: ما هذا المشروع
(`v_project_info`)، وما يعلنه ملف (`v_symbols`)، وما يوجد عند موضع
(`v_symbol_at`)، وأين يُستخدم رمز (`v_references`)، وتوقيع دالة
من المكتبة القياسية (`v_stdlib_doc`)، وهل الكود يتحقق نوعياً (`v_check`)،
وهل تنجح الاختبارات (`v_test_run`)، ومسارات تطبيق veb (`v_veb_routes`)،
إضافةً إلى أدوات التنسيق وإعادة التسمية والتحرير المحروس (`v_format`،
`v_rename_symbol`، `v_edit_replace`).
المحلل والمنسق يعملان داخل العملية، فيجيبان بدقة عن كود
لا يُصرَّف بعد؛ و`v_check` يشغّل المصرِّف، فإجابته هي ما سيعطيه
البناء.

سجّل الخادم مع عميل بدلاً من تحرير JSON الخاص به يدوياً:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

العملاء الذين يعرفهم:

| العميل | ملف المستخدم | ملف المشروع | المفتاح |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` الخاص بـ Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

مدخل opencode، كما يكتبه `v mcp install`، يبدو هكذا:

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

العملاء الآخرون يأخذون نص `command` مع مصفوفة `args` بدلاً من مصفوفة
`command` واحدة. المدخل يسمّي المصرِّف الذي شغّل المثبّت، بمساره
الكامل، فيظل يعمل عندما يتغير `PATH`. والمثبّت يحرّر الملف
نصياً: التعليقات حول المدخل تبقى، والإعدادات الأخرى لا تُمس،
وJSON غير الصالح يُبلَّغ عنه بدلاً من إعادة كتابته. ولا يكتب أي رمز أو
بيانات اعتماد - لا شيء للمصادقة.

حلقة مفيدة بعد اتصال الخادم:

1. `v_project_info` مرة واحدة، لمعرفة الوحدة والمصرِّف والجذر.
2. `v_symbols` قبل قراءة ملف؛ يحمل تعليقات التوثيق.
3. `v_check` بعد كل تغيير؛ يعيد الملف والسطر والعمود.
4. `v_test_run` للسلوك - لا يستطيع `v_check` التقاط نتيجة خاطئة.

ينشر الخادم أيضاً موارد: كل نص مساعدة مثبّت قابل للقراءة
كـ `v://help/<topic>`، والمهارات المرفقة قابلة للقراءة كـ
`skill://<name>/<path>`.

## مهارات الوكلاء: v skills

يحمل المصرِّف أيضاً مهارات للوكلاء - مجموعات تعليمات قصيرة
يحمّلها الوكيل عندما تطابقها مهمة. المهارة مجلد بنقطة دخول
`SKILL.md`، وهو التخطيط الذي تقرأه وكلاء البرمجة بالفعل.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

مهارات المشروع تعيش في `.agents/skills/<name>/` والمهارات العامة في
`~/.agents/skills/<name>/`. ثبّت فقط ما يحتاجه العمل: يستطيع الوكيل حمل
الأسماء والأوصاف في سياقه وتحميل المهارة الكاملة عند الطلب.
ويسجّل المثبّت ما كتبه في `origin.json` بجانب مجلدات
المهارات، وهكذا يميّز `update` النسخة القديمة غير المتغيرة (`stale`) عن
نسخة معدّلة محلياً (`edited or unrecorded`). و`--force` يستبدل التعديلات المحلية،
و`--dry-run` يعاين، و`v up -skills` يحدّث المهارات العامة أثناء
تحديث V.

## مخرجات المصرِّف الصديقة للوكلاء

الوكيل الذي يقرأ مخرجات المصرِّف يريد بنية، لا مقتطف مصدر. ثلاثة
أعلام تتحكم بذلك:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` يطبع كل خطأ وتحذير وملاحظة ككائن JSON واحد لكل سطر
على stderr، مع `file` و`line` و`col` و`end_line` و`end_col` و`severity` و
`message`. الأسطر والأعمدة تبدأ من 1 والأعمدة تُعدّ بالبايتات.

`-agent-errors` يستلزم `-json-errors` ويضيف `error_code` (رمز ثابت مثل
`E_CHECK_UNDEFINED_VAR`)، و`context_snippet` (سطر المصدر المخالف)،
و`explanation`، و`suggested_fix`، و`doc_url`، و`location`. الرموز
موثقة في `SKILL.md` في جذر مستودع V. و`-ai-diagnostics` و
`-agent-diagnostics` مقبولان كأسماء بديلة. و`v mcp` يطلب هذا الشكل
لـ `v_check` و`v_test_run` تلقائياً، فيحصل عليه الوكيل الذي يستخدم خادم
MCP دون تمرير العلم.

لملف يحتوي `x := y + 1` حيث `y` غير معرّف، يطبع `-agent-errors`
هذا (منسّق هنا للقراءة؛ المصرِّف يطبعه على سطر واحد):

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

`-color` و`-nocolor` يفرضان تلوين ANSI أو يلغياه؛ ملف سجل أو أنبوب
يريد `-nocolor`. و`-W` يحوّل التحذيرات إلى أخطاء، وهو ما تريده مهمة CI.
التشخيصات تذهب إلى stderr، فيبقى stdout نظيفاً لمخرجات البرنامج نفسه.

## Next

[الفصل 18: التصريف المتقاطع والنشر](ch18-cross-compilation-and-deployment.md)

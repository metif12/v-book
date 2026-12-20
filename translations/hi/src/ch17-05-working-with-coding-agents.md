# Working with Coding Agents

## कोडिंग एजेंट्स से बात करना: v mcp

V एक Model Context Protocol (MCP) सर्वर के साथ आता है जो खुद कंपाइलर को टूल्स के रूप
में उजागर करता है। MCP वह प्रोटोकॉल है जो कोडिंग एजेंट्स और एडिटर बोलते हैं; सर्वर वह
ज़रिया है जिससे एजेंट अनुमान लगाने के बजाय V से सवाल पूछता है।

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

ये टूल वे सवाल हल करते हैं जिनके जवाब सिर्फ़ कंपाइलर दे सकता है: यह कौन सा प्रोजेक्ट है
(`v_project_info`), कोई फ़ाइल क्या घोषित करती है (`v_symbols`), किसी जगह पर क्या है
(`v_symbol_at`), कोई सिंबल कहाँ इस्तेमाल होता है (`v_references`), किसी stdlib फ़ंक्शन का
सिग्नेचर (`v_stdlib_doc`), कोड टाइप-चेक होता है या नहीं (`v_check`), टेस्ट पास होते हैं या
नहीं (`v_test_run`), किसी veb ऐप के रूट्स (`v_veb_routes`), साथ में फ़ॉर्मेटर, रीनेम और
गार्डेड-एडिट टूल्स (`v_format`, `v_rename_symbol`, `v_edit_replace`)।
पार्सर और फ़ॉर्मेटर प्रोसेस के अंदर चलते हैं, इसलिए जो कोड अभी कंपाइल नहीं होता उसके बारे
में भी वे सही जवाब देते हैं; `v_check` कंपाइलर चलाता है, इसलिए उसका जवाब वही है जो कोई
बिल्ड देता।

सर्वर को क्लाइंट के साथ रजिस्टर करें, उसकी JSON हाथ से संपादित करने के बजाय:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

जिन क्लाइंट्स को यह जानता है:

| क्लाइंट | यूज़र फ़ाइल | प्रोजेक्ट फ़ाइल | Key |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed की `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

एक opencode एंट्री, जैसी `v mcp install` लिखता है, ऐसी दिखती है:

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

बाकी क्लाइंट्स एक `command` ऐरे के बजाय एक `command` स्ट्रिंग और एक `args` ऐरे लेते हैं।
एंट्री इंस्टॉलर चलाने वाले कंपाइलर को उसके पूरे पाथ से नाम देती है, इसलिए `PATH` बदलने
पर भी यह काम करती रहती है। इंस्टॉलर फ़ाइल को टेक्स्ट के रूप में संपादित करता है: एंट्री के
आसपास के कमेंट बचे रहते हैं, बाकी सेटिंग्स अछूती रहती हैं, और अमान्य JSON को फिर से
लिखने के बजाय रिपोर्ट किया जाता है। यह कोई टोकन या क्रेडेंशियल नहीं लिखता - यहाँ
ऑथेंटिकेट करने को कुछ नहीं है।

सर्वर कनेक्ट होने के बाद एक काम का लूप:

1. `v_project_info` एक बार, मॉड्यूल, कंपाइलर और रूट जानने के लिए।
2. किसी फ़ाइल को पढ़ने से पहले `v_symbols`; इसमें डॉक कमेंट्स भी आते हैं।
3. हर बदलाव के बाद `v_check`; यह फ़ाइल, लाइन और कॉलम लौटाता है।
4. बर्ताव के लिए `v_test_run` - `v_check` गलत नतीजा नहीं पकड़ सकता।

सर्वर रिसोर्स भी प्रकाशित करता है: हर इंस्टॉल किया हुआ हेल्प टेक्स्ट `v://help/<topic>`
के रूप में पढ़ा जा सकता है, और बंडल की स्किल्स `skill://<name>/<path>` के रूप में।

## एजेंट स्किल्स: v skills

कंपाइलर एजेंट स्किल्स भी ले चलता है - छोटे निर्देश सेट जिन्हें एजेंट तब लोड करता है जब
कोई काम उनसे मेल खाता है। एक स्किल एक डायरेक्टरी है जिसमें `SKILL.md` एंट्री पॉइंट होता
है, वही लेआउट जो कोडिंग एजेंट्स पहले से पढ़ते हैं।

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

प्रोजेक्ट स्किल्स `.agents/skills/<name>/` में रहती हैं और ग्लोबल वाली
`~/.agents/skills/<name>/` में। सिर्फ़ वही इंस्टॉल करें जो काम को चाहिए: एजेंट नाम और
विवरण अपने कॉन्टेक्स्ट में ले चल सकता है और पूरी स्किल ज़रूरत पर लोड कर सकता है।
इंस्टॉलेशन जो लिखा वह स्किल डायरेक्टरियों के बगल में `origin.json` में दर्ज करता है, और
इसी से `update` एक अनछुई पुरानी कॉपी (`stale`) को लोकल रूप से संपादित कॉपी
(`edited or unrecorded`) से अलग पहचानता है। `--force` लोकल बदलावों को ओवरराइट करता है,
`--dry-run` पहले दिखाता है, और `v up -skills` V अपडेट करते समय ग्लोबल स्किल्स ताज़ा करता है।

## एजेंट-अनुकूल कंपाइलर आउटपुट

कंपाइलर आउटपुट पढ़ता एजेंट सोर्स के अंश के बजाय संरचना चाहता है। तीन फ़्लैग इसे
नियंत्रित करते हैं:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` हर एरर, चेतावनी और सूचना को stderr पर प्रति पंक्ति एक JSON ऑब्जेक्ट के
रूप में प्रिंट करता है, जिसमें `file`, `line`, `col`, `end_line`, `end_col`, `severity`
और `message` होते हैं। लाइनें और कॉलम 1 से शुरू होते हैं और कॉलम बाइट गिनते हैं।

`-agent-errors` का मतलब `-json-errors` भी है और यह `error_code` (जैसे
`E_CHECK_UNDEFINED_VAR` जैसा स्थिर कोड), `context_snippet` (दोषी सोर्स लाइन),
`explanation`, `suggested_fix`, `doc_url` और `location` जोड़ता है। कोड वही हैं जो V
रिपॉजिटरी की जड़ में `SKILL.md` में डॉक्युमेंट किए गए हैं। `-ai-diagnostics` और
`-agent-diagnostics` को उपनाम के रूप में स्वीकार किया जाता है। `v mcp` `v_check` और
`v_test_run` के लिए यह रूप अपने आप माँगता है, इसलिए MCP सर्वर इस्तेमाल करने वाले एजेंट
को यह बिना फ़्लैग दिए मिल जाता है।

`x := y + 1` वाली फ़ाइल के लिए जहाँ `y` अपरिभाषित है, `-agent-errors` यह प्रिंट करता है
(यहाँ सुंदर ढंग से प्रिंट किया गया; कंपाइलर इसे एक ही लाइन पर प्रिंट करता है):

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

`-color` और `-nocolor` ANSI रंगों को ज़बरदस्ती चालू या बंद करते हैं; लॉग फ़ाइल या पाइप
के लिए `-nocolor` चाहिए। `-W` चेतावनियों को एरर में बदल देता है, जो CI जॉब को चाहिए।
डायग्नोस्टिक्स stderr पर जाते हैं, इसलिए stdout प्रोग्राम के अपने आउटपुट के लिए साफ़
रहता है।

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)

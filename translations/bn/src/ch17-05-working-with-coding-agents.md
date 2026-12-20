# Working with Coding Agents

## কোডিং এজেন্টদের সাথে কথা: v mcp

V একটি Model Context Protocol (MCP) সার্ভার দেয় যা কম্পাইলারকেই টুল হিসেবে প্রকাশ করে। MCP হল সেই প্রোটোকল যা কোডিং এজেন্ট আর এডিটররা কথা বলে; সার্ভারটিই সেই পথ যেখানে একটি এজেন্ট অনুমান করার বদলে V-কে প্রশ্ন করে।

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

টুলগুলো এমন প্রশ্নের উত্তর দেয় যা শুধু কম্পাইলার দিতে পারে: এটি কোন প্রজেক্ট (`v_project_info`), একটি ফাইল কী ঘোষণা করে (`v_symbols`), একটি অবস্থানে কী আছে (`v_symbol_at`), একটি symbol কোথায় ব্যবহৃত হয় (`v_references`), একটি stdlib সিগনেচার (`v_stdlib_doc`), কোড টাইপ-চেক হয় কি না (`v_check`), টেস্টগুলো পাস করে কি না (`v_test_run`), একটি veb অ্যাপের রুটগুলো (`v_veb_routes`), সাথে ফরম্যাটার, rename আর guarded-edit টুল (`v_format`, `v_rename_symbol`, `v_edit_replace`)। পার্সার আর ফরম্যাটার একই প্রসেসে চলে, তাই যে কোড এখনো কম্পাইল হয় না সেই সম্পর্কেও তারা সঠিক উত্তর দেয়; `v_check` কম্পাইলার চালায়, তাই তার উত্তরই সেই উত্তর যা একটি বিল্ড দিত।

হাতে JSON সম্পাদনার বদলে একটি ক্লায়েন্টে সার্ভারটি রেজিস্টার করুন:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

যে ক্লায়েন্টগুলো এটি জানে:

| ক্লায়েন্ট | ইউজার ফাইল | প্রজেক্ট ফাইল | কী |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed-এর `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

একটি opencode এন্ট্রি, যেমনটি `v mcp install` লেখে, দেখতে এমন:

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

অন্য ক্লায়েন্টগুলো একটি `command` অ্যারের বদলে একটি `command` স্ট্রিং আর একটি `args` অ্যারে নেয়। এন্ট্রিটি ইনস্টলার যে কম্পাইলার চালিয়েছে তার পূর্ণ পাথ ধরে নাম রাখে, তাই `PATH` বদলালেও এটি কাজ করে। ইনস্টলার ফাইলটি টেক্সট হিসেবে সম্পাদনা করে: এন্ট্রির আশপাশের কমেন্ট টেকে, অন্য সেটিংস অক্ষত থাকে, আর অবৈধ JSON আবার লেখার বদলে রিপোর্ট করা হয়। এটি কোনো token বা credential লেখে না - প্রমাণ করার মতো কিছুই নেই।

সার্ভার সংযুক্ত হওয়ার পর একটি কাজের চক্র:

1. `v_project_info` একবার, module, কম্পাইলার আর রুট জানতে।
2. ফাইল পড়ার আগে `v_symbols`; এটি ডক কমেন্টও বহন করে।
3. প্রতিটি বদলের পর `v_check`; এটি ফাইল, লাইন আর কলাম দেয়।
4. আচরণের জন্য `v_test_run` - ভুল ফলাফল `v_check` ধরতে পারে না।

সার্ভারটি রিসোর্সও প্রকাশ করে: প্রতিটি ইনস্টল করা help টেক্সট `v://help/<topic>` হিসাবে পড়া যায়, আর সাথে থাকা skill-গুলো `skill://<name>/<path>` হিসাবে পড়া যায়।

## এজেন্ট skill: v skills

কম্পাইলার এজেন্ট skill-ও বহন করে - ছোট নির্দেশনা সেট যা কোনো কাজের সাথে মিললে একটি এজেন্ট লোড করে। একটি skill হল একটি ডিরেক্টরি যার এন্ট্রি পয়েন্ট `SKILL.md`, যে লেআউট কোডিং এজেন্টরা আগে থেকেই পড়ে।

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

প্রজেক্ট skill থাকে `.agents/skills/<name>/`-এ আর গ্লোবালগুলো `~/.agents/skills/<name>/`-এ। শুধু যা কাজে দরকার তা ইনস্টল করুন: একটি এজেন্ট তার কনটেক্সটে নাম আর বিবরণ বহন করে দরকারমতো পুরো skill লোড করতে পারে। ইনস্টলেশন যা লিখেছে তা skill ডিরেক্টরিগুলোর পাশে `origin.json`-এ লিপিবদ্ধ করে, এভাবেই `update` একটি অপরিবর্তিত পুরনো কপি (`stale`) আর লোকালি সম্পাদিত একটি কপি (`edited or unrecorded`) আলাদা করে। `--force` লোকাল সম্পাদনা ওভাররাইট করে, `--dry-run` আগে দেখায়, আর `v up -skills` V আপডেট করার সাথে সাথে গ্লোবাল skillগুলো রিফ্রেশ করে।

## এজেন্ট-বান্ধব কম্পাইলার আউটপুট

কম্পাইলার আউটপুট পড়া একটি এজেন্ট গঠন চায়, সোর্সের টুকরো নয়। তিনটি ফ্ল্যাগ তা নিয়ন্ত্রণ করে:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` প্রতিটি এরর, ওয়ার্নিং আর নোটিশ stderr-এ প্রতি লাইনে একটি JSON অবজেক্ট হিসেবে প্রিন্ট করে, যাতে থাকে `file`, `line`, `col`, `end_line`, `end_col`, `severity` আর `message`। লাইন আর কলাম 1 থেকে শুরু হয় আর কলাম বাইট গোনে।

`-agent-errors` `-json-errors`-কে অন্তর্ভুক্ত করে আর যোগ করে `error_code` (যেমন `E_CHECK_UNDEFINED_VAR`-এর মতো একটি স্থিতিশীল কোড), `context_snippet` (দোষী সোর্স লাইন), `explanation`, `suggested_fix`, `doc_url` আর `location`। কোডগুলো V রিপোজিটরির রুটে `SKILL.md`-এ ডকুমেন্ট করা। `-ai-diagnostics` আর `-agent-diagnostics` alias হিসেবে গৃহীত হয়। `v mcp` `v_check` আর `v_test_run`-এর জন্য স্বয়ংক্রিয়ভাবে এই রূপ চায়, তাই MCP সার্ভার ব্যবহার করা একটি এজেন্ট ফ্ল্যাগ না দিয়েই এটি পায়।

`x := y + 1` থাকা একটি ফাইলে যেখানে `y` অনির্ধারিত, `-agent-errors` এটি প্রিন্ট করে (এখানে সুন্দর করে সাজানো; কম্পাইলার এটি এক লাইনে প্রিন্ট করে):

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

`-color` আর `-nocolor` ANSI রঙ জোর করে চালু বা বন্ধ করে; লগ ফাইল বা পাইপ `-nocolor` চায়। `-W` ওয়ার্নিংকে এররে বদলায়, যা একটি CI জব চায়। ডায়াগনস্টিক stderr-এ যায়, তাই প্রোগ্রামের নিজের আউটপুটের জন্য stdout পরিষ্কার থাকে।

## Next

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)

# The Web Layer

Veb کا احاطہ [باب ۱۵](ch15-veb-web-framework.md) میں ہے؛ مختصر یہ کہ ایک `Context` struct جو `veb.Context` ایمبیڈ کرتا ہے، ایک `App` struct جو مشترکہ
حالت رکھتا ہے، اور روٹ ایٹریبیوٹس سے نشان زد میتھڈز:

```v no_run
import veb

struct Context {
	veb.Context
}

struct App {}

@['/']
fn (mut app App) index(mut ctx Context) veb.Result {
	return ctx.text('Welcome!')
}

fn main() {
	mut app := &App{}
	veb.run[App, Context](mut app, 8080)
}
```

`veb.run` سرور شروع کرتا ہے اور کبھی واپس نہیں آتا، اسی لیے یہ بلاکس
`v no_run` نشان زد ہیں: `v -check` انہیں پھر بھی کمپائل کرتا ہے، مگر چلانا ہمیشہ کے لیے رک جائے گا۔

کانٹیکسٹ دلیل `mut` ہونی چاہیے - جواب کے میتھڈز اسی کے ذریعے لکھتے ہیں -
اور ہینڈلر `veb.Result` واپس کرتا ہے، جو `ctx.text`، `ctx.json`
وغیرہ پیدا کرتے ہیں۔

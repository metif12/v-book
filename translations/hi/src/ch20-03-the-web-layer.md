# The Web Layer

Veb [अध्याय 15](ch15-veb-web-framework.md) में कवर है; छोटा संस्करण है
`veb.Context` एम्बेड करने वाला `Context` struct, साझा स्थिति रखने वाला `App` struct,
और राउट एट्रिब्यूट्स से एनोटेट मेथड्स:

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

`veb.run` सर्वर शुरू करता है और कभी नहीं लौटता, इसलिए ये ब्लॉक
`v no_run` चिह्नित हैं: `v -check` इन्हें फिर भी कंपाइल करता है, लेकिन एक को चलाने पर
हमेशा के लिए ब्लॉक हो जाएगा।

context आर्ग्युमेंट `mut` होना चाहिए - रिस्पॉन्स मेथड उसके ज़रिए लिखते हैं -
और हैंडलर `veb.Result` लौटाता है, जो `ctx.text`, `ctx.json`
वगैरह बनाते हैं।

# UI and GUI

The largest external package is `vlang/ui`: a cross-platform user interface library with native controls where the platform has them and its own renderer where it does not.

## ui

[github.com/vlang/ui](https://github.com/vlang/ui) - a compact declarative UI module. On macOS, iOS and Windows it uses the platform's native controls; on Linux, the BSDs and Android it draws widgets itself through `gg`/Sokol, with no GTK dependency.

It needs V 0.5.2 or newer. Install it with `v install ui` (or link a clone into `~/.vmodules`), then `import ui`.

The V API is ordinary functions that return an `Element` tree:

```v ignore
fn primary_button(id string, title string, frame ui.Rect) ui.Element {
	return ui.button(
		id,
		title,
		frame,
		ui.BoxStyle{
			bg: 0x2563eb
			radius: 8
		},
		ui.TextStyle{
			color: 0xffffff
			bold: true
		}
	)
}
```

The same controls can be described in VML, a declarative document format that the module loads at run time or compiles into V expressions:

```vml
Screen {
    Button {
        id: save
        text: "Save"
        on_tap: app.save()
    }
}
```

The pieces worth knowing:

- **Layout** - explicit `Rect` frames, plus Flex and Grid placement with intrinsic text measurement.
- **Styling** - `BoxStyle`/`TextStyle` in code, or `vss` stylesheets with type, `#id` and `.class` selectors, `:hover`, media queries, variables and light/dark blocks.
- **Animation** - `ui.animation(...)` targets an element by id, with Kivy's named transitions, sequencing and parallel groups.
- **Platform integration** - message boxes, file dialogs, clipboard, haptics, app badges, opening links, the share sheet, audio playback, menus and the tray - each with a `*_supported()` query, because not every platform has every one.
- **Accessibility** - roles and labels on the shared state of every control, mapped to the native platform where there is one.

Run the examples in the repository for a tour: `v run examples/users/main.v` builds a small app with several windows.

## gui

[github.com/vlang/gui](https://github.com/vlang/gui) - an immediate mode UI framework, the lighter style where the interface is redrawn from state every frame instead of keeping a tree of widgets. It suits tools and debug overlays; `ui` is the better fit for applications made of standard controls.

## Which one?

| You need | Package |
|---|---|
| Native forms, dialogs, a typical desktop app | `ui` |
| A quick tool panel, a game overlay, custom drawing | `gui` |
| Terminal interfaces | `term.ui` (examples in the V repository) |
| Web interfaces | `veb` ([Chapter 20](ch20-veb-web-framework.md)) |

## Next

[Graphics, Games and Media](ch26-02-graphics-games-and-media.md)

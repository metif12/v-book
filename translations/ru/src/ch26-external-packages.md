# Chapter 26: External Packages

V's standard library ships with the compiler. The `vlang` organization also maintains standalone packages for the things too large, too platform-specific or too fast-moving to live in `vlib` - a full UI toolkit, graphics bindings, database drivers.

## In this chapter

- [UI and GUI](ch26-01-ui-and-gui.md)
- [Graphics, Games and Media](ch26-02-graphics-games-and-media.md)
- [Data, Text and Tooling](ch26-03-data-text-and-tooling.md)

## Installing a package

A package published to VPM installs by name:

```bash
v install ui
```

Anything else can be cloned into the module folder V searches, `~/.vmodules` (its location is printed by `v env`):

```bash
git clone https://github.com/vlang/ui ~/.vmodules/ui
```

Then `import ui` works from any project. The [awesome-v](https://github.com/vlang/awesome-v) list is the index of everything else the community has written.

## Next

[Приложение A: Ключевые слова](appendix-a-keywords.md)

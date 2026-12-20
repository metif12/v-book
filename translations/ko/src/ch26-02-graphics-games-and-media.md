# Graphics, Games and Media

The packages around drawing, sound and games. The core 2D module, `gg`, is in `vlib` and taught in [Chapter 24](ch24-game-development.md); these extend it.

## sdl

[github.com/vlang/sdl](https://github.com/vlang/sdl) - the official SDL2 and SDL3 bindings: windows, input, audio and rendering through the library games and media players have used for decades.

## raylib

[github.com/vlang/raylib](https://github.com/vlang/raylib) - up-to-date, auto-generated bindings for [raylib](https://www.raylib.com) and its math helpers. Raylib is a small C library for learning game programming: a window, shapes, textures, sound, and not much else.

## glfw

[github.com/vlang/glfw](https://github.com/vlang/glfw) - GLFW bindings, for when you want a window and an OpenGL context and will draw everything yourself.

## vglyph

[github.com/vlang/vglyph](https://github.com/vlang/vglyph) - a text rendering engine: shaping and drawing text with fonts for graphics applications.

## sokol

The minimal cross-platform C headers behind `gg` - window, audio, and GPU backends. V's bindings ship in `vlib` as `sokol`, so `import sokol` works without installing anything; [vlang/sokol](https://github.com/vlang/sokol) is the upstream repository.

## Practical notes

- A graphics program needs the platform's development libraries (X11 and OpenGL on Linux, the frameworks on macOS, the SDK on Windows). Read each repository's README before the first build.
- Games written in V make good reading: [vlang/doom](https://github.com/vlang/doom) is DOOM translated from C to V, and [vlang/heroesV](https://github.com/vlang/heroesV) is an open-source Heroes of Might and Magic III engine.
- For audio outside a game, the `ui` module's audio playback and the `sdl` audio bindings cover the common cases.

## Next

[Data, Text and Tooling](ch26-03-data-text-and-tooling.md)

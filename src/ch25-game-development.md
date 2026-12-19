# Chapter 25: Games and Graphics

A game is a loop, not a library. Every frame does the same three things: read
the input, update the world, draw it. V gives you the language for that loop,
`gg` (a thin wrapper over `sokol`) for the window and the drawing, and nothing
else you have to install: the same program builds for Windows, macOS, Linux and
the web.

This chapter builds the loop from the pieces up: the timing that keeps a game
the same speed on every machine, the vector math that moves things, a window,
input, sprites, collision, and a small entity system. The examples that open a
window need a display, so they are shown but not run; the rest run anywhere.

## In this chapter

- [The Game Loop](ch25-01-the-game-loop.md)
- [Vectors](ch25-02-vectors.md)
- [A Window and Input](ch25-03-a-window-and-input.md)
- [Sprites and Collision](ch25-04-sprites-and-collision.md)
- [A Small World](ch25-05-a-small-world.md)

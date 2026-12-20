# Concurrency, Network and Tooling Modules

The rest of `vlib`: the modules behind running code in parallel, talking to the network, and building developer tools.

## sync

The concurrency toolkit, covered in [Chapter 14](ch14-concurrency.md): `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Semaphore`, `TaskGroup` and the channel helpers. `shared` variables and `lock`/`rlock` blocks come from it too.

## coroutines

Functions that suspend and resume: a coroutine yields a value, the caller resumes it later with the next one. They compose with channels for generators and pipelines.

## context

Carries cancellation, deadlines and request-scoped values across function calls - the same idea as Go's `context`. Long-running work checks `ctx.done()` and stops when the caller goes away.

## eventbus

Publish/subscribe between modules: a publisher sends an event without knowing who listens, and a subscriber registers for a topic. Useful to decouple parts of an application.

## net.http

The HTTP client (the server is `veb`, [Chapter 20](ch20-veb-web-framework.md)):

```v no_run
import net.http

fn main() {
	resp := http.get('https://vlang.io')!
	println(resp.status_code)
	println(resp.body.len)
}
```

`http.get`, `http.post`, `http.put`, `http.delete` and `http.fetch` with a custom `http.Request` cover the client side; headers and JSON bodies are part of the request struct.

## metrics

Counters, gauges and histograms for exposing what a service is doing, in the shapes Prometheus and similar collectors read.

## mcp

The Model Context Protocol server and client: exposing tools and resources to AI agents. [Chapter 17](ch17-tooling.md) shows `v mcp` from the command line; the module is the same thing from code.

## flag

Parses command-line flags into a struct with typed fields and default values - less ceremony than reading `os.args` by hand for a small tool.

## cli

Builds command trees: subcommands, flags, and the help text for each. It is what a multi-command tool such as `v` itself uses.

## readline

Line editing for interactive prompts: history, cursor keys and completion.

## benchmark

A tiny harness for timing a function over several runs and reporting the result - the same numbers you would print with a stopwatch, without writing the loop yourself.

## hash

The `Hash` interface implemented by every digest in `crypto`: a function that accepts a hasher can accept SHA-256, SHA-512 or BLAKE3 without knowing which.

## runtime

Compiler and runtime information: the GC in use, memory statistics and the build configuration. It is what a program reads when it wants to report how it runs.

## v

The V compiler imported as a library. `import v` gives a program the compiler's own API - parse, check and generate - which is how tools such as `v fmt`, `v doc` and the language server are built.

## Where to look next

Each module's own documentation is generated from its source: run `v doc <module>` locally, or read <https://modules.vlang.io>.

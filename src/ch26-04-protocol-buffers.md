# Protocol Buffers

V also ships `encoding.protobuf`, the Protocol Buffers binary wire format in pure V - no C dependency and no `protoc` at build time. You normally do not write it by hand: `v pbgen` reads a `.proto` file and writes the message structs, their codecs and gRPC service declarations:

```bash
v pbgen -m kv -o kv/codec.v kv.proto
```

Only proto3 is supported. `v help pbgen` documents the options, and `vlib/encoding/protobuf/README.md` documents the runtime.

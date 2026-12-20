# Hashing, Crypto and Encoding

A checksum, a signature and a base64 header all start from the same idea: bytes in, bytes out, with a well-defined transformation. V groups these in `crypto` and `encoding`, all written in pure V.

## The basics

### Hashing

A hash takes any input and returns a fixed-size digest. SHA-256 is the default choice:

```v
import crypto.sha256

fn main() {
	digest := sha256.sum('hello'.bytes())
	assert digest.len == sha256.size
	println(digest.hex())

	text := sha256.hexhash('hello')
	assert text == '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824'
}
```

The same input always gives the same digest, and any change gives a completely different one:

```v
import crypto.sha256

fn main() {
	a := sha256.hexhash('hello')
	b := sha256.hexhash('hello!')
	assert a != b
	assert a.len == 64
}
```

Large input can be streamed instead of loaded at once. `write` adds bytes, and `sum(prefix)` returns the digest so far without ending the stream:

```v
import crypto.sha256

fn main() {
	mut h := sha256.new()
	h.write('hel'.bytes())!
	h.write('lo'.bytes())!
	assert h.sum([]).hex() == sha256.hexhash('hello')
}
```

MD5 and SHA-1 exist for compatibility (`crypto.md5`, `crypto.sha1`), but they are broken for anything security-related - use SHA-256 or better for new work.

### Keyed hashing

An HMAC mixes a secret key into a hash, so only someone with the key can produce or verify the code. That is how webhooks and sessions are signed:

```v
import crypto.hmac
import crypto.sha256

fn main() {
	key := 'secret'.bytes()
	message := 'user=42'.bytes()
	mac := hmac.new(key, message, sha256.sum256, sha256.block_size)
	println(mac.hex())

	same := hmac.new(key, message, sha256.sum256, sha256.block_size)
	tampered := hmac.new(key, 'user=43'.bytes(), sha256.sum256, sha256.block_size)
	assert hmac.equal(mac, same)
	assert !hmac.equal(mac, tampered)
}
```

`hmac.equal` compares in constant time, so the comparison itself leaks nothing about how much of the MAC matched.

### Secure random bytes

`rand` is fast and seedable - exactly what you do not want for a token. `crypto.rand` reads the operating system's random source:

```v
import crypto.rand

fn main() {
	token := rand.bytes(16)!
	assert token.len == 16
	println('token: ${token.hex()}')

	mut buffer := []u8{len: 8}
	rand.read(mut buffer)!
	assert buffer.len == 8
}
```

### Base64

Base64 turns arbitrary bytes into text that survives in JSON, URLs and email headers:

```v
import encoding.base64

fn main() {
	encoded := base64.encode('V in base 64'.bytes())
	assert encoded == 'ViBpbiBiYXNlIDY0'
	assert base64.decode(encoded) == 'V in base 64'.bytes()
	assert base64.decode_str(encoded) == 'V in base 64'
}
```

`decode` is forgiving and returns an empty result for bad input. When the input comes from elsewhere, `decode_strict` tells you what is wrong:

```v
import encoding.base64

fn main() {
	ok := base64.decode_strict('Zm9v') or { panic(err) }
	assert ok == 'foo'.bytes()
	base64.decode_strict('not base64!') or { println('rejected: ${err}') }
}
```
```output
rejected: base64: invalid input at byte 3
```

The URL-safe alphabet avoids `+` and `/`, and is what a token in a query string needs:

```v
import encoding.base64

fn main() {
	url := base64.url_encode_str('a+b/c?')
	assert base64.url_decode_str(url) == 'a+b/c?'
}
```

### Hex

Hex is the readable form of bytes, and what digest output uses:

```v
import encoding.hex

fn main() {
	assert hex.encode([u8(0xab), 0xcd]) == 'abcd'
	assert hex.encode([u8(0xab)], uppercase: true, with_prefix: '0X') == '0XAB'
	assert hex.decode('0xabcd')! == [u8(0xab), 0xcd]
}
```

### CSV

`encoding.csv` reads and writes the comma-separated files that spreadsheets and exports use. The writer quotes fields that need it:

```v
import encoding.csv

fn main() {
	mut writer := csv.new_writer()
	writer.write(['name', 'score'])!
	writer.write(['ada', '42'])!
	writer.write(['a, b', 'quoted because of the comma'])!
	print(writer.str())
}
```
```output
name,score
ada,42
"a, b",quoted because of the comma
```

The reader yields one record per call, and an error at the end:

```v
import encoding.csv

fn main() {
	data := 'x,y\na,b,c\n'
	mut parser := csv.new_reader(data)
	for {
		items := parser.read() or { break }
		println(items)
	}
}
```
```output
['x', 'y']
['a', 'b', 'c']
```

A different delimiter is a constructor argument: `csv.new_reader(data, delimiter: \`;\`)` reads semicolon-separated files.

## Going deeper

- More formats live in `encoding`: XML (`encoding.xml`), INI (`encoding.ini`), CBOR, base32, base58, UTF-16 and UTF-32, and Protocol Buffers (chapter 26).
- Password storage wants a slow hash, not a fast one: `crypto.bcrypt`, `crypto.scrypt`, `crypto.argon2` and `crypto.pbkdf2` are the ones to reach for, with a per-user salt.
- Public-key work (signing, TLS certificates) is in `crypto.ed25519`, `crypto.ecdsa`, `crypto.x509` and `crypto.pem`.
- `hash` defines the `Hash` interface that all the digests implement, which is what lets a function accept "any hasher".

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Using `rand` for tokens | Predictable from a seed | `crypto.rand.bytes` |
| MD5 or SHA-1 for security | Collisions are practical | SHA-256 or better |
| Comparing MACs with `==` | Timing leaks | `hmac.equal` |
| Hashing passwords once | Fast to brute force | bcrypt/scrypt/argon2 with a salt |
| `base64.decode` on untrusted input | Invalid data silently becomes `[]` | `decode_strict` |

## Reference

| Item | Meaning |
|---|---|
| `sha256.sum(data)` / `hexhash(text)` | SHA-256 digest / hex text |
| `sha256.new()` | A streaming digest |
| `hmac.new(key, data, hash_fn, block_size)` | One-shot MAC |
| `hmac.equal(a, b)` | Constant-time compare |
| `crypto.rand.bytes(n)!` | `n` secure random bytes |
| `base64.encode(bytes)` / `decode(bytes)` | Standard alphabet |
| `base64.url_encode_str(s)` | URL-safe, no padding |
| `hex.encode(bytes)` / `hex.decode(s)!` | Bytes to hex and back |
| `csv.new_writer()` / `csv.new_reader(data)` | CSV in and out |

## Exercises

1. Compute the SHA-256 of a file without loading it all at once, using `os.open` and the streaming digest.
2. Write a function that returns a URL-safe token of 24 random bytes.
3. Store a user record as CSV, read it back, and compare the two.
4. Sign a message with HMAC and write `verify(key, message, mac) bool` using `hmac.equal`.

## Next

[Data Structures](ch25-05-data-structures.md)

# Writing a Test

Test berada di file yang namanya berakhiran `_test.v`, di fungsi yang namanya
diawali `test_`:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Jalankan file-nya, atau direktorinya:

```bash
v math_test.v
v test .
```

File `_test.v` dikompilasi sebagai program tersendiri, jadi sama sekali tidak
memengaruhi build normal. `v test .` menelusuri pohon direktori dan menjalankan setiap
file `_test.v` di bawahnya.

## Apa yang dicetak assert

`assert` memeriksa bahwa ekspresinya benar, dan ketika gagal program
dibatalkan. Nilai di setiap sisi perbandingan dicetak, jadi nilai yang tak terduga
menyebut dirinya sendiri:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Itu lulus. Assert yang gagal melaporkan ekspresinya, kedua nilainya, dan pesan Anda.
Untuk `assert i < 1, 'assertion failed for i: ${i}'` dengan `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Pesannya adalah ekspresi string apa pun, jadi ia bisa menginterpolasi variabel loop.

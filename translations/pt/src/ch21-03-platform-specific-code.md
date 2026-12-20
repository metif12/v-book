# Código específico de plataforma

`$if` é de tempo de compilação: só o ramo correspondente é emitido para o alvo.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

O bloco é `v no_run` porque sua saída difere por plataforma, mas é
exatamente esse o ponto: o ramo da plataforma errada nunca é emitido, então um
build cruzado nunca precisa compilar a chamada de registro no Linux ou a chamada
`epoll` no Windows.

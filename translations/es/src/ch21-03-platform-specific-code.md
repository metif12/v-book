# Código específico de plataforma

`$if` es en tiempo de compilación: solo la rama correspondiente se emite para el objetivo.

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

El bloque es `v no_run` porque su salida difiere por plataforma, pero ese es justamente el punto: la rama de la plataforma equivocada nunca se emite, así que una compilación cruzada nunca tiene que compilar la llamada al registro en Linux ni la llamada a `epoll` en Windows.

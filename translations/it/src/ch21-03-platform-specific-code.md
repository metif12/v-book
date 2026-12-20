# Codice specifico della piattaforma

`$if` è a tempo di compilazione: per il target viene emesso solo il ramo corrispondente.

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

Il blocco è `v no_run` perché il suo output differisce per piattaforma, ma è
esattamente il punto: il ramo per la piattaforma sbagliata non viene mai emesso, quindi una
build incrociata non deve mai compilare la chiamata al registro su Linux o la chiamata
`epoll` su Windows.

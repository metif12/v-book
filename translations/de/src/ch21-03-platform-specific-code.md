# Plattformspezifischer Code

`$if` ist Kompilierzeit: Für das Ziel wird nur der passende Zweig ausgegeben.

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

Der Block ist `v no_run`, weil seine Ausgabe pro Plattform anders ist, aber genau das ist der Punkt: Der Zweig für die falsche Plattform wird nie ausgegeben, ein Cross-Build muss also nie den Registry-Aufruf unter Linux oder den `epoll`-Aufruf unter Windows kompilieren.

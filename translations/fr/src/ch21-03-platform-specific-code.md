# Code spécifique à la plateforme

`$if` est à la compilation : seule la branche correspondante est émise pour la cible.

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

Le bloc est `v no_run` parce que sa sortie diffère selon la plateforme, mais c'est justement le but : la branche de la mauvaise plateforme n'est jamais émise, donc une compilation croisée n'a jamais à compiler l'appel au registre sur Linux ou l'appel `epoll` sur Windows.

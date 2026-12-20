# Un micro-benchmark

Un chronomètre, une boucle, et assez d'itérations pour que le bruit du minuteur disparaisse :

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` démarre une horloge, et `sw.elapsed()` renvoie une `time.Duration` avec les accesseurs `nanoseconds()`, `microseconds()` et `milliseconds()`. Le bloc est `v no_run` parce que sa sortie est du timing - lancez-le vous-même, plusieurs fois.

Lancez-le plusieurs fois et prenez le meilleur chiffre plutôt que la moyenne : le bruit ne fait qu'ajouter du temps, donc le minimum est le plus proche de la vérité.

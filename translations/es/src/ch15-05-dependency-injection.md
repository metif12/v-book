# Inyección de dependencias

The `di` module is a small service container: register types, and fields tagged `@[inject]` are wired when a service is resolved.

```v
import di

struct Logger {
	prefix string = 'app'
}

struct UserService {
	logger &Logger @[inject]
}

fn main() {
	mut c := di.new_container()
	c.register[Logger](.singleton)!
	c.register[UserService](.singleton)!
	svc := c.resolve[UserService]()!
	println(svc.logger.prefix) // app
	c.dispose()!
}
```

Lifetimes are `.singleton` (one instance per container), `.transient` (a new one on every resolve) and `.request` (one per scope, which a web request uses). `@[inject: 'token']` resolves a named registration, and a `?&T` field tolerates a missing provider.

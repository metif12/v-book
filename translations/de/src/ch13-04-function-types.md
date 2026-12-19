# Function Types

- Es gibt kein `reduce` auf Arrays - verwenden Sie eine Schleife oder einen eigenen Helfer.
- Die Erfassungsliste ist Pflicht: eine äußere Variable zu verwenden, ohne sie aufzuführen, ist ein Kompilierfehler.
- Erfassungen sind Kopien, um Zustand zu teilen erfassen Sie also etwas Referenzartiges (ein Array oder eine Map) oder verwenden ein Struct mit Methoden.
- Funktionstypen funktionieren als Parameter, Struct-Felder und Rückgabetypen - so werden Callbacks gebaut.
- Die erfassten Werte einer Closure leben so lange wie die Closure selbst, auch nachdem die Funktion, die sie erzeugt hat, zurückgekehrt ist.

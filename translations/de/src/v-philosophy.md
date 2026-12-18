# Vs Philosophie und Ziele

V beschreibt sich selbst in einem Satz: *einfach, schnell, sicher, kompiliert -
zur Entwicklung wartbarer Software*. Dieser Satz ist ein Designauftrag, und die
meisten Regeln der Sprache folgen daraus. Wer den Auftrag kennt, lernt V
leichter: Wenn eine Regel ungewöhnlich aussieht, gibt es meist einen Grund, den
man benennen kann.

## Einfach

V will eine kleine Sprache sein, die man an einem Wochenende lernt und im Kopf
behält. In den meisten Fällen gibt es nur einen Weg, etwas zu tun, sodass Code
von Fremden vertraut aussieht:

- Keine Vererbung, keine Exceptions, kein null (außerhalb von `unsafe`), keine
  undefinierten Werte.
- Ein offizieller Stil, durchgesetzt von `v fmt` - es gibt nichts zu
  diskutieren.
- Ein kleiner Satz an Schlüsselwörtern und Operatoren (siehe
  [Anhang A](appendix-a-keywords.md) und [Anhang B](appendix-b-operators.md)).
- Generics, Sum Types und Compile-Time-Code gibt es, aber sie werden schlicht
  geschrieben.

Das Ziel ist nicht Minimalismus um seiner selbst willen. Eine kleinere Sprache
ist leichter zu lesen, leichter zu lehren und leichter stabil zu halten.

## Schnell

Schnell bedeutet in V zweierlei:

- **Schnelle Kompilierung.** Der Compiler ist in V geschrieben und darauf
  ausgelegt, sich selbst und normale Projekte schnell zu kompilieren. Deshalb
  fühlt sich die Schleife aus Bearbeiten und Ausführen sofort an, und deshalb
  wird `v run` in diesem Buch durchgängig verwendet.
- **Schnelle Programme.** V kompiliert standardmäßig zu lesbarem C, sodass die
  C-Toolchain die aufwendige Optimierung erledigt und ein V-Programm dieselbe
  Leistung erreicht wie äquivalentes C. Es gibt keine Runtime zu installieren:
  Ein Webserver ist eine kleine Binary.

## Sicher

Sicherheit in V dreht sich vor allem um Standardwerte:

- Variablen und Structs sind unveränderlich, sofern Sie sie nicht mit `mut`
  markieren.
- Funktionsargumente sind unveränderlich, sofern der Aufrufer nicht `mut`
  schreibt.
- Arrays und Strings werden bereichsgeprüft.
- Es gibt kein null. Ein Wert, der fehlen darf, ist `?T`, und einer, der
  scheitern darf, ist `!T` - und der Compiler zwingt Sie, beides zu behandeln.
- Sum Types plus `match` machen „eine dieser Formen" explizit.

Diese Entscheidungen kosten ein wenig Tipparbeit und sparen eine ganze Klasse
von Fehlern. Kapitel 9 behandelt das Fehlermodell; Kapitel 4 behandelt Speicher
und Ownership.

## Wartbar

Wartbarkeit ist das Ziel, dem die anderen drei dienen: Code, der sich Jahre
später leicht ändern lässt. V verfolgt es mit einem Standardformat, einer
kompakten Sprache, eingebauten Tests (`_test.v`-Dateien mit `assert`),
Dokumentation aus Doc-Kommentaren und einer Standardbibliothek, die die
alltägliche Arbeit abdeckt. Ein Projekt ist ein `v.mod` und ein Baum von
`.v`-Dateien - kein Build-System, das rekonstruiert werden müsste.

## Die Abwägungen

Eine Philosophie ist auch das, was eine Sprache zu tun ablehnt. Vs
Entscheidungen sind pragmatisch statt puristisch:

- **Speicherverwaltung ist eine Wahl.** Der Standard ist ein Tracing-GC, aber
  `-autofree`, `-gc none`, `-prealloc` und die optionale `-ownership`-Prüfung
  lassen Sie auf dem Spektrum von Bequemlichkeit zu Kontrolle wandern
  (Kapitel 18).
- **C ist ein Merkmal.** V kompiliert zu C und spricht ohne Zeremonie mit C,
  sodass es jahrzehntelange Toolchains und Bibliotheken wiederverwendet, statt
  sie zu verstecken.
- **Pragmatismus vor Reinheit.** Funktionen landen, wenn sie fertig sind, und
  das Projekt sagt das, statt etwas anderes vorzugeben. V ist vor 1.0: Die
  Sprache ändert sich noch, und der Compiler ist immer die letzte Instanz.
- **Kompatibilität mit einem Zweck.** Die V-0.5-Serie hielt alte Programme am
  Laufen, wo sie konnte, während der V3-Compiler zum Standard wurde, und
  entfernte alte Schreibweisen erst, als ein Ersatz etabliert war.

## Die Ziele

Die erklärten Ziele des Projekts, kurz:

- Eine Sprache für **wartbare Software**, die zugleich Freude beim Schreiben
  macht.
- **Schnelle Kompilierung** und **schnelle Programme** ohne schwere Runtime.
- **Sicherheit als Standard**, mit einem Ausweg (`unsafe`), wenn die Maschine
  es verlangt.
- **C-Interop** und **Cross-Kompilierung** als erstklassige Merkmale, damit
  eine Codebasis überall ausgeliefert werden kann.
- **Werkzeuge inklusive**: Formatter, Test-Runner, Dokumentation, Profiler,
  Paketmanager und jetzt die Agent-Werkzeuge in
  [Kapitel 19](ch19-tooling.md).

Das Projekt verfolgt, was vor 1.0 noch bleibt, in seiner
[Roadmap](https://github.com/vlang/v/blob/master/ROADMAP.md), und die
Versionshinweise stehen auf [vlang.io](https://vlang.io).

## Wie sich das im Buch zeigt

Sie werden die Philosophie als konkrete Regeln erleben. Wenn ein Kapitel
erklärt, *warum* V etwas auf eine bestimmte Weise macht - warum Fehler Werte
sind, warum `mut` explizit ist, warum das Speichermodell mehrere Modi hat -,
ist es meist eine dieser vier Säulen, die durchscheint.

Wenn Sie die offizielle Formulierung statt dieser Zusammenfassung möchten,
lesen Sie die V-Dokumentation unter [docs.vlang.io](https://docs.vlang.io) und
die Homepage der Sprache unter [vlang.io](https://vlang.io).

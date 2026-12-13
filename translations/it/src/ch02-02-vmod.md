# v.mod

Ogni progetto V può portare un `v.mod` alla sua radice: un manifest che nomina il
progetto e registra da cosa dipende. Lo leggono il compilatore e VPM - lo scrivi
tu.

## Un file minimale

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

È normale sintassi V - un letterale della struct `Module` con stringhe ad apici singoli.

## Campi

| Campo | Significato |
|---|---|
| `name` | Il nome del modulo del progetto, es. `v_book` |
| `description` | Una riga sul progetto |
| `version` | Versione semantica del tuo progetto |
| `license` | Identificativo della licenza |
| `dependencies` | Pacchetti VPM che questo progetto importa |

Il nome è l'identità del progetto: non deve corrispondere esattamente al nome
della cartella (questo libro vive in `v-book/` e si chiama `v_book`).

## Dipendenze

Le dipendenze si elencano a mano in `dependencies`. Durante la compilazione, V
risolve le importazioni su tre posti, in ordine: la cartella del progetto,
`vlib`, e le cartelle globali dei moduli. Nulla registra quale di questi una
build usa davvero, quindi una dipendenza può restare in `v.mod` molto dopo che il
codice ha smesso di importarla.

VPM gestisce i moduli installati:

| Comando | Cosa fa |
|---|---|
| `v install <pkg>` | Installa un modulo da VPM |
| `v remove <pkg>` | Rimuove un modulo installato |
| `v search <term>` | Cerca su VPM |
| `v update <pkg>` | Aggiorna un modulo installato |
| `v list` | Elenca i moduli installati |

Le domande sulle dipendenze del progetto trovano risposta con:

| Comando | Cosa fa |
|---|---|
| `v mod why <module>` | Stampa la catena di importazioni che porta un modulo nella build |
| `v mod graph` | Mostra il grafo delle dipendenze |

## È obbligatorio?

Un programma a file singolo (`v run main.v`) non ne ha bisogno. Un progetto con
importazioni e pacchetti esterni ne trae beneficio: VPM e il tooling lo usano per
sapere cos'è il tuo progetto e di cosa ha bisogno.

## Approfondimento

- `v.mod` è codice V, quindi un errore di sintassi al suo interno si legge come un errore di sintassi in un programma.
- Il compilatore cerca prima nella cartella del progetto - un modulo locale ombreggia un pacchetto installato con lo stesso nome.
- Mantieni `dependencies` onesto: esegui `v mod why` prima di eliminare una voce che credi inutilizzata.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Dimenticare una dipendenza | Errore di importazione durante la compilazione | Aggiungila a `dependencies` e installala |
| Lasciare una dipendenza obsoleta | `v mod why` mostra che nulla la usa | Rimuovi la voce |
| Doppi apici nel file | È sintassi V - gli apici singoli sono lo stile | Usa `'name'` |

## Esercizi

1. Aggiungi a un progetto di prova un pacchetto trovato con `v search` e ispeziona il risultato con `v mod graph`.
2. Esegui `v mod why` per un modulo che questo libro importa e leggi la catena.

## Avanti

[Formattazione con v fmt](ch02-03-formatting.md)

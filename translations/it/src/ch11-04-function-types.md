# Tipi di funzione

- Non c'è `reduce` sugli array - usa un ciclo o un tuo helper.
- La lista di cattura è obbligatoria: usare una variabile esterna senza elencarla è un errore di compilazione.
- Le catture sono copie, quindi per condividere stato cattura qualcosa di simile a un riferimento (un array o una mappa) o usa una struct con metodi.
- I tipi funzione funzionano come parametri, campi di struct e tipi di ritorno - è così che si costruiscono i callback.
- I valori catturati di una closure vivono quanto la closure stessa, anche dopo che la funzione che l'ha creata è ritornata.

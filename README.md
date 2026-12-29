# Monitor di sala

Una pagina HTML che mostra avvisi, orari e vincite su un monitor, e che si aggiorna scrivendo con la tastiera. Funziona senza internet e senza installare niente: bastano Windows e Microsoft Edge.

![La schermata delle vincite, con due colonne e righe di esempio](schermata.png)

È pensata per un PC già usato per altro, per esempio la cassa, a cui si aggiunge un secondo monitor:

- **sul secondo monitor** c'è la schermata pubblica, a tutto schermo. Ignora la tastiera, quindi non ci finisce niente per sbaglio;
- **sul primo** si apre, quando serve, una finestra piccola per scrivere. I clienti vedono la novità solo quando si preme «Metti sul monitor».

## Come si usa

1. Scarica la cartella (Code > Download ZIP) ed estraila, per esempio in `C:\Lavagna`.
2. Collega il secondo monitor, premi Windows+P e scegli «Estendi».
3. Apri `avvia-monitor.cmd`: la schermata va sul primo monitor che non è quello principale di Windows. Se si sposta, rilancialo.
4. Apri `scrivi.cmd` per scrivere.

| File | A cosa serve |
| --- | --- |
| `avvia-monitor.cmd` | Schermata pubblica sul secondo monitor. Con `-Prova` usa l'unico collegato |
| `scrivi.cmd` | Finestra per scrivere |
| `avvia-lavagna.cmd` | Tutto in una finestra a schermo intero, per un PC dedicato con un monitor solo |

Nella finestra per scrivere, Invio passa all'importo e poi a una riga nuova; su una riga vuota le frecce destra e sinistra cambiano colonna; Esc mette sul monitor e chiude. Durata, rotazione e scadenza delle righe sono in «Opzioni».

Sempre in «Opzioni» si cambiano i colori di ogni schermata: sei combinazioni pronte, oppure un colore a scelta per la testata e per ogni colonna. Il testo diventa chiaro o scuro da solo, in modo da restare leggibile.

I testi restano sul PC, nel profilo di Edge in `%LOCALAPPDATA%\Lavagna`. «Salva una copia», nelle opzioni, crea un file da tenere da parte.

## Se la usi in una sala giochi

In Italia la pubblicità del gioco con vincite in denaro è vietata (DL 87/2018, art. 9) e alcuni Comuni vietano di esporre le vincite all'esterno. Per questo nella schermata delle vincite le righe sono tutte uguali e nessuna cifra è in evidenza, e i messaggi sul gioco responsabile stanno su una schermata separata. Non è un parere legale: fai controllare i testi al concessionario, compresi i titoli delle colonne.

## Modificarla

`lavagna.html` è generato, con i caratteri incorporati. Si modifica `sorgente/lavagna.src.html` e poi si lancia:

```
python sorgente/crea.py
```

`sorgente/vecchia-grafica.html` è la prima versione, che imitava una lavagnetta luminosa.

I caratteri Barlow, Atkinson Hyperlegible Next e Caveat Brush sono distribuiti con licenza SIL Open Font License 1.1. I testi delle licenze sono in `sorgente/caratteri`.

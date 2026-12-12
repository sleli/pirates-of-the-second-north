# Pirates of the Second North
### Prima traversata · Prototipo locale 0.2

Apri [Pirates of the Second North - 0.2.rbxl](Pirates%20of%20the%20Second%20North%20-%200.2.rbxl) in Roblox Studio. Seleziona **Test** e premi **Play** oppure **F5**. Il file contiene la scena e gli script. Non servono plugin. Se usi **Run** anziché **Test** vedrai soltanto l'ambiente.

## La prima partita

La tua ciurma ti ha abbandonato. Della scialuppa restano solo alcune assi e un drappo rosso. Hai ancora la carta di tuo padre. Cerca il primo dei tre frammenti.

1. Muoviti con **W A S D**. Ruota la visuale trascinando con il tasto destro. Segui il punto dorato e premi **E** vicino ai tronchi e alle piante dai fiori rossi. Puoi anche premere il pulsante che compare sullo schermo. Ogni fascio dà 4 legni, ogni pianta 2 fibre. Quello che raccogli scompare e ricompare dopo 30 secondi. Ogni giocatore ha la propria disponibilità.
2. Servono in tutto **12 legni e 6 fibre**. Con 4 e 2 costruisci il riparo sulla pedana, dietro il relitto. Con 8 e 4 costruisci la zattera in fondo al molo. Puoi cambiare l’ordine. Presso il riparo puoi depositare e ritirare le scorte.
3. Entra nella grotta a destra della spiaggia e prendi la bussola. **M** apre la carta. Seleziona i due tetti di **Portorame**. L'ago bianco segna il nord, la forcella dorata indica il molo di destinazione.
4. Torna in fondo al molo e premi **E** per salire sulla zattera. **W / S** avanti e indietro, **A / D** per virare. Con **R** o **Rotta assistita** attivi o fermi il pilota. Intervieni sul timone per riprendere il controllo. All’arrivo sbarchi automaticamente. **E** permette di scendere anche vicino al molo.
5. Cerca il forziere sulla destra del pontile. Parla con Ada sotto la tenda a strisce rosse. Puoi avvicinarti a lei anche prima della scoperta per ottenere un indizio.
6. Controlla la rotta di rientro sulla carta. Riparti dal molo, raggiungi Cala Guscio e deposita al riparo. Il primo viaggio finisce qui. Puoi continuare a navigare.

**In mare hai 12 secondi di fiato.** Quando entri in acqua compare una barra. Torna a terra prima che si svuoti. Saltare sulle onde non ricarica il fiato. Se lo esaurisci il personaggio muore e rinasce al riparo, oppure alla spiaggia se devi ancora costruirlo. Conservi inventario e progressi. I moli distano circa 657 unità Roblox, per una traversata diretta di circa 37 secondi in zattera.

Se ti perdi puoi aprire la carta e scegliere **Rientra al molo** per tornare all'ultimo approdo. La zattera già costruita può essere richiamata gratuitamente. In questa versione ogni giocatore ha la propria zattera e i propri progressi, le stesse spiagge sono condivise. I Denti di Sale sono uno scenario distante. L'area della zattera è limitata al mare attorno ai due approdi.

## Cosa osservare nella versione 0.2

- Le palme, le rocce, la scialuppa, le strutture e i personaggi hanno collisioni. Foglie e piccoli elementi decorativi lasciano libero il passaggio.
- La raccolta muove le braccia e porta i materiali verso il personaggio. Il granchio si sposta, le bandiere si muovono e i remi seguono la pagaiata lasciando una scia.
- Ada e il velaio si girano e salutano quando ti avvicini. Al banco di Ada puoi consegnare la cassa. Il velaio è una presenza ambientale.

## Conservare i progressi

In Studio apri la carta e **copia il codice SN1 prima di fermare la partita**. Alla partita successiva, apri la carta a terra, sostituisci tutto il codice e scegli **Ripristina**. Tornerai a Cala Guscio con le scorte, le costruzioni e le scoperte salvate. Il codice sostituisce la partita corrente e funziona solo nelle prove in Studio. Per fermare il test usa **Maiusc + F5**.

Il salvataggio automatico tramite DataStore è predisposto per un'esperienza pubblicata. È disattivato in Studio. La versione online, i dispositivi mobili reali e i pagamenti non sono stati collaudati. Il negozio, i bisogni vitali, le costruzioni modulari, le altre isole e la storia completa sono ancora da sviluppare.

## Sorgenti e test

- [Progettazione](design/GAME_DESIGN.md) e [riferimenti artistici](design/concept/README.md)
- [Regole e navigazione](src/Voyage.luau), [server](src/Harbor.server.luau), [interfaccia e comandi](src/Logbook.client.luau), [animazioni](src/Motion.luau)
- [Generatore delle isole](scripts/world.luau) e [assemblaggio del file](scripts/build.luau)

Il file .rbxl è generato dai sorgenti con Lune. Prima di ricostruirlo chiudi la scena in Studio e conserva separatamente eventuali modifiche manuali. La build salva una copia precedente diversa in .tools. Le modifiche fatte solo in Studio non tornano automaticamente nei sorgenti.

Su Mac Apple Silicon, dalla cartella del progetto, usa questi comandi. Il primo scarica le versioni fissate di Lune e Luau controllandone i digest. È già stato eseguito su questo Mac.

```sh
bash scripts/setup-mac.sh
.tools/luau-compile --null src/*.luau scripts/*.luau tests/*.luau
.tools/luau tests/rules.luau
.tools/lune run tests/swim.luau
.tools/lune run scripts/build.luau
.tools/lune run tests/verify.luau

# Le prove qui sotto avviano istanze di Studio e possono portare in primo piano le finestre dei client.
bash scripts/test-studio.sh
bash scripts/test-studio.sh multi
bash scripts/test-studio.sh water
```

Il test swim simula il personaggio senza aprire Studio. Il test water controlla il comportamento in acqua dentro al motore. Le prove native generano una copia temporanea locale con due script di collaudo aggiuntivi. I personaggi vengono posizionati vicino alle interazioni a terra. La navigazione usa il movimento reale della zattera. Le prove verificano lo stato ricevuto dal client. Non simulano ogni pressione dei pulsanti e non misurano il tempo di apprendimento di un giocatore. Per il funzionamento degli strumenti consulta la [guida ai comandi di Studio](https://create.roblox.com/docs/studio/cli) e [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService).

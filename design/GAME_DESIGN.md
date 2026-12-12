# Pirates of the Second North

**Pirati del Secondo Nord** · Avventura piratesca e sopravvivenza su Roblox

Prototipo giocabile 0.3 in Roblox Studio · 12 dicembre 2026

> Un ago segna il nord. L’altro ricorda la rotta di tuo padre.

La tua ciurma ti ha tradito e abbandonato in mare su una scialuppa. Quando apri gli occhi, sei sulla spiaggia di **Cala Guscio**. Della barca restano poche assi. Prima di fuggire sei riuscito a salvare la vecchia carta di tuo padre, scomparso mentre cercava un tesoro. Alla carta mancano tre frammenti.

Per seguire le sue tracce ti serve una barca. Puoi usare il primo legno per costruire un riparo, oppure rischiare subito la traversata. Dalla riva distingui i tetti verdi di un porto. Tra te e quei tetti ci sono due kraken.

![Un naufrago con la carta strappata sulla spiaggia di Cala Guscio, accanto ai resti della scialuppa](concept/01-cala-guscio.png)

*Cala Guscio dopo la tempesta. Le tre illustrazioni di questo documento mostrano la direzione artistica proposta. La scena giocabile usa ancora modelli semplificati.*

**[Prova la versione 0.3](../README.md) · [Esplora le cinque isole](#le-cinque-isole) · [Consulta il piano di sviluppo](#piano-di-sviluppo)**

## Il gioco in breve

| | Nel prototipo 0.3 | Nel gioco completo che immaginiamo |
|---|---|---|
| Mondo | Cala Guscio e Portorame. I Denti di Sale si vedono in lontananza. | Cinque isole in un arcipelago aperto, visitabili nell’ordine che preferisci. |
| Sopravvivenza | Legno, fibre, riparo, deposito e fiato limitato in acqua. | Case modulari, pesca, cucina, fame e sete. |
| Mare | Zattere personali, scafi danneggiabili, due kraken per traversata e bussola a due aghi. | Scialuppe, barche a vela, vento, riparazioni ed equipaggi di amici. |
| Storia | Una missione con Ada e il primo frammento della carta. | Tre frammenti, un enigma al faro e il tesoro del padre. |

La vecchia ciurma esce di scena dopo il tradimento. A ogni approdo cerchi una nuova traccia di tuo padre. **Che cosa ha scoperto e perché non è tornato?**

## La prima traversata

Nella versione 0.3 puoi compiere un viaggio completo da Cala Guscio a Portorame e ritorno. Per provarlo, [scarica il file del gioco](../Pirates%20of%20the%20Second%20North%20-%200.3.rbxl), aprilo in Roblox Studio e premi **Play**.

### Dalla spiaggia al molo

Sulla spiaggia raccogli fasci di legno e fibre dalle piante rosse. Ogni fascio dà 4 legni, ogni pianta 2 fibre. Le risorse raccolte ricrescono dopo 30 secondi e ogni giocatore ha le proprie. Con tre fasci e tre piante hai il necessario per costruire sia il riparo sia la prima zattera.

| Costruzione | Costo | Che cosa cambia |
|---|---|---|
| Riparo | 4 legni e 2 fibre | Hai un punto di rinascita e un deposito dove lasciare o ritirare le scorte. |
| Ogni zattera | 8 legni e 4 fibre | Al molo compare una nuova imbarcazione numerata con 3 punti scafo. |

Puoi costruire nell’ordine che preferisci. Se provi a raggiungere l’altra isola a nuoto, hai **12 secondi di fiato**. Saltare sulle onde non ricarica la barra. Se il fiato finisce, rinasci con le scorte e i progressi acquisiti.

### Perché ci sono due nord

Nella grotta trovi la bussola di tuo padre. Apri la carta con **M** e scegli i due tetti di Portorame. L’ago bianco continua a indicare il nord geografico. La forcella dorata si gira verso il molo che hai scelto. È questo il tuo *secondo nord*.

Al timone, la tacca in alto rappresenta la prua. Se la forcella è a destra, vira a destra. Quando la forcella si allinea alla tacca, punti verso il porto. Puoi allontanarti dalla rotta per evitare un pericolo e usare di nuovo la forcella per ritrovare la direzione.

### I kraken sulla rotta

Il turchese dei bassi fondali lascia spazio al blu scuro del mare aperto. I moli distano circa **1.228 unità Roblox**. In linea diretta servono circa **71 secondi**. A ogni partenza due kraken sorvegliano la traversata, anche al ritorno. La rotta assistita tiene la direzione e lascia a te la scelta di come affrontarli.

- **Aggirali.** Al primo avviso prendi il timone e allarga la rotta. Se è già partito il conto alla rovescia, esci dalla zona di pericolo prima che arrivi a zero. Il colpo viene annullato.
- **Affrontali.** Quando il pulsante diventa dorato, premi **F** o tocca **Impulso**. Tre impulsi sconfiggono un kraken. Tra due impulsi passa un secondo.

Finché resti vicino, il kraken colpisce ogni quattro secondi. Ogni colpo toglie un punto scafo. A zero la zattera affonda e ti ritrovi in acqua. Puoi aprire la carta e scegliere **Rientra al molo** per tornare a Cala Guscio.

### Una flotta tutta tua

Al molo di Cala Guscio premi **E** per costruire la prima zattera. Se ne hai già una ormeggiata, **E** ti fa salire gratis. Con **B** costruisci un’altra zattera e con **Q** scegli fra quelle presenti al molo. I materiali vengono scalati a ogni costruzione.

Immagina di lasciare la n. 1 a Cala Guscio e partire con la n. 2. Se arrivi a Portorame dopo un colpo, la n. 2 resta lì con **2 punti scafo su 3**. Se affonda al ritorno, la n. 1 ti aspetta ancora a casa. Per sostituire quella affondata devi raccogliere di nuovo i materiali.

La carta indica quante zattere hai in ciascun porto. Se interrompi la traversata con **Rientra al molo**, la barca ancora a galla torna con te al porto di partenza e conserva i danni. In Roblox Studio, per ritrovare la flotta nella partita successiva, [copia il codice del diario prima di uscire](../README.md#conservare-i-progressi).

### Il primo indizio

![Portorame, con le botteghe sulle palafitte e i tetti di rame riflessi nell’acqua](concept/02-portorame.png)

*Portorame. Il riflesso dei tetti suggerisce dove cercare la cassa dell’archivio.*

Ada, la cartografa, riconosce nel registro la firma di tuo padre. C’è la data della partenza. Manca quella del ritorno. Ricevi il **frammento della vela**, il primo dei tre. Torna a Cala Guscio e depositalo al riparo per completare il primo viaggio. Puoi continuare a esplorare e ampliare la flotta.

## Le cinque isole

La carta qui sotto mostra **il progetto completo**. Nel prototipo puoi sbarcare a Cala Guscio e Portorame. I Denti di Sale sono uno scenario distante. Campanaria e Faro Cieco sono ancora da realizzare.

![Mappa del Mare delle Tracce con Cala Guscio a sud, Denti di Sale a ovest, Portorame a est, Campanaria e Faro Cieco a nord](mare-delle-tracce.svg)

Le linee suggeriscono rotte percorribili in entrambi i sensi. Nel mondo completo potrai raggiungere il faro fin dal primo viaggio. Per aprire il passaggio segreto sotto la torre dovrai ricomporre la carta. Le schede che seguono descrivono il progetto di ciascuna isola, comprese le attività future.

### Cala Guscio · Il covo

Una scogliera curva protegge una laguna con un’unica palma piegata verso il mare. Dal tetto del riparo si distinguono i due approdi più vicini. La grotta custodisce la bussola. Tra le rocce si intravedono i fori di un vecchio treppiede da rilevatore.

- **Risorse** — Legno, fibre di palma, pietre, cocchi, pesce e acqua dolce.
- **Abitante** — Un granchio rosso trascina un lembo di stoffa verso la grotta. Seguirlo è facoltativo.
- **Ritorno** — Ampliare la casa, arredare il covo, cucinare, depositare materiali e varare nuove imbarcazioni.
- **Regola** — La baia è personale e persistente. Gli amici possono visitarla. Solo gli ospiti autorizzati possono costruire. L’imboccatura riporta alle acque condivise, senza menu di scelta del livello.

### Portorame · Il mercato sulle palafitte

Due tetti verdi di rame ossidato svettano sui resti di un cantiere. I mercanti hanno costruito le botteghe sopra i moli dopo che una tempesta ha sommerso il vecchio archivio.

- **Risorse** — Tela da vela, chiodi di rame e progetti nautici. Si ottengono lavorando al porto o scambiando pesce e legno.
- **Incontro** — Ada, cartografa del porto, conserva le carte danneggiate dal mare. Riconosce il simbolo della bussola.
- **Incarico · Il tetto rovesciato** — Recuperare la cassa sotto il pontile, riportarla ad Ada e stendere i fogli sul tavolo della bottega.
- **Frammento della vela** — Rivela lo schizzo di Campanaria e la parola «apri». Sul retro compare il nome del padre nel registro delle partenze, senza data di ritorno.
- **Ritorno** — Scambi, riparazioni, personalizzazione delle vele e incontri con altri giocatori.

### Denti di Sale · La scogliera che fischia

Tre guglie bianche tagliano l’orizzonte. I pescatori attribuiscono il fischio della scogliera a una creatura addormentata. Con la bassa marea si vedono le fenditure che lo producono.

- **Risorse** — Resina impermeabile, sale per conservare le provviste e legname alla deriva.
- **Incontro** — Nilo, raccoglitore di sale, ha visto una sagoma passare tra gli scogli durante l’ultima tempesta.
- **Incarico · Il quarto fischio** — Seguire il suono estraneo alle tre guglie. Spruzzi ritmici e segni sulla pietra offrono lo stesso indizio senza audio. Interagire con il tubo di una capsula da viaggio.
- **Frammento della scogliera** — Rivela lo stesso schizzo di Campanaria e le parole «la lanterna». Un disegno del padre mostra come sigillare lo scafo.
- **Ritorno** — Scorta di resina e provviste per viaggi lunghi. La galleria alta consente il passaggio anche con l’alta marea.

### Campanaria · Il villaggio sommerso

![La bussola a due aghi sulla barca a vela, con il campanile sommerso all’orizzonte e un’ombra sotto le onde](concept/03-campanaria.png)

*Rotta per Campanaria. L’ago chiaro punta a nord, la forcella segue il campanile. La creatura sotto la chiglia segue la barca senza attaccarla.*

Solo i tetti e il campanile di un vecchio villaggio emergono dalla laguna. Ogni sera la campana suona da sola. Una grande ombra passa sotto la barca. Il primo incontro con la creatura è innocuo.

- **Risorse** — Vetro marino, corde cerate e bronzo di recupero.
- **Incontro** — Mara, la custode, abita su una casa galleggiante. Ricorda un viaggiatore con una bussola a due aghi.
- **Incarico · Il rintocco mancante** — Osservare tre boe che si illuminano e ripetere la sequenza tirando le funi dal pontile. Le forme e i numeri sulle boe rendono leggibile il ritmo. È possibile rivederlo subito.
- **Frammento della campana** — Rivela il profilo del faro e le parole «verso casa». Un appunto del padre riporta il soprannome che usava per il protagonista.
- **Ritorno** — Recupero di vetro e bronzo tra le rovine. Una scia di bolle segnala un percorso riparato percorribile anche in zattera.

### Faro Cieco · Il tesoro

Su un’isola di basalto un faro spento proietta un’ombra nella direzione sbagliata. Si può sbarcare, salire sulla torre e raccogliere risorse già all’inizio. Al piano superiore il guardiano ha lasciato un supporto circolare della stessa misura della bussola.

- **Risorse** — Pietra scura, vetro fumé e arredi da faro per la casa.
- **Incontro** — Un’eco del guardiano indica quali sagome mancano sulla carta. Nessuna attesa obbligatoria di un orario particolare.

<details>
<summary>Spoiler · La soluzione dell’enigma, il tesoro e l’ultima scena proposta</summary>

- **Finale · Il secondo nord** — I tre frammenti ricompongono «Apri la lanterna verso casa». Inserisci la bussola, scegli Cala Guscio sulla carta e orienta la lanterna verso il secondo ago. Il fascio rivela una scala scavata nella scogliera. I comandi a scatti funzionano anche su touch.
- **Tesoro reale** — Una camera piena di monete, il progetto di una polena unica e il registro delle rotte. La ricompensa principale si riscuote una volta per giocatore. La bussola torna nell’inventario.
- **Ultima scena proposta** — Nel registro manca l’ultima pagina. Accanto a una tazza ancora tiepida trovi un disegno della tua scialuppa spezzata. Chi è tornato qui dopo il naufragio? La sorte del padre rimane aperta.

</details>

## Come crescerà il gioco

Le sezioni seguenti raccolgono proposte per le prossime versioni. Il primo obiettivo è dare al giocatore una scelta già dalla spiaggia. Puntando verso Portorame troverà tela per la vela. Navigando verso i Denti di Sale troverà resina per lo scafo. Entrambe le piste portano a Campanaria.

### Il prologo e i primi quindici minuti

Schermo buio. Una cima scorre sul legno, una voce dice «Lasciatelo andare». Da una scialuppa si vede la poppa della nave sparire tra i lampi. Sotto la camicia il protagonista stringe la mappa. Un’onda copre la visuale. Il prologo è saltabile.

Sulla sabbia, accanto ai resti della scialuppa, compare il primo comando di movimento. Tra le assi spunta un pezzo di tela rossa. Strappandolo si scopre una pozza d’acqua dolce oltre le palme. Dalla riva si vedono una scogliera bianca e due tetti di rame. Entrambi sono raggiungibili.

| Tempo obiettivo | Azione | Risultato visibile |
|---|---|---|
| 0–2 min | Recuperare la tela, aprire la mappa, bere e raccogliere un cocco | Sulla carta si vedono due disegni a margine e tre strappi |
| 2–5 min | Raccogliere legno, pietre e fibre. Fabbricare un’ascia e piantare un riparo | Primo punto di rinascita e scorta al sicuro |
| 5–8 min | Seguire il filo d’acqua fino alla grotta e liberare una bussola incastrata nel corallo | Sul dorso c’è la stessa rosa dei venti disegnata sulla mappa |
| 8–12 min | Completare la zattera, aprire la mappa e scegliere un disegno | Il secondo ago si orienta. La tela rossa diventa il primo gagliardetto |
| 12–15 min | Salpare verso un approdo a scelta | Primo incarico fuori casa e scoperta della differenza tra le isole |

I tempi sono obiettivi di prova. Per provare la ricetta dell’ascia (1 ramo e 1 pietra), la zona iniziale dovrà offrire almeno 16 legni, 8 fibre, 2 rami e 2 pietre accessibili senza attrezzi. Il tutorial riconosce le azioni già svolte. Il giocatore che fabbrica la zattera prima di trovare la bussola può usarla e tornare. La cassa alla riva conserva le eccedenze. Fame e sete si fermano sopra la soglia critica fino alla prima partenza.

### La carta di tuo padre

Nella grotta è rimasta una vecchia custodia da rilevatore. Sul coperchio, un’incisione del padre recita «Se ti perdi, appoggia il vetro sul disegno». Il primo ago, sottile e chiaro, indica sempre il nord. Il secondo, di ottone con la punta biforcuta, ripete una direzione registrata sulla carta.

1. Apri la mappa dall’inventario o dal comando rapido. Tocca uno schizzo, per esempio i due tetti di Portorame.
2. Appoggia la bussola sul disegno con un tocco. Il secondo ago ruota da solo e sul bordo appare il simbolo scelto. L’ago indica il punto di riferimento anche quando è fuori vista.
3. Al largo puoi seguire l’ago, cambiare obiettivo o ignorarlo. All’approdo l’ago si ferma sul simbolo. Il nascondiglio si scopre osservando l’ambiente.
4. Ogni frammento si incastra automaticamente nella mappa. Offre un indizio leggibile e una traccia del viaggio del padre. Chi trova un frammento fuori ordine riceve subito il relativo progresso.

### Dal primo scafo alla barca a vela

Ogni imbarcazione avrà la sua ricetta. Potrai tenere la precedente al molo e scegliere quale rischiare in base alla traversata. La tela rossa del prologo sarà un ricordo da esporre sullo scafo.

| Barca | Costo | Funzioni previste |
|---|---|---|
| Zattera | 8 legni, 4 fibre, come nella 0.3 | Aggiungere un secondo posto e un piccolo vano per le scorte |
| Scialuppa | 12 legni, 2 resine | Stiva più capiente e maggiore stabilità sulle onde |
| Barca a vela | 16 legni, 2 resine, 2 tele | Traversate più rapide col vento favorevole e spazio per un letto |

### La vita tra una spedizione e l’altra

- **Casa.** Progetto rapido per il riparo, poi moduli liberi con anteprima, rotazione e annullamento. Impedire di ostruire spiaggia d’arrivo, grotta e fontana. Un progetto e gli stessi moduli separati costano uguale.
- **Bisogni.** Salute, fame, sete ed energia. Se manca cibo o acqua si rallenta il recupero dell’energia. Nessun consumo durante l’assenza. Cucina, pesca e raccolta della pioggia preparano alle traversate. Temperatura solo con futuri biomi estremi.
- **Navigazione.** Un solo comando per governare, vela automatica opzionale e ancora. Un vento contrario rallenta lasciando sempre una velocità minima. In mare si possono incontrare bottiglie, legno galleggiante, mercanti e navi fantasma oltre ai kraken già presenti.
- **Sconfitta.** Rinascita all’ultimo letto sicuro o alla baia. Parte dei materiali comuni rimane in uno zaino recuperabile, galleggiante in mare. Mappa, bussola, frammenti, progetti, acquisti e progressi sono protetti. La protezione delle scorte nel tutorial andrà provata insieme al limite di fiato.
- **Ciurma.** Ognuno può finire la storia da solo. In gruppo si condivide la nave. Il capitano concede il timone. L’avanzamento della storia è personale. I presenti che prendono parte all’incarico ricevono ciascuno il frammento, anche se un amico lo ha già ottenuto. Le casse di missione rimangono disponibili agli altri.
- **Futuro.** Ciurma reclutabile, reputazione per imprese di esplorazione e costruzione, scambi e zone PvP chiaramente segnalate fuori dalle rotte della storia. Il primo arcipelago resta cooperativo.

## Direzione artistica

**Un libro di avventure di mare costruito in 3D.** Volumi semplici e sfaccettati, legno con venature dipinte, corde spesse, vele rattoppate dalla luce calda. Conservare le proporzioni riconoscibili degli avatar Roblox. Un dettaglio insolito per isola, come l’ombra del faro, basta a suggerire la maledizione.

| Tinta guida | Codice | Impiego |
|---|---|---|
| Blu d’abisso | `#12364B` | Mare profondo, inchiostro e profili in controluce |
| Turchese | `#32BDB2` | Acque basse e canali riparati |
| Sabbia | `#F3D69B` | Spiagge e carta consunta |
| Rosso vela | `#C74738` | Gagliardetto del protagonista, a partire dalla scialuppa |
| Ottone | `#D89A39` | Ago biforcuto, meccanismi del padre |
| Verde spettrale | `#97E6BD` | Presenze soprannaturali, rare e riconoscibili |

**Primo fotogramma giocabile.** Camera alle spalle del naufrago. La prua spezzata incornicia il lato sinistro. A destra il drappo rosso si muove verso la sorgente. In fondo i tetti di Portorame e le tre guglie sono visibili contemporaneamente. Il primo movimento appartiene al giocatore.

**Leggibilità da telefono.** Ogni costa si distingue anche in scala di grigi. All’orizzonte contano le sagome, da vicino i dettagli. Bussola e carta si aprono con un tocco, senza trascinamenti precisi. Pochi indicatori persistenti. La notte lascia visibili rive e punti d’attracco. Sottotitoli e segni visivi per tutti gli indizi sonori. Prevedere riduzione del rollio della camera.

**Suono.** Cime e risacca a Cala Guscio, martelli e richiami al porto, fischi alle guglie, bronzo a Campanaria. Al faro tornano insieme i tre motivi dei frammenti. Il secondo ago produce due scatti secchi quando trova la direzione.

[Guarda le tre illustrazioni e le indicazioni usate per realizzarle](concept/README.md)

## Economia e acquisti

Nella versione 0.3 non ci sono acquisti in Robux. Le offerte e i prezzi qui sotto sono ipotesi da provare.

Il giocatore raccoglie materiali e guadagna monete tramite contratti, pesca e tesori. Spende monete per progetti, provviste e arredi. Il tesoro finale conserva un valore visibile grazie alla polena esclusiva e all’ampliamento del covo. I Robux finanziano oggetti facoltativi e riconoscibili.

| Prima offerta da provare | Contenuto esplicito | Prezzo di prova |
|---|---|---|
| Vele del tramonto | Motivo e gagliardetto per ogni scafo compatibile | 79 Robux |
| Cabina del cartografo | Tavolo, lampada e libreria per il covo | 149 Robux |
| Sciabola della risacca | Variante da collezione con effetto di schiuma e statistiche equivalenti a una ricompensa gratuita | 249 Robux |

Mostrare una vera anteprima al porto e indicare cosa si ottiene. Acquisti diretti, permanenti e senza estrazione casuale. Il giocatore conserva l’accesso dopo un naufragio. Evitare offerte durante il tutorial e le sconfitte. Mappa, bussola, tesoro, indizi sul padre e tutte le rotte restano accessibili gratuitamente. Le ricompense ottenibili soltanto con imprese in gioco mantengono un’identità propria.

Prima di attivare le vendite, verificare gli acquisti e il ripristino degli accessi su un ambiente di test, il prezzo effettivamente mostrato e i requisiti Roblox correnti. Nessuna previsione di ricavo finché mancano dati reali. Per la pubblicazione consultare [Pass Roblox](https://create.roblox.com/docs/production/monetization/passes) e [DevEx](https://en.help.roblox.com/hc/en-us/articles/115005718246-Developer-Exchange-Terms-of-Use).

## Piano di sviluppo

### Prototipo 0.3 · Cosa abbiamo verificato

Le [prove automatiche](../tests/) simulano 144 rotte di navigazione, la raccolta, il consumo dei materiali, l’ormeggio, il recupero del diario e il fiato in acqua. Verificano anche tre esiti diversi della traversata. Aggirando i kraken o usando gli impulsi puoi arrivare con lo scafo intatto. Seguendo la rotta diretta senza reagire perdi la zattera in uso.

La posa al timone è stata provata simulando le articolazioni degli avatar R6 e R15. La resa delle animazioni e del mare nella versione 0.3 resta da verificare in Roblox Studio.

### Prossime prove con i giocatori

La prima prova è riuscita se una persona che scopre il gioco riesce a tornare al covo con il frammento senza spiegazioni esterne.

- [ ] Aprire la carta prima e dopo aver trovato la bussola. Scegliere Portorame e riconoscere la direzione indicata dalla forcella.
- [ ] Costruire in ordine diverso, varare due zattere, selezionarne una e ritrovare l’altra al rientro.
- [ ] Provare una deviazione e un combattimento. Controllare che il conto alla rovescia e la ricarica siano leggibili anche da telefono.
- [ ] Completare l’incarico di Ada, depositare il frammento e ripristinare il diario. Ritrovare ogni barca nel porto giusto con i danni subiti.
- [ ] Ripetere la missione in due. Verificare che ogni partecipante riceva il proprio frammento una sola volta e possa usare soltanto le proprie zattere.
- [ ] Misurare il tempo alla prima partenza, annotare dove ci si perde e osservare cosa si sceglie di fare dopo il primo ritorno.

### Prima versione pubblicabile · Il Mare delle Tracce

Completare cinque isole e tre scafi, costruzione modulare essenziale, fame e sete, pesca, cucina, ciclo giorno e notte, salvataggi, cooperazione e tesoro. Provare tutti e sei gli ordini di raccolta dei tre frammenti, compreso lo sbarco anticipato al faro. Aggiungere il negozio solo dopo aver verificato il percorso gratuito e i salvataggi.

### Dopo le prime prove

Scegliere le espansioni osservando cosa fanno i giocatori dopo il primo ritorno a casa. Per chi ama costruire, nuovi moduli e visite ai covi. Per chi torna in mare, rotte sommerse e apparizioni. Per chi gioca in gruppo, navi più grandi e incarichi di ciurma. La decisione narrativa principale resta quando, e se, mostrare il padre.

---

[Come giocare e dove trovare i sorgenti](../README.md) · [Galleria delle illustrazioni](concept/README.md)

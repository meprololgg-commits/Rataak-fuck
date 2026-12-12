--[[
	AutoTacticsAI v5.26  -  gioca al posto tuo (gioco tattico a turni)  -  Noobs in Combat

	CORREZIONI v5.25
	 - unita' troppo timide (restavano ferme / non attaccavano): le penalita' di squadra (isolamento, troppo avanti agli alleati, lontano
	   da rifornitori / spotter, terreno pesante, fanteria allo scoperto) ora sono "morbide": pesano CFG.TEAM_WEIGHT, hanno un tetto di
	   -5 in totale e si dimezzano / spariscono quando non si combatte da un po' o in modalita' aggressiva, cosi' l'avvicinamento al
	   bersaglio vince sempre. Restano piene solo le penalita' di sicurezza (linee di tiro e schegge alleate, zona morta, carburante)
	   ma piu' leggere (-3 invece di -5)

	CORREZIONI v5.24  (percorsi e gioco di squadra)
	 - OBIETTIVI: un punto di cattura che un alleato (giocatore) raggiunge prima o allo stesso turno non viene piu' assegnato ai miei
	   catturatori; se un alleato lo sta gia' catturando (accanto) i miei non catturano e gli altri puntano ad altri obiettivi
	 - LINEE DI TIRO E SCHEGGE: le unita' a tiro diretto / artiglieria degli alleati e i loro bersagli visibili creano corsie e zone di
	   scheggia: i miei non parcheggiano davanti a loro ne' dentro la scheggia; tile accanto ad artiglieria / imboscatori alleati evitati
	 - SQUADRA: non si avanza da soli (niente compagni entro 4 tile con nemici vicini) ne' molto piu' avanti degli alleati sullo stesso
	   nemico; i combattenti non si allontanano troppo dai rifornitori (HQ, depositi, camion miei e alleati) ne' dagli spotter radio
	   (le armi radio pesano di piu')
	 - MOBILITA': zona morta della gittata minima (artiglieria / aerei), carburante (se la classe consuma carburante a turno non finisce in
	   un tile da cui non torna a un rifornitore), veicoli lontano dai terreni con costo di movimento alto (tabella del movementType),
	   fanteria in trincea / edifici / bunker invece che allo scoperto con il nemico vicino, strettoie evitate anche dai veicoli lenti

	CORREZIONI v5.23
	 - elicotteri fermi a terra con pieno di carburante, munizioni e vita: il calcolo del carburante usava la mobilita' dell'elicottero
	   atterrato (0, quindi 1 tile per turno) e il margine di sicurezza, e risultava sempre "a corto". Ora la forma atterrata usa la
	   mobilita' di volo e un'unita' con il serbatoio pieno non e' mai a corto di carburante
	 - muoversi dopo il decollo: dipende dai dati (fireOnMove dell'abilita' di trasformazione); se il gioco rifiuta il movimento subito
	   dopo il decollo lo si impara e da li' in poi l'elicottero decolla e basta, altrimenti si muove subito
	 - log "elicottero resta a terra: motivo"

	CORREZIONI v5.22
	 - Aerial Tanker / rifornitori che servono unita' in volo (w.resupply + canTargetGrid("air")): peso HP x0.1, non inseguono nessuno
	   solo per curarlo; contano solo carburante e munizioni
	 - IDROVOLANTI (Seaplane <-> SeaplaneLanded): stessa logica di atterraggio degli elicotteri, ma i tile validi vengono dalla tabella di
	   movimento della forma da atterrato (movementType di getTransformStats: ship_light su Water / Coast); a terra restano unita' navali
	   che si muovono e sparano normalmente
	 - visuale aerea: per le unita' aeree i tile che bloccano la vista dall'alto (blockAirFOW: Tunnel, Void) contano come zone cieche
	 - rientro per carburante: il margine usa canDieAfterNofuel della classe

	CORREZIONI v5.21  (elicotteri / aerei secondo le regole del wiki)
	 - CUMBERSOME degli elicotteri: in un turno o si muovono o si trasformano (atterrano / decollano). Se un tile di atterraggio valido e'
	   gia' in portata si atterra direttamente (l'ordine porta l'elicottero sul tile); altrimenti si vola e si atterra il turno dopo
	   (dopo un movimento non si prova nemmeno a trasformarsi); dopo il decollo niente movimento nello stesso turno
	 - ELICOTTERI DI TRASPORTO / RIFORNIMENTO guidati dai DATI del gioco (se in volo gia' funzionano, nulla cambia): se in volo non
	   possono scaricare (canUnload falso) atterrano a distanza utile dal nemico / dal punto da catturare, scaricano e ripartono; se in
	   volo non possono caricare un'unita' lenta / trainata atterrano accanto e la caricano; se in volo il loro rifornimento e' bloccato
	   (w.locked) e a terra no, atterrano accanto a chi ne ha bisogno e rifornisce da terra. Restano posati al massimo 2 turni
	 - CARBURANTE e CONTRAEREA: gli aerei / elicotteri rientrano con 2 turni di margine (3 con contraerea nemica nota) calcolati su un
	   percorso piu' lungo del 25%; il rischio vicino a unita' anti-aeree pesa di piu' (x1.8, prima x1.3)

	CORREZIONI v5.20
	 - elicotteri: possono atterrare anche in FORESTA (restano esclusi Urban, bunker, trincee, siepi, montagne, rampe, acqua)
	 - DROP dei passeggeri in tempo reale e a portata di RANGE: il trasporto valuta ogni tile raggiungibile controllando se un
	   passeggero, sceso su un tile adiacente, puo' attaccare con il SUO range (FiringRange, come il controllo d'attacco); un tile cosi'
	   conta come un attacco. Non serve piu' arrivare al "punto" del trasporto: appena un passeggero puo' colpire, viene mandato giu'
	   (lo scarico si ricontrolla a ogni passo, prima e dopo ogni movimento del trasporto)

	CORREZIONI v5.19  (elicotteri: atterraggio)
	 - ATTERRAGGIO SOLO DOVE SI PUO': mai su Urban / bunker / trincee / foreste / siepi / montagne / rampe / acqua, mai sopra un'unita' o
	   un edificio. Il tile si sceglie ACCANTO a un rifornitore (HQ, deposito, camion, anche di alleati) fra quelli validi e SICURI
	   (rischio calcolato con le statistiche da atterrato: a terra lo colpiscono anche fanteria e carri); con poco carburante accetta
	   un tile un po' meno sicuro invece di precipitare
	 - l'ordine di atterraggio e' Ability(unita', arma, x, y) con il TILE DI ATTERRAGGIO preso da getTransformNodes (lo stesso elenco del
	   client), non piu' sempre il tile sotto l'elicottero (era la causa dell'atterraggio non riuscito); se il tile non e' ancora in
	   portata si sposta in volo sul migliore, una volta per turno; ogni tile fallito non si ripete nel turno
	 - decollo: tile attuale, altrimenti un tile proposto dal gioco; la meta di rientro e' un tile valido accanto al rifornitore piu'
	   vicino che ne ha uno (non piu' il rifornitore stesso)

	CORREZIONI v5.18
	 - ARTIGLIERIA (radioWeapon: Mortar team / halftrack, Heavy mortar, Field gun, Mobile field gun, Howitzer, Mobile howitzer, Rocket
	   battery / truck, Gun carrier, Assault gun, Bunker buster: tutte hanno il terzo valore di range = tiro con radio): si produce
	   solo con una linea di base (4+ combattenti non artiglieria), almeno uno spotter (mio o alleato; l'APC ha la radio) e un
	   motivo nella composizione nemica (trincerati / in copertura / fortificazioni / lunga gittata / artiglieria / fanteria
	   ferma); tetto 1 pezzo ogni 3 combattenti di linea e 2 per spotter. Vale anche come scelta "pesante" e di massa
	 - TRASPORTI (Transport truck, Light carrier, Halftrack, APC, IFV, Utility heli, Cargo transport, navi): senza nessun trasporto
	   ATTIVO ma con unita' lente / trainate / fanteria (3+), fronte lontano (> 14 tile) o 6+ combattenti se ne produce uno con
	   priorita' di bisogno essenziale (meglio piu' economico e di terra; piu' forte con soldi in eccesso)
	 - RIFORNITORI (Supply wagon / truck / carrier, Utility heli, Cargo transport): soglia minima di rifornitori ATTIVI: 1 con 3+
	   combattenti, 2 con 8+ combattenti / 4+ unita' a carburante / 3+ unita' lontane (> 10 tile) da HQ e depositi, 3 con 14+;
	   piu' 1 ogni 6 combattenti; sotto soglia e' un bisogno essenziale (prima di risparmiare per i pesanti)
	 - ELICOTTERI (Utility heli, Cargo transport, Armed heli, Missile heli, Heavy gunship): da atterrati possono stare SOLO su
	   Plains / Snow / Road / Railroad / Railcross / Dunes (movementType "landing-spots"). Prima di posarsi si verifica con
	   canMoveTo(x, y, statistiche da atterrato) + tabella terreni + niente unita' a terra sopra + rischio basso; se il tile non
	   e' valido si sposta (una volta per turno) su un tile valido adiacente al rifornitore, altrimenti resta in volo (niente cicli).
	   In volo puntano a un tile di atterraggio valido accanto al rifornitore (non al rifornitore); mai atterraggio con passeggeri
	   (a terra la capacita' e' 0: restavano bloccati): si scarica in volo. Decollano se a terra sotto tiro letale. Rientro a
	   rifornirsi con un turno di margine in piu' (consumano carburante ogni turno)
	 - CARGO (Utility heli: fanteria, capacita' 2; Cargo transport: fanteria / veicoli / trainati, capacita' 3): con passeggeri a
	   bordo li consegnano prima di fare i rifornitori (ferry: scarico in gittata / vicino ai punti), a vuoto vanno a prendere
	   unita' bloccate / lente (pickup); il Supply funziona in volo (a terra e' bloccato)
	 - PVP / IMBOSCATE NELLA NEBBIA: tile con terreni che bloccano la vista (Forest, Hedgerow, Mountain, Urban, Bunker) ancora non
	   esplorati penalizzano i mezzi di valore (la fanteria fa da ricognitore / esca), piu' se e' gia' stato visto un imboscatore
	 - PENETRAZIONE / DANNO SPRECATO: -14 ai colpi che rimbalzano su corazzati (danno < 8% della vita) e malus all'overkill di
	   un'unita' di valore su un bersaglio economico
	 - NASCITA SICURA: i nuovi arrivi non nascono in zone di fuoco note (pericolo atteso vs vita); con un mio punto di cattura sotto
	   attacco nascono il piu' vicino al punto. Se ogni tile e' letale e non c'e' un punto da difendere non si compra (soldi risparmiati)

	CORREZIONI v5.17
	 - PRODUZIONE VARIA: le unita' da combattimento hanno penalita' forte per ogni copia dello stesso modello (0.7^n), un tetto di
	   copie (30% dei combattenti, min 2: oltre il punteggio crolla ma non va a zero), penalita' per la quota della stessa CLASSE
	   nell'esercito e bonus per modello / classe nuovi: non si ripete piu' lo stesso fante economico
	 - TUTTI I PRODUTTORI: gli acquisti vanno a turno (una unita' a testa per giro, parte chi ha comprato meno, a parita' ruota ogni
	   turno) invece di far spendere tutto al primo; chi non compra scrive il motivo nel log ("produttore ... fermo: ...") e a
	   fine fase "produzione per produttore"
	 - SEGNALI: "alleato che blocca" ora manda anche "Move here" (CommWheel) sul tile dell'alleato, oltre al ping 3D; la richiesta di
	   rifornimento a un alleato manda "Need help" e anche il ping 3D sul tile del rifornitore alleato. CommWheel e ping hanno
	   code e attese indipendenti

	CORREZIONI v5.16
	 - PRODUZIONE ADATTIVA: la composizione nemica (T.comp) ora si calcola SEMPRE su nemici visibili + ricordati di recente (peso 1 /
	   0.6) e divisa per tipo (fanteria / corazzati / veicoli leggeri / aria / fortificazioni / artiglieria / spotter / AA), anche
	   senza unita' corazzate mie (riferimento di corazza: la mia, altrimenti il nemico visto, altrimenti il negozio). L'efficacia di
	   un'unita' in produzione e' pesata su quella composizione (+ un'ipotesi di base ricavata dal negozio finche' si e' visto poco),
	   conta solo il danno UTILE (l'eccesso oltre la vita del bersaglio e' sprecato: niente piu' fanteria pesante anti-carro contro
	   soli fanti) e gli specialisti anti-carro sono penalizzati / limitati se non ci sono corazzati. Spotter, rifornitori e medici
	   crescono con il bisogno reale del fronte (armi radio senza spotter, nemici trincerati / lontani, unita' ferite / a secco)
	 - NEBBIA DI GUERRA: il tiro alla cieca e' l'ULTIMA scelta: solo se da (x, y) non c'e' nessun bersaglio visibile a tiro e nessun
	   nemico visibile vicino; solo su un tile ancora fuori vista (isBlind); se il tile e' in vista e vuoto (il nemico e' andato via
	   dopo aver sparato) il punto di sparo viene scartato (T.shooters / sos / ricerca); un colpo a vuoto lo scarta subito. Chi spara
	   da un tile GIA' visibile non e' mai "alla cieca". Controllo a inizio turno (verifyShooters)
	 - UNITA' ECONOMICHE (prezzo basso) quasi mai prodotte: l'efficacia sottraeva il danno subito, quindi chi ha poca vita finiva a
	   punteggio <= 0 prima del confronto col prezzo. Ora la fragilita' e' un divisore (efficacia / (1 + danno subito / 2)) e il
	   punteggio e' quasi "efficacia per tix" (prezzo^0.85); con tanti soldi i pesanti arrivano al massimo al 60% dell'esercito
	 - COMUNICAZIONE IN GIOCO al posto degli Highlight 3D: ping / CommWheel del client (Socket "CommWheel" / "HighlightTile") per
	   "alleato che blocca" (marcatore sul tile) e "rifornimento richiesto a un alleato" (Need help sul tile dell'unita'), con coda,
	   attesa minima, massimo per turno e deduplica; interruttore "Segnali" nel pannello

	CORREZIONI v5.15
	 - FUOCO DI RISPOSTA dalla nebbia: l'evento client_unit_attacked da' l'attaccante (anche se nascosto); la sua posizione viene
	   memorizzata e, finche' non e' visibile, lo si colpisce "alla cieca" sul suo tile come fa il client (Attack con {x, y} su un
	   tile della gittata, FiringRange segna i tile fuori vista con isBlind). Valutato da bestAttackFrom (anche per scegliere dove
	   muoversi), massimo 2 colpi per sparatore a turno, niente armi radio / bersagli aerei. Log: "colpo da ..." e "attacco alla cieca"
	 - trasporti: mobility kill (status 2) o serbatoio vuoto = fuori uso: tutti i passeggeri scendono; nessuno sale su un trasporto
	   fuori uso (ne usa un altro, se c'e'); un trasporto fuori uso non va a prendere nessuno; tornano utilizzabili appena
	   riforniti / ripristinati (le condizioni si rivalutano ogni turno) e i rifornitori danno priorita' a un trasporto a secco
	CORREZIONI v5.14
	 - radio: l'artiglieria usa anche le radio degli spotter ALLEATI (T.allSpotters: prima i miei, poi gli alleati, fino a 4); +10 ai colpi
	   radio su bersagli fermi / trincerati, artiglieria e spotter nemici o nemici raggruppati
	 - trasporto di sole unita' radio: si ferma a distanza di sicurezza (max(gittata minima + 1, min(gittata, 5))) invece di
	   buttarsi nel fuoco; scarico delle unita' radio solo su tile FUORI dal fuoco diretto (perdita attesa <= 35% della vita, salvo
	   trasporto in pericolo) da cui un tiro radio e' confermato, con bonus per tile sicuri, in copertura e a gittata; se non c'e'
	   un tile cosi' restano a bordo
	 - cedere il passo: se un rifornitore / medico (o chi va verso un rifornimento) e' bloccato da una MIA unita', questa si sposta di
	   un tile di lato (una volta per turno, non se spara da li' / tiene la posizione); alleato NON mio: evidenziato in ARANCIONE
	   (Highlight 3D) con log e stato
	 - rifornimento da alleati non miei: i loro rifornitori con scorte sono fonti valide, evidenziati in CIANO quando li si raggiunge
	CORREZIONI v5.13
	 - scarico: i passeggeri vengono piazzati per prima cosa dentro gli EDIFICI (Urban) adiacenti al trasporto (se validi e con un
	   motivo per scendere). Se il piazzamento non viene confermato si prova un altro tile solo se da li' il passeggero puo' colpire un
	   nemico (fino a 3 tentativi, ogni tile gia' fallito non si ripete); se nessun tile funziona resta nel trasporto
	CORREZIONI v5.12
	 - produzione: SALVADANAIO per l'unita' migliore (nessun risparmio finche' ci sono meno di 5 combattenti, poi 30% dell'incasso,
	   45% con 8+); il resto compra in massa unita' economiche (mentre si risparmia si preferiscono le piu' economiche); il
	   salvadanaio non supera i tix rimasti e si svuota comprando il pesante
	 - perk CUMBERSOME (nel gioco: arma primaria con fireOnMove == false, "non puo' sparare e muoversi nello stesso turno"): se si muove
	   prima non spara, se spara prima non si muove. Ora: spara senza muoversi se ha un bersaglio, e' attratta da tile di postazione
	   (nemico a gittata, spara dal turno dopo), con un nemico che sta per entrare in gittata resta in postazione invece di
	   muoversi e perdere il tiro, e prende il TRASPORTO per spostarsi solo quando la zona e' tranquilla (nessun nemico visibile
	   o ricordato entro 12 tile), poi si piazza di nuovo
	CORREZIONI v5.11
	 - HQ / depositi che non rifornivano ne' curavano: (1) la v5.9 escludeva TUTTI i rifornitori mobili come bersagli anche per l'HQ:
	   ora la regola vale solo fra camion mobili e solo se esiste una fonte fissa; (2) l'HQ produceva per primo e finiva le azioni di
	   attacco (sono i posti di produzione E il Supply): se un'unita' bisognosa puo' raggiungerlo nel turno tiene libera una azione
	 - scarico / trasporto: il trasporto punta alla gittata dei PASSEGGERI (la piu' corta fra gli armati a tiro diretto, artiglieria
	   radio esclusa) e non piu' alla piu' lunga; si ferma meno al limite del fuoco nemico (rischio ridotto per chi porta truppe);
	   la valutazione del tile di scarico conta solo bersagli visibili. Log "scarico" con distanza dal nemico e gittata
	CORREZIONI v5.10
	 - IMBARCO: il client del gioco carica un passeggero con Socket.emit("Transport", idTrasporto, idPasseggero) (click sul trasporto
	   alleato), NON con un Move sul tile del trasporto. Lo script mandava Move: il server lo trattava come movimento normale
	   (azioni / punti movimento a 0 senza salire). Ora usa lo stesso comando del client; il Move (e il suo fallback diretto) non
	   e' piu' usato per salire. Lo scarico gia' usava Transport(trasporto, passeggero, x, y)
	CORREZIONI v5.9
	 - rifornitori: contano solo quelli ATTIVI (con scorte); la produzione di nuovi camion scatta come "essenziale" solo con >= 5
	   combattenti, >= 3 unita' a corto di scorte e meno di 1 camion ogni 5 combattenti (bonus ridotto)
	 - trasporti: solo se ci sono unita' lente / trainate / "da piazzare" (non sparano dopo essersi mosse), al massimo 1 ogni 2 di loro
	 - niente "abbracci" fra camion: i rifornitori mobili non sono mete / bersagli di altri rifornitori; un camion vuoto torna a una
	   fonte FISSA (HQ / deposito)
	 - unita' "da piazzare" (armi che non sparano in movimento) prendono il taxi se la meta richiede piu' di un turno a piedi
	 - imbarco: se il Pathfinding non ha il nodo del trasporto ma e' adiacente e puo' caricare, Move diretto sul suo tile (vale anche
	   con 0 punti movimento)
	 - esercito piccolo (< 6 combattenti): si compra subito la linea di base, niente risparmio per l'unita' pesante
	CORREZIONI v5.8  (produzione)
	 - rifornitori / ambulanze / trasporti con un TETTO reale: nessuno finche' non ci sono almeno 4 combattenti, rifornitori al massimo
	   1 ogni 4 combattenti (bonus piu' basso e solo se servono davvero), trasporti solo con almeno 3 fanti e massimo 2
	 - linea solida prima: i combattenti efficaci pesano di piu' finche' l'esercito e' piccolo (< 8 unita')
	 - radio: conta gli spotter miei E quelli degli alleati; con artiglieria / armi radio e nessuno spotter si produce PRIMA lo
	   spotter, con gia' abbastanza spotter non se ne producono altri, e niente artiglieria (nemmeno come unita' pesante) senza spotter
	CORREZIONI v5.7  (rifornimento: elicotteri a terra per primi, gli altri solo se davvero a corto di vita/munizioni/carburante;
	  colpi dalla nebbia: chi spara da fuori vista viene ricordato e inseguito, le unita' vicine rispondono verso il punto di fuoco)
	CORREZIONI v5.6  (tiro bloccato da terreno / unita')
	 - se la meta e' un nemico, un tile e' gia' "a gittata" ma da nessun tile si puo' sparare davvero (dislivello, copertura totale, unita'
	   in mezzo), l'unita' non si ferma piu' al limite della gittata: riprova con distanza voluta piu' corta (1 per le armi a tiro diretto
	   corto) e avvicinamento doppio. Log: "tiro bloccato ... mi avvicino"
	 - i tile a gittata nominale dalla meta vengono sempre verificati con FiringRange (fino a 6 in piu'), cosi' i tile "sicuri / in
	   copertura" non li escludono dalla verifica
	 - un tile da cui si spara davvero ha un bonus (piu' alto se non si combatte da un po' o in modalita' aggressiva): copertura e "resta"
	   non battono piu' un tiro vero
	 - corsie: penalita' ai tile dietro unita' lente / senza via libera in avanti o in mezzo alla folla, cosi' le unita' si allargano
	 - (gia' presenti) il controllo finale di tiro usa la posizione reale e conta i fallimenti solo se il server non conferma

	CORREZIONI v5.5
	 - rifornimento carburante: isMissingFuel() senza argomento e' vero SOLO a serbatoio vuoto, quindi i rifornitori non
	   consideravano "in bisogno" un elicottero / aereo finche' non era a secco. Ora conta il carburante <= 60% (e la funzione del
	   gioco con true quando sono adiacenti). Un rifornitore insegue solo chi puo' davvero rifornire (il Supply dei camion colpisce
	   bersagli a terra: un elicottero atterra accanto al camion; l'aereo rifornitore rifornisce in volo) e gli aerei (non elicotteri)
	   cercano solo rifornitori aerei, non camion che non possono servirli
	 - scarico: scendere conta come muoversi, quindi dropScore conta solo le armi che sparano in movimento e usabili; subito dopo
	   lo scarico il passeggero spara a quello che ha a tiro (se non puo', niente)

	CORREZIONI v5.4
	 - scarico: i passeggeri scendono SOLO con un motivo (da un tile accanto possono attaccare un nemico, oppure sono catturatori
	   accanto/vicino a un punto da catturare o a un'unita' neutrale, oppure il trasporto sta per morire, oppure il trasporto non puo'
	   piu' avvicinarsi e da li' raggiungono il nemico a piedi). Prima bastava un nemico "entro 9 tile" o un trasporto senza
	   movimento e scaricava tutti subito. Se non c'e' un motivo valido non marca piu' il passeggero come "fallito": ci riprova dopo
	   che il trasporto si e' mosso. Il trasporto punta a un punto di cattura (se ha un catturatore) o a gittata+1 dal nemico
	 - percorsi: il campo ora e' una ricerca di Dijkstra con il COSTO reale del terreno (foresta, siepe, strada...), non piu' un
	   conteggio di passi: i veicoli non fanno piu' giri nel bosco fitto. Il nemico bersaglio si sceglie col percorso reale piu'
	   corto fra i primi 4 (non quello piu' vicino in linea d'aria ma dietro un fiume / dislivello); anche i catturatori sono
	   abbinati ai punti col percorso reale

	CORREZIONI v5.3
	 - terreni: il gioco da' copertura con "defence" (foresta, siepi, trincee) ma anche con "armor": gli EDIFICI (Urban, armor 10) e i
	   bunker (armor 15) hanno defence 1, quindi lo script li vedeva come terreno nudo e le unita' a piedi non li cercavano mai.
	   Ora edifici e bunker contano come copertura forte (le unita' a piedi la cercano di piu', soprattutto col nemico vicino);
	   anche il tile dove l'unita' si trova gia' conta con la sua copertura (prima ne aveva zero e l'unita' usciva da edifici e foreste)

	CORREZIONI v5.2
	 - carrier: chi sale non viene piu' scaricato subito perche' il trasporto ha finito i movimenti (loop salgo/scendo),
	   una sola salita per turno, il trasporto va a prendere solo chi poi sale davvero (stessa regola), errori di imbarco isolati
	 - mai piu' turno regalato: se NESSUNA unita' agisce ma qualcuna potrebbe, lo script aspetta e riprova, poi passa in modalita'
	   aggressiva (rischio ridotto, avvicinamento piu' forte) e infine usa una rete di sicurezza semplice (spara / si avvicina al
	   nemico o esplora). All'inizio del turno aspetta che il server abbia dato le azioni alle unita'.
	   Nel log: "nessuna unita' ha agito ma N potrebbero" e "rete di sicurezza: muovo"

	CORREZIONI v5.1
	 - il campo dei percorsi (rampe/livelli) scartava TUTTI i tile perche' canAccessTerrainAt ritorna un costo, non "true":
	   le unita' non vedevano nessuna strada e restavano ferme / il turno finiva subito. Ora il tile e' valido se il costo esiste,
	   e se il campo non da' risposta si usa la distanza semplice (l'unita' non si congela mai)
	 - imbarco: i nodi con un trasporto NON stanno nella lista dei tile del Pathfinding (sono "occupati"): ora si cercano
	   i trasporti uno a uno nella mappa dei nodi. I trasporti vuoti vanno a prendere anche chi ha la meta troppo lontana
	 - unita' senza tile liberi rivalutate a ogni passata; dopo la produzione si aspetta che le unita' nuove abbiano il modello
	 - produzione: conta i posti di produzione (azioni di attacco dei produttori); se i soldi bastano per un pesante in ogni
	   posto si comprano solo pesanti; fanteria comprata DENTRO un trasporto vuoto adiacente se il fronte e' lontano

	NOVITA' v5 (tolto registratore / replay / rejoin)
	 - attacco affidabile a fine movimento: l'attesa dell'arrivo non da' piu' l'unita' per ferma se l'animazione parte in ritardo,
	   e un CONTROLLO FINALE a unita' ferme fa sparare chi aveva un nemico a tiro e non l'ha colpito (log "attacco (controllo finale)")
	 - percorso reale con LIVELLI e RAMPE: campo di distanze (ricerca a onda dal bersaglio) con le regole di quota del gioco;
	   chi non puo' scendere/salire va verso la rampa giusta invece di fermarsi sul bordo; nemici irraggiungibili a piedi scartati
	 - taxi: il trasporto parte dal percorso reale (piu' di 2 turni a piedi, o irraggiungibile a piedi) e sale sul veicolo
	 - produzione: bisogni essenziali (rifornitori, ambulanze, catturatori, AA) -> UNITA' PESANTI (si risparmia una quota
	   dell'incasso e si compra la piu' efficace contro il nemico visto) -> massa di unita' economiche con quello che avanza
	 - le impostazioni (toggle e pausa) si salvano in AutoTacticsAI_cfg.json, la pausa anche in AutoTacticsAI_speed.txt

	NOVITA' v3
	 - turno istantaneo: non aspetta le animazioni. Dopo ogni comando aspetta solo la conferma del server
	   (azioni/punti movimento che cambiano) e aggiorna subito la sua mappa interna (posizioni, caselle occupate)
	 - unita' senza azioni utili (0 movimento, niente da fare) saltate subito; passate successive solo per chi e' cambiato
	 - cattura: SEMPRE prima di muoversi (dopo un Move il gioco azzera le azioni di movimento e rifiuta Capture);
	   blocco cattura dopo il movimento nello stesso turno; mai sparare ai punti di cattura
	 - attacco PRIMA del movimento: se un nemico e' gia' a tiro l'unita' spara e resta li'; solo dopo (se ha ucciso
	   o non ha altro da colpire) va verso il suo obiettivo
	 - rifornitori: cercano di continuo alleati con poche munizioni / carburante / HP e vanno a rifornirli
	 - imbarco intelligente di unita' bloccate / senza movimento su trasporti alleati vicini con posto libero
	 - scarico "in gittata": il tile di scarico sta dentro la gittata utile (min/max) dei bersagli in arrivo, mai in fuoco letale
	 - movimento multiplo: valuta la destinazione finale e non spreca i punti movimento in un vicolo cieco
	 - bunker / trincee: tengono la posizione salvo costrizione / niente munizioni / ordine piu' importante
	 - ruoli di squadra: piccola guarnigione sui punti chiave, il resto spinge e cattura
	 - unita' non combattenti (senza armi) ignorano catture e neutrali; le armate catturano solo se sicuro

	Implementa la "Smart Tactical AI Specification":
	 1  vantaggio di gittata, scelta arma migliore, priorita' anti-carro / minacce ad alto AP
	 2  ambush: controllo trigger, esca (unita' economiche per prime), valore atteso, memoria ultime posizioni
	 3  soccorso veicoli bloccati (pinned) / morale basso, scelta soccorritore in base alla minaccia
	 4  elicotteri: Get Up obbligatorio, rientro per rifornimento (fuel/munizioni/HP), atterraggio, evita AA
	 5  punti di cattura: mai sparare agli edifici, un solo catturatore riservato, difesa dei punti alleati
	 6  ambulanza / rifornitori / produzione adattiva in base alla composizione nemica vista
	 7  imboscate in copertura, scarico trasporti in base al ruolo
	 8  turno rapido (cache per turno) + fuoco concentrato, radio+artiglieria, "No Turret", corsie libere

	Nessun dato nascosto: la posizione dei nemici viene usata solo se sono visibili (nebbia di guerra);
	per gli altri si usa la memoria dell'ultima posizione vista.

	I ruoli delle unita' NON dipendono dai nomi: vengono letti dalle statistiche del gioco
	(gittata, armi, perk radio / ambush / capture / fuel / transport, classe, prezzo).

	Usa gli stessi moduli e gli stessi remote del client del gioco
	(Socket: Move / Attack / Capture / Ability / Transport / CreateEntity, Event: EndTurn).
]]

local Players = game:GetService("Players")
if not game:IsLoaded() then game.Loaded:Wait() end
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G
if genv.AutoTacticsAI and genv.AutoTacticsAI.Destroy then
	pcall(genv.AutoTacticsAI.Destroy)
end

-- ===================== CONFIG =====================
local CFG = {
	AUTO_MOVE    = true,   -- muove le unita'
	AUTO_ATTACK  = true,   -- attacca
	AUTO_CAPTURE = true,   -- cattura edifici
	AUTO_SKIP    = true,   -- passa il turno quando ha finito
	AUTO_BUILD   = true,   -- produce unita' (adattivo)
	AUTO_SUPPORT = true,   -- cura / rifornisce / scarica trasporti / elicotteri
	DELAY        = 0.5,    -- pausa in secondi fra un comando e il successivo (la scrivi nel pannello, si salva in AutoTacticsAI_speed.txt)
	TURN_START_DELAY = 0,
	MOVE_TIMEOUT   = 12,
	ATTACK_TIMEOUT = 8,
	ACK_TIMEOUT    = 1.2,  -- attesa massima della conferma del server per un comando (solo se non arriva)
	SETTLE_TIMEOUT = 6,    -- attesa massima dell'animazione, usata SOLO quando serve la posizione reale (trasporti / multi-mossa)
	BUSY_WAIT      = 2.5,  -- a inizio turno aspetta al massimo questo tempo le animazioni del nemico
	MAX_CANDIDATES = 12,   -- tile valutati con FiringRange per unita' (piu' alto = piu' preciso ma piu' lento)
	BUILD_RESERVE  = 0,    -- tix da tenere da parte quando produce
	SMART_PATH     = true,   -- percorso reale verso il nemico (muri, fiumi) invece della distanza in linea d'aria
	ROUTE_BUDGET   = 3,      -- secondi massimi per turno spesi a calcolare percorsi (poi usa la distanza semplice)
	CAPTURE_LOCKOUT   = true,  -- niente cattura nello stesso turno in cui l'unita' si e' mossa
	NONCOMBAT_CAPTURE = false, -- unita' senza armi catturano / considerano neutrali?
	BLIND_FIRE  = true,   -- risponde al fuoco: colpisce "alla cieca" il tile di chi ha appena sparato dalla nebbia (solo se non c'e' nessun bersaglio visibile)
	COMM        = true,   -- segnali in gioco (CommWheel / ping) per "alleato che blocca" e "rifornimento richiesto a un alleato"
	COMM_MAX    = 3,      -- al massimo questi segnali per turno
	COMM_GAP    = 1.2,    -- secondi minimi fra due segnali (CommWheel); i ping (HighlightTile) rispettano anche CONFIG.highlightDelay
	SUPPLY_HP   = 0.5,    -- i rifornitori curano chi (non elicottero a terra) ha meno di questa quota di vita
	SUPPLY_FUEL = 0.25,   -- ... e rifanno il pieno a chi ha meno di questa quota di carburante (praticamente a secco)
	GARRISON_RATIO    = 0.25,  -- quota massima di unita' da combattimento tenuta in guarnigione sui punti chiave
	HEAVY_RATIO       = 0.5,   -- "pesante" = prezzo >= questa quota del combattente piu' caro in vendita
	HEAVY_SHARE       = 0.4,   -- al massimo questa quota dell'esercito da combattimento puo' essere pesante
	HEAVY_SAVE        = 0.4,   -- quota dell'incasso messa da parte ogni turno per comprare il prossimo pesante (il resto: massa economica)
	TEAM_WEIGHT       = 0.6,   -- peso (0 = spento) delle penalita' di squadra morbide (isolamento, distanza da rifornitori / spotter, ...)
	DEBUG = true,
}
-- pausa fra un comando e il successivo: valore scritto dall'utente, salvato su file
local SPEED_FILE = "AutoTacticsAI_speed.txt"
pcall(function()
	if isfile and isfile(SPEED_FILE) then
		local v = tonumber((readfile(SPEED_FILE):gsub("%s+", "")))
		if v then CFG.DELAY = math.clamp(v, 0, 10) end
	end
end)
local function stagger()
	task.wait(math.max(CFG.DELAY or 0, 0.03))
end

local running = false
local alive = true
local statusText = "Fermo"
local setStatus -- definita dopo la GUI

local function ensureIdentity()
	if setthreadidentity then pcall(setthreadidentity, 8)
	elseif setidentity then pcall(setidentity, 8)
	elseif syn and syn.set_thread_identity then pcall(syn.set_thread_identity, 8) end
end
ensureIdentity()

local function dbg(...)
	if CFG.DEBUG then print("[AI]", ...) end
end

local lastPlayedSerial = -1
local lastPlayedAt = 0

-- ===================== IMPOSTAZIONI (salvate su file) =====================
local HttpService = game:GetService("HttpService")
local SAVE_FILE = "AutoTacticsAI_cfg.json"
local SAVED_CFG = {"AUTO_MOVE", "AUTO_ATTACK", "AUTO_CAPTURE", "AUTO_SKIP", "AUTO_BUILD", "AUTO_SUPPORT", "COMM"}
local function saveState()
	pcall(function()
		if not writefile then return end
		local cfgOut = {DELAY = CFG.DELAY}
		for _, k in ipairs(SAVED_CFG) do cfgOut[k] = CFG[k] end
		writefile(SAVE_FILE, HttpService:JSONEncode({cfg = cfgOut}))
	end)
end
pcall(function()
	if isfile and isfile(SAVE_FILE) then
		local d = HttpService:JSONDecode(readfile(SAVE_FILE))
		for k, v in pairs(d.cfg or {}) do if CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end end
	end
end)

-- ===================== GUI (CoreGui) =====================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoTacticsAI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
local okParent = pcall(function() gui.Parent = game.CoreGui end)
if not okParent or not gui.Parent then
	okParent = pcall(function() gui.Parent = (gethui and gethui()) end)
end
if not okParent or not gui.Parent then
	pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end)
end

local BG, PANEL, ACC, OK_C, BAD_C, TXT = Color3.fromRGB(24, 26, 32), Color3.fromRGB(36, 39, 48), Color3.fromRGB(70, 120, 230), Color3.fromRGB(46, 160, 90), Color3.fromRGB(200, 60, 60), Color3.fromRGB(235, 235, 240)
local touch = UIS.TouchEnabled
local FULL_H = 262

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(touch and 250 or 230, FULL_H)
main.Position = UDim2.new(0, 14, 0.5, -FULL_H / 2)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(70, 74, 90)

local bar = Instance.new("Frame", main)
bar.Size = UDim2.new(1, 0, 0, 28)
bar.BackgroundColor3 = PANEL
bar.BorderSizePixel = 0
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel", bar)
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -64, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.Text = "Auto Tactics AI v5.26"
title.TextColor3 = TXT
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left

local function mkBtn(parent, text, size, pos, color)
	local b = Instance.new("TextButton", parent)
	b.Size, b.Position, b.Text = size, pos, text
	b.BackgroundColor3, b.TextColor3 = color or PANEL, TXT
	b.Font, b.TextSize, b.AutoButtonColor, b.BorderSizePixel = Enum.Font.GothamBold, 13, true, 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local minBtn = mkBtn(bar, "-", UDim2.fromOffset(24, 20), UDim2.new(1, -54, 0, 4), BG)
local closeBtn = mkBtn(bar, "X", UDim2.fromOffset(24, 20), UDim2.new(1, -28, 0, 4), BAD_C)

local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, 0, 1, -28)
body.Position = UDim2.fromOffset(0, 28)
body.BackgroundTransparency = 1

local status = Instance.new("TextLabel", body)
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, -16, 0, 20)
status.Position = UDim2.fromOffset(8, 4)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextColor3 = Color3.fromRGB(180, 185, 200)
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Text = "Fermo"

local playBtn = mkBtn(body, "PLAY", UDim2.new(1, -16, 0, touch and 38 or 32), UDim2.fromOffset(8, 28), OK_C)
playBtn.TextSize = 16

-- Il testo NON si scrive dal thread dell'AI: dopo aver chiamato il codice del gioco quel thread perde
-- il permesso di toccare gli oggetti di CoreGui ("lacking capability Plugin"). Lo aggiorna una connessione
-- creata qui, prima di toccare qualsiasi modulo del gioco.
setStatus = function(t)
	statusText = tostring(t)
end
-- aggiornamenti grafici: SOLO da qui (Heartbeat), mai dai thread dell'AI / del replay
local painters = {}
local statusConn = RunService.Heartbeat:Connect(function()
	if status.Text ~= statusText then status.Text = statusText end
	for _, f in ipairs(painters) do f() end
end)

local function paintPlay()
	local t = running and "STOP" or "PLAY"
	if playBtn.Text ~= t then
		playBtn.Text = t
		playBtn.BackgroundColor3 = running and BAD_C or OK_C
	end
end
table.insert(painters, paintPlay)

playBtn.MouseButton1Click:Connect(function()
	running = not running
	paintPlay()
	setStatus(running and "Avviato" or "Fermo")
	if running then lastPlayedSerial = -1 end
end)

local function toggle(label, key, x, y, w)
	local b = mkBtn(body, "", UDim2.fromOffset(w, 26), UDim2.fromOffset(x, y), PANEL)
	local function paint()
		b.Text = label .. (CFG[key] and ": ON" or ": OFF")
		b.BackgroundColor3 = CFG[key] and ACC or PANEL
	end
	b.MouseButton1Click:Connect(function() CFG[key] = not CFG[key] paint() saveState() end)
	paint()
	return b
end
local half = math.floor((main.Size.X.Offset - 24) / 2)
toggle("Muovi", "AUTO_MOVE", 8, 70, half)
toggle("Attacca", "AUTO_ATTACK", 16 + half, 70, half)
toggle("Cattura", "AUTO_CAPTURE", 8, 100, half)
toggle("Skip", "AUTO_SKIP", 16 + half, 100, half)
toggle("Produci", "AUTO_BUILD", 8, 130, half)
toggle("Supporto", "AUTO_SUPPORT", 16 + half, 130, half)
toggle("Segnali", "COMM", 8, 160, half)

local speedLbl = Instance.new("TextLabel", body)
speedLbl.BackgroundTransparency = 1
speedLbl.Size = UDim2.fromOffset(half + 20, 26)
speedLbl.Position = UDim2.fromOffset(8, 190)
speedLbl.Font = Enum.Font.Gotham
speedLbl.TextSize = 12
speedLbl.TextColor3 = Color3.fromRGB(180, 185, 200)
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.Text = "Pausa tra azioni (sec):"
local speedBox = Instance.new("TextBox", body)
speedBox.Size = UDim2.fromOffset(half - 28, 26)
speedBox.Position = UDim2.new(1, -(half - 28) - 8, 0, 190)
speedBox.BackgroundColor3 = PANEL
speedBox.TextColor3 = Color3.new(1, 1, 1)
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 13
speedBox.ClearTextOnFocus = false
speedBox.Text = tostring(CFG.DELAY)
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 6)
speedBox.FocusLost:Connect(function()
	local v = tonumber((speedBox.Text:gsub(",", ".")))
	if v then
		CFG.DELAY = math.clamp(v, 0, 10)
		pcall(function() if writefile then writefile(SPEED_FILE, tostring(CFG.DELAY)) end end)
		saveState()
	end
	speedBox.Text = tostring(CFG.DELAY)
end)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(main.Size.X.Offset, 28) or UDim2.fromOffset(main.Size.X.Offset, FULL_H)
	minBtn.Text = minimized and "+" or "-"
end)

local function destroy()
	alive = false
	running = false
	pcall(function() statusConn:Disconnect() end)
	pcall(function() gui:Destroy() end)
end
closeBtn.MouseButton1Click:Connect(destroy)
genv.AutoTacticsAI = {Destroy = destroy, CFG = CFG}

-- trascinamento (mouse + touch)
do
	local dragging, dragStart, startPos
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end


-- tutto il resto gira protetto: se qualcosa fallisce l'errore compare nel pannello
local function startLogic()

-- ===================== MODULI DEL GIOCO =====================
local Loader
pcall(function() Loader = require(RS:WaitForChild("Loader", 5)) end)

local function getMod(name)
	if Loader and Loader.import then
		local ok, m = pcall(function() return Loader:import("public", name) end)
		if ok and m then return m end
	end
	for _, d in ipairs(RS:GetDescendants()) do
		if d.Name == name and d:IsA("ModuleScript") then
			local ok, r = pcall(require, d)
			if ok and r then
				if type(r) == "table" and r.EXPORT then return r.EXPORT end
				return r
			end
		end
	end
end

local Socket = getMod("Socket")
local Event = getMod("Event")
local Entity = getMod("Entity")
local Pathfinding = getMod("Pathfinding")
local FiringRange = getMod("FiringRange")
local CONFIG = getMod("CONFIG")       -- opzionali (l'AI funziona anche senza, con meno precisione)
local ShopItems = getMod("ShopItems")
local Effect = getMod("Effect")          -- opzionale: marcatore locale dei ping

local missing = {}
for n, m in pairs({Socket = Socket, Event = Event, Entity = Entity, Pathfinding = Pathfinding, FiringRange = FiringRange}) do
	if not m then table.insert(missing, n) end
end
if #missing > 0 then
	warn("[AI] moduli non trovati: " .. table.concat(missing, ", ") .. " (sei in partita?)")
end

-- ===================== UTILITA' =====================
local function safe(f, ...)
	local ok, a, b, c, d = pcall(f, ...)
	if ok then return a, b, c, d end
	return nil
end

local function dist(x1, y1, x2, y2)
	return math.abs(x1 - x2) + math.abs(y1 - y2)
end

-- Stato interno immediato: il client aggiorna getLocation() solo quando l'animazione ha spostato il modello.
-- Dopo un Move confermato dal server si ricorda subito la destinazione (posOverride) e si segna il tile come occupato (claimed).
local posOverride = {}   -- uniqueID -> {x, y}
local claimed = {}       -- "x,y" -> true

local function realLoc(e)
	local x, y = safe(function() return e:getLocation() end)
	return x, y
end

local function loc(e)
	local o = e.uniqueID ~= nil and posOverride[e.uniqueID]
	if o then return o[1], o[2] end
	return realLoc(e)
end

-- attende una condizione (basata su dati, non su animazioni) per al massimo `timeout`
local function ackWait(cond, timeout)
	local t0 = os.clock()
	while alive and running and os.clock() - t0 < timeout do
		local ok, r = pcall(cond)
		if ok and r then return true end
		task.wait()
	end
	local ok, r = pcall(cond)
	return ok and r and true or false
end

-- l'unita' deve aver finito di muoversi / animare prima di ricevere un nuovo ordine (altrimenti il server/client lo scarta)
local function waitReady(unit, timeout)
	return ackWait(function()
		return not unit:actionInQueue() and not unit:get("isMoving")
	end, timeout or 4)
end

-- attende che il modello sia davvero arrivato in (x, y): serve solo per azioni che leggono la posizione reale
local function settleAt(unit, x, y, timeout)
	-- aspetta l'arrivo in (x, y) oppure che l'unita' si fermi (un'imboscata puo' interrompere il movimento prima della meta)
	local t0 = os.clock()
	local idleSince
	local sawBusy = false
	local limit = timeout or CFG.SETTLE_TIMEOUT
	while alive and running and os.clock() - t0 < limit do
		local rx, ry = realLoc(unit)
		if rx == x and ry == y then break end
		local busy = safe(function() return unit:actionInQueue() end) or safe(function() return unit:get("isMoving") end)
		if busy then
			idleSince = nil
			sawBusy = true
		else
			idleSince = idleSince or os.clock()
			-- il server conferma subito, ma l'animazione puo' partire con ritardo (lag): se non l'abbiamo ancora vista
			-- partire diamo piu' tempo prima di considerare l'unita' ferma (altrimenti spara/ordina a meta' movimento e l'ordine si perde)
			local grace = sawBusy and 0.5 or 2.2
			if os.clock() - idleSince > grace then break end
		end
		task.wait()
	end
	local rx, ry = realLoc(unit)
	posOverride[unit.uniqueID] = nil -- da qui vale la posizione reale
	return rx == x and ry == y, rx, ry
end

local function myTeamId()
	local pf = LP:FindFirstChild("playerFolder")
	pf = pf and pf.Value
	local t = pf and pf:FindFirstChild("teamId")
	return t and tostring(t.Value) or nil
end

local function myTix()
	local pf = LP:FindFirstChild("playerFolder")
	pf = pf and pf.Value
	local t = pf and pf:FindFirstChild("tix")
	return t and t.Value or 0
end

local curTeam = nil
local turnSerial = 0
if Socket then
	pcall(function()
		Socket.on("PlayerTurn", function(team)
			curTeam = team ~= nil and tostring(team) or nil
			turnSerial += 1
		end)
	end)
end

-- ===================== COMUNICAZIONE IN GIOCO (CommWheel / ping) =====================
-- Stessi comandi del client del gioco: CommWheel = Socket.emit("CommWheel", indice, x, y) (testo in chat + marcatore sul tile per
-- gli alleati); ping = Socket.emit("HighlightTile", x, y) + marcatore locale (Effect "MarkerHighlight"), con attesa minima
-- CONFIG.highlightDelay. Indici di CONFIG.commWheel: 1 Move here, 2 Attack here, 3 Defend here, 4 Capture this, 5 Need help.
-- Nessuno spam: coda con attesa minima, massimo COMM_MAX segnali per turno, la stessa chiave non si ripete per 3 turni.
local COMM_MOVE, COMM_HELP = 1, 5
local commQueue = {}
local commSeen = {}              -- chiave -> turnSerial dell'ultimo invio
local commTurn, commCount = -1, 0
local commLastWheel, commLastPing = 0, 0

-- Mette in coda un segnale composto da piu' azioni, tutte su una chiave sola (un solo "gettone" per turno):
--   acts = lista di {kind, x, y}: kind "ping" (marcatore 3D sul tile) | "move" (CommWheel "Move here") | "help" (CommWheel "Need help")
-- Ritorna true se messo in coda.
local function signal(key, why, acts)
	if not CFG.COMM or not Socket or type(acts) ~= "table" or #acts == 0 then return false end
	local last = commSeen[key]
	if last and turnSerial - last < 3 then return false end
	if commTurn ~= turnSerial then commTurn, commCount = turnSerial, 0 end
	if commCount >= (CFG.COMM_MAX or 3) then return false end
	local n = 0
	for _, a in ipairs(acts) do
		if a.x and a.y then
			n += 1
			table.insert(commQueue, {kind = a.kind, x = a.x, y = a.y, serial = turnSerial, why = why})
		end
	end
	if n == 0 then return false end
	commCount += 1
	commSeen[key] = turnSerial
	return true
end

-- coda separata per i due canali (ruota CommWheel e ping hanno attese indipendenti): il primo lavoro PRONTO di ogni canale parte
task.spawn(function()
	while alive do
		if running then
			local now = os.clock()
			local gapW = CFG.COMM_GAP or 1.2
			local gapP = math.max(gapW, ((CONFIG and CONFIG.highlightDelay) or 4) + 0.25)
			local doneW, doneP = false, false
			local i = 1
			while i <= #commQueue do
				local job = commQueue[i]
				if turnSerial - job.serial > 2 then
					table.remove(commQueue, i) -- segnale vecchio: non serve piu'
				else
					local isPing = job.kind == "ping"
					if isPing and not doneP and now - commLastPing >= gapP then
						doneP = true
						table.remove(commQueue, i)
						ensureIdentity()
						commLastPing = now
						pcall(Socket.emit, "HighlightTile", job.x, job.y)
						if Effect and Effect.new then pcall(Effect.new, "MarkerHighlight", job.x, job.y) end
						dbg("segnale ping", job.x, job.y, job.why or "")
					elseif not isPing and not doneW and now - commLastWheel >= gapW then
						doneW = true
						table.remove(commQueue, i)
						ensureIdentity()
						commLastWheel = now
						pcall(Socket.emit, "CommWheel", job.kind == "move" and COMM_MOVE or COMM_HELP, job.x, job.y)
						dbg("segnale", job.kind == "move" and "Move here" or "Need help", job.x, job.y, job.why or "")
					else
						i += 1
					end
				end
			end
		end
		task.wait(0.25)
	end
end)

local function isBuilding(e)
	return e.baseStats ~= nil and e.baseStats.class == "Building"
end

local function isEnemyOf(unit, other)
	if other.isDead then return false end
	if safe(function() return other:isNeutral() end) then return false end
	return not safe(function() return unit:isAlliedWith(other) end)
end

local function myUnits()
	local list = {}
	if not Entity or not Entity.entities then return list end
	for _, e in pairs(Entity.entities) do
		if not e.isDead and e.model and e.baseStats and not e.isTransportedBy and safe(function() return e:isLocalPlayer() end) then
			table.insert(list, e)
		end
	end
	table.sort(list, function(a, b) return tostring(a.uniqueID) < tostring(b.uniqueID) end)
	return list
end

local function anyBusy()
	if not Entity or not Entity.entities then return false end
	for _, e in pairs(Entity.entities) do
		if not e.isDead and (safe(function() return e:actionInQueue() end) or safe(function() return e:get("isMoving") end)) then
			return true
		end
	end
	return false
end

local function waitIdle(timeout)
	local t0 = os.clock()
	task.wait(0.15)
	while alive and running and os.clock() - t0 < timeout and anyBusy() do
		task.wait(0.1)
	end
end

local noMove = {}   -- uniqueID -> turno in cui non ha tile raggiungibili (azioni inutili: salto subito)
local function hasActions(u)
	local mv = (safe(function() return u:canMove() end) and CFG.AUTO_MOVE) or false
	local at = (safe(function() return u:canAttack() end) and CFG.AUTO_ATTACK) or false
	if mv and noMove[u.uniqueID] == turnSerial then mv = false end
	return mv, at
end

local function myTurn()
	local mine = myTeamId()
	if curTeam ~= nil and mine ~= nil then return curTeam == mine end
	for _, u in ipairs(myUnits()) do
		local mv, at = hasActions(u)
		if mv or at then return true end
	end
	return false
end

local function hpOf(e)
	return safe(function() return e:get("health") end) or 1
end

local function hpRatio(e)
	return safe(function() return e:getHealthRatio() end) or 1
end

local Grid3d = getMod("Grid3d")
local function terrainAt(x, y)
	if not Grid3d or not x then return nil end
	local t = safe(function() return Grid3d:getAt("terrain", x, y) end)
	return type(t) == "table" and t.terrain or nil
end

-- Copertura di un terreno (0..0.8). Il gioco da' protezione in DUE modi: "defence" (moltiplicatore del danno: foresta, siepi,
-- trincea, montagna...) e "armor" (edifici = Urban 10, Bunker 15, che hanno defence 1 e quindi prima risultavano senza copertura:
-- le unita' a piedi non li cercavano mai). Gli edifici sono anche "isFullCover" (coprono del tutto dalla vista / dal tiro).
local coverCache = {}
local function coverOf(terrainName)
	if not terrainName or not CONFIG or not CONFIG.terrain then return 0 end
	local c = coverCache[terrainName]
	if c then return c end
	local t = CONFIG.terrain[terrainName]
	c = 0
	if t then
		local def = tonumber(t.defence)
		if def then c = math.clamp(1 - def, 0, 0.8) end -- defence = moltiplicatore danno ricevuto: piu' basso = piu' copertura
		local armor = tonumber(t.armor) or 0
		if armor > 0 then c = math.max(c, math.min(0.3 + armor * 0.025, 0.7)) end
		if t.isFullCover then c = math.max(c, 0.55) end
	end
	coverCache[terrainName] = c
	return c
end

-- ===================== PROFILI UNITA' (dalle statistiche, non dai nomi) =====================
local profiles = setmetatable({}, {__mode = "k"})

local function forWeapons(stats, fn)
	pcall(function()
		stats:loopArmament(function(w, idx) fn(w, idx or w.id) end)
	end)
end

local function unitValue(stats)
	local v = safe(function() return stats:getTixPrice() end) or 0
	if v <= 0 then v = 40 end
	return v
end

local function profile(stats)
	local p = profiles[stats]
	if p then return p end
	p = {offense = {}, support = {}, builds = {}, transform = nil, maxRange = 0, atgmIds = {},
		radioWeapon = false, noTurret = false, aa = false}
	forWeapons(stats, function(w, id)
		local ab = type(w.ability) == "table" and w.ability[1] or nil
		if ab == "build" then
			table.insert(p.builds, {w = w, id = id})
		elseif ab == "transform" then
			p.transform = {w = w, id = id}
		elseif ab then
			-- altre abilita': ignorate
		elseif w.damageType == "healing" then
			table.insert(p.support, {w = w, id = id})
		elseif w.damageType ~= "ability" then
			table.insert(p.offense, {w = w, id = id})
			local r = type(w.range) == "table" and w.range or {}
			p.maxRange = math.max(p.maxRange, tonumber(r[2]) or 1)
			local rmin = math.max(tonumber(r[1]) or 1, 1)
			p.minRange = p.minRange and math.min(p.minRange, rmin) or rmin
			if r[3] then p.radioWeapon = true end
			if w.fireOnMove == false then p.noTurret = true end
			if safe(function() return w.targets:canTargetGrid("air") end) then p.aa = true end
		end
	end)
	p.minRange = p.minRange or 1
	-- Cumbersome ("Can not fire and move at same turn using its primary weapon"): l'arma primaria ha fireOnMove == false.
	-- Se prima ti muovi non puoi usarla (cooldown), se prima spari il server blocca il movimento.
	do
		local w1 = safe(function() return stats:getWeapon(1) end)
		p.cumbersome = #p.offense > 0 and ((w1 ~= nil and w1.fireOnMove == false) or (w1 == nil and p.noTurret)) or false
	end
	p.spotter = ((stats.radio and tonumber(stats.radio.limit)) or 0) > 0
	p.ambusher = stats.ambush ~= nil and stats.ambush.weaponId ~= nil
	for _, o in ipairs(p.offense) do
		local armoredAmbush = false
		if p.ambusher and stats.ambush.weaponId == o.id then
			local classes = safe(function() return stats.ambush.filter:getClasses() end)
			for _, cl in ipairs(type(classes) == "table" and classes or {}) do
				if cl == "armored" then armoredAmbush = true end
			end
		end
		if ((tonumber(o.w.armorPiercing) or 0) >= 15 and (tonumber(o.w.ammo) or 99) <= 4) or armoredAmbush then
			p.atgmIds[o.id] = true
			p.atgm = true
		end
		if armoredAmbush then p.atgmAmbush = true end
	end
	for _, o in ipairs(p.offense) do
		if not p.atgmIds[o.id] then p.secondary = true end
	end
	p.capturer = safe(function() return stats:hasCapturePerk() end) and true or false
	p.supplier = false
	p.supplyAir = false
	p.medic = false
	for _, s in ipairs(p.support) do
		if s.w.resupply then
			p.supplier = true
			if safe(function() return s.w.targets:canTargetGrid("air") end) then p.supplyAir = true end -- aereo rifornitore: rifornisce in volo
		else p.medic = true end
	end
	p.transport = stats.transport ~= nil and (tonumber(stats.transport.capacity) or 0) > 0
	p.value = unitValue(stats)
	p.isAir = safe(function() return stats:isAir() end) and true or false
	p.armored = (CONFIG and CONFIG.unit and safe(function() return CONFIG.unit:isClassGroup("armored", stats.class) end)) and true or false
	p.mobility = (stats.mobility and tonumber(stats.mobility[2])) or 0
	p.heli = stats.class == "Helicopter" or stats.class == "HelicopterLanded"
	p.seaplane = stats.class == "Seaplane" or stats.class == "SeaplaneLanded"
	p.landedForm = stats.class == "HelicopterLanded" or stats.class == "SeaplaneLanded"
	profiles[stats] = p
	return p
end

-- danno effettivo (HP) di un'arma contro delle statistiche, tutti gli attacchi inclusi; 0 se non puo' colpirle
local dmgCache = setmetatable({}, {__mode = "k"})
local function effDmg(w, tstats)
	local c = dmgCache[w]
	if not c then c = setmetatable({}, {__mode = "k"}) dmgCache[w] = c end
	local v = c[tstats]
	if v then return v end
	v = 0
	if safe(function() return w:canTarget(tstats) end) then
		local lo, hi = safe(function() return w:getDamage(tstats) end)
		if lo then
			if not hi or hi == math.huge then hi = lo end
			local avg = (lo + hi) / 2
			local base = safe(function() return w:getBaseDamage(tstats, avg) end) or avg
			v = base * (tonumber(w.numAttacks) or 1)
		end
	end
	c[tstats] = v
	return v
end

local function bestDmgVs(pr, tstats)
	local best = 0
	for _, o in ipairs(pr.offense) do
		local d = effDmg(o.w, tstats)
		if d > best then best = d end
	end
	return best
end

-- ATTENZIONE: isMissingFuel() SENZA argomento e' vero solo a serbatoio VUOTO (fuel == 0); con true e' vero appena manca carburante.
-- I rifornitori non vedevano mai un elicottero / aereo "in bisogno" finche' non era a secco (cioe' gia' fermo / caduto).
local function lowFuelOf(u)
	local st = u.baseStats
	local f = st and tonumber(st.fuel) or 0
	if f <= 0 then return false end
	local cur = safe(function() return u:get("fuel") end) or f
	return cur / f <= CFG.SUPPLY_FUEL
end

-- urgenza di un rifornimento (0 = niente da fare). Elicotteri A TERRA: sempre la priorita' (bastano munizioni / carburante / vita
-- non al massimo). Tutte le altre unita': solo se la vita e' bassa, a corto di munizioni (un'arma a zero) o praticamente a secco:
-- niente giri a vuoto dietro a chi ha bisogno di quasi niente.
-- Trasporto fuori uso: mobility kill (status 2 = guasto) oppure serbatoio vuoto (fuel == 0). Non puo' piu' spostare nessuno:
-- i passeggeri scendono e nessuno ci sale finche' non viene rifornito / riparato (le condizioni sono rivalutate a ogni turno).
local function carrierDown(c)
	local st = safe(function() return c:get("status") end) or 0
	if st == 2 then return true end
	local f = c.baseStats and tonumber(c.baseStats.fuel) or 0
	return f > 0 and safe(function() return c:isMissingFuel() end) == true
end
-- non utilizzabile ora per salirci: fuori uso, oppure bloccato / soppresso (status ~= 0)
local function carrierUnusable(c)
	if carrierDown(c) then return true end
	return (safe(function() return c:get("status") end) or 0) ~= 0
end

local function supplyNeed(u, noHp)
	local st = u.baseStats
	if not st then return 0 end
	local hr = noHp and 1 or hpRatio(u)
	if profile(st).landedForm then
		local n = 0
		if safe(function() return u:isMissingAmmo(true) end) then n += 2 end
		if safe(function() return u:isMissingFuel(true) end) then n += 2 end
		if hr < 1 then n += (1 - hr) * 2 end
		return n > 0 and (n + 4) or 0
	end
	local n = 0
	if hr < CFG.SUPPLY_HP then n += 1 + (1 - hr) * 2 end
	if safe(function() return u:isMissingAmmo() end) then n += 3 end
	if lowFuelOf(u) then n += 3 end
	if n > 0 and profile(st).transport and safe(function() return u:isMissingFuel() end) then n += 2 end -- trasporto a secco: serve per riprendere il servizio
	return n
end

-- il rifornitore / medico puo' servire questa unita'? (il Supply dei camion colpisce solo bersagli a terra: un elicottero in volo
-- deve atterrare accanto al camion; l'aereo rifornitore invece rifornisce in volo; gli aerei non si possono rifornire da un camion)
local function supportCanReach(pr, target)
	local tst = target.baseStats
	if not tst then return false end
	local tpr = profile(tst)
	for _, s in ipairs(pr.support) do
		if (tpr.heli or tpr.seaplane) and s.w.resupply then return true end
		if safe(function() return s.w:canTarget(tst) end) then return true end
	end
	return false
end

-- ===================== CONTESTO DI TURNO (calcolato una sola volta) =====================
local T = nil
local mem = {}          -- memoria nemici: id -> {x, y, stats, seen}
local turnCount = 0

-- Colpi dalla nebbia: il gioco segnala ogni attacco (anche degli imboscatori); chi spara viene memorizzato con la sua posizione
-- REALE (con flag shooter) anche se oggi non e' visibile, cosi' l'IA sa da dove arriva il fuoco e risponde.
local function onEnemyShot(...)
	if not alive then return end
	local mine = myUnits()
	local ref = mine and mine[1]
	if not ref then return end
	for i = 1, select("#", ...) do
		local a = select(i, ...)
		if type(a) == "table" and a.baseStats and a.uniqueID and not a.isDead and not isBuilding(a) and isEnemyOf(ref, a) then
			local x, y = realLoc(a)
			if x then
				local prev = mem[a.uniqueID]
				local enemyTurn = curTeam ~= nil and myTeamId() ~= nil and curTeam ~= tostring(myTeamId())
				local visNow = safe(function() return a:isRevealed() end) == true
				dbg("colpo da", a.baseStats.displayName or a.baseStats.name or a.uniqueID, "a", x, y,
					"visibile:", tostring(visNow), "colpi:", ((prev and prev.shooter) and (prev.hits or 1) or 0) + 1)
				if visNow then
					-- GIA' IN VISTA: non e' un colpo dalla nebbia. Ricordo solo la posizione (memoria normale), mai "alla cieca"
					mem[a.uniqueID] = {x = x, y = y, stats = a.baseStats, id = a.uniqueID, seen = turnCount + (enemyTurn and 1 or 0)}
				else
					mem[a.uniqueID] = {
						x = x, y = y, stats = a.baseStats, id = a.uniqueID, shooter = true,
						seen = turnCount + (enemyTurn and 1 or 0),
						hits = ((prev and prev.shooter) and (prev.hits or 1) or 0) + 1,
					}
				end
			end
		end
	end
end
if Event and Event.on then
	pcall(function() Event.on("client_unit_attacked", onEnemyShot) end)
end
local lastEngageTurn = 0
local visited = {}      -- uniqueID -> ultime posizioni (evita il ping-pong)

-- Il punto di sparo non vale piu' (tile in vista e vuoto: il nemico e' andato via dopo aver sparato; oppure un colpo a vuoto):
-- niente piu' tiro alla cieca ne' ricerca prioritaria su quel tile. Resta solo come normale memoria "fantasma" che sbiadisce.
local function dropShooter(g, why)
	if not g then return end
	local id = g.id
	if id ~= nil then
		local m = mem[id]
		if m then m.shooter = false m.hits = nil end
		if T then
			T.sos[id] = nil
			T.blindShots[id] = 99
		end
	end
	g.shooter = false
	g.hits = nil
	if T then
		for i = #T.shooters, 1, -1 do
			if T.shooters[i] == g or T.shooters[i].id == id then table.remove(T.shooters, i) end
		end
	end
	dbg("punto di sparo scartato", id, why or "")
end
local verifyShooters -- definita dopo tilesFrom (serve FiringRange)

local function blastRadius(w)
	local r = tonumber(w.splash) or 0
	if type(w.gas) == "table" then r = math.max(r, tonumber(w.gas.splash) or 0) end
	if r <= 0 and (w.damageType == "incendiary" or w.gas ~= nil) then r = 1 end
	return r
end

local function addThreat(ctx, rec, ghostAge)
	local st = rec.stats
	local pr = profile(st)
	local factor = 1
	local status = 0
	if rec.e then
		status = safe(function() return rec.e:get("status") end) or 0
		if status ~= 0 then factor = 0.15 end          -- bloccato / guasto: quasi innocuo
	else
		factor = math.max(0.25, 0.8 - 0.1 * (ghostAge or 0))  -- fantasma: minaccia che sbiadisce
		if rec.shooter then factor = math.max(factor, (ghostAge or 0) <= 1 and 0.95 or 0.6) end -- ha appena sparato: posizione certa
	end
	local ambushOn = false
	if pr.ambusher then
		if rec.e then
			local off = rec.e.mainPart and rec.e.mainPart:FindFirstChild("ambushOff")
			ambushOn = not (off and off.Value == true) and status == 0
		else
			ambushOn = true
		end
	end
	local ws = {}
	for _, o in ipairs(pr.offense) do
		local w = o.w
		local usable, cd0 = true, true
		if rec.e then
			local rw = safe(function() return rec.e:getWeapon(o.id) end)
			if rw then
				usable = (tonumber(rw.ammo) or 1) > 0 and (tonumber(rw.cooldown) or 0) <= 1
				cd0 = (tonumber(rw.cooldown) or 0) == 0
			end
		end
		if usable then
			local r = type(w.range) == "table" and (tonumber(w.range[2]) or 1) or 1
			local mobile = pr.mobility > 0 and w.fireOnMove ~= false
			local isAmb = ambushOn and st.ambush.weaponId == o.id and cd0
			local blastR = blastRadius(w)
			table.insert(ws, {
				w = w, r = r, reach = r + (mobile and pr.mobility or 0), ambushNow = isAmb,
				atgm = pr.atgmIds[o.id] == true, splash = blastR,
				blast = blastR > 0 or w.damageType == "explosive" or w.damageType == "incendiary" or w.gas ~= nil,
				rmin = type(w.range) == "table" and math.max(tonumber(w.range[1]) or 1, 1) or 1,
				radio = type(w.range) == "table" and w.range[3] ~= nil,
			})
			if isAmb then ctx.hasAmbush = true end
		end
	end
	local atgmR = 0
	if pr.atgmAmbush then
		for _, tw in ipairs(ws) do
			if tw.atgm and tw.r > atgmR then atgmR = tw.r end
		end
	end
	table.insert(ctx.threats, {x = rec.x, y = rec.y, factor = factor, weapons = ws, stats = st, id = rec.id, atgmR = atgmR})
end

-- in bunker / trincea / fortificazione (o trasportato da una fortificazione): tiene la posizione di default
-- il blocco di posizione dura solo finche' c'e' azione: se da piu' turni non si combatte, tutti avanzano
local function holdReleased(isFort)
	local stall = turnCount - lastEngageTurn - 1
	return stall >= (isFort and 4 or 2)
end

local function isFortified(unit)
	local st = unit.baseStats
	if not st then return false end
	if st.class == "Fortification" then return true end
	-- solo fanteria / trainati si trincerano: i veicoli non restano "bloccati" sul terreno
	if st.class ~= "Infantry" and st.class ~= "Towed" then return false end
	if safe(function() return unit:get("Entrenched") end) then return true end
	if unit.isTransportedBy then
		local c = safe(function() return Entity:get(unit.isTransportedBy) end)
		return c ~= nil and c.baseStats ~= nil and c.baseStats.class == "Fortification"
	end
	local x, y = loc(unit)
	local t = x and terrainAt(x, y)
	return t == "Bunker" or t == "Trench"
end

-- gruppo di un'unita' (nemica o in vendita) per la composizione del campo: aria / corazzato / fanteria (+ trainati) /
-- fortificazione / veicolo leggero
local function foeGroup(st, pr)
	if pr.isAir then return "air" end
	if pr.armored then return "armor" end
	local c = st.class
	if c == "Infantry" or c == "Towed" then return "foot" end
	if c == "Fortification" then return "fort" end
	return "vehicle"
end

local pathCostFwd -- costo reale a piedi (definita dopo walkField)
local function beginTurn()
	turnCount += 1
	posOverride = {}
	claimed = {}
	local ctx = {
		units = myUnits(), visible = {}, ghosts = {}, threats = {}, expCache = {}, pointsThreat = {}, fowCache = {}, landSpot = {},
		reserved = {}, focus = {}, sos = {}, rescue = {}, defend = {}, moved = {},
		allyBuildings = {}, captureGoals = {}, spotters = {}, suppliers = {}, medics = {},
		needSupply = {}, wounded = {}, shooters = {}, allySpotters = 0, allySpotterUnits = {}, allySuppliers = {}, allSpotters = {}, yieldFrom = {}, blindShots = {}, hasAmbush = false,
		role = {}, stranded = {}, hasCarrier = false, routes = {}, fields = {}, access = {}, ride = {}, boarded = {}, unloaded = {}, aggr = false, routeTime = 0, epoch = 0, keyPoints = {}, needy = {}, fogWait = {}, homeX = nil, homeY = nil,
		comp = {ap = 0, aa = 0, air = 0, radio = 0, total = 0, foot = 0, armor = 0, vehicle = 0, fort = 0, arty = 0, long = 0, support = 0, covered = 0},
		foeList = {}, armorRef = nil,
		maxValue = 1, baitValue = 0, armorSample = nil,
	}
	ctx.allies, ctx.lanes, ctx.splash, ctx.friends, ctx.hazard = {}, {}, {}, {}, {}
	T = ctx
	local any = ctx.units[1]
	if not any then return ctx end

	-- valori / campione di corazza
	local values = {}
	-- spotter radio di ALTRI giocatori alleati: coprono gia' l'artiglieria (non serve produrne altri)
	for _, e in pairs(Entity.entities) do
		if not e.isDead and e.baseStats and not isBuilding(e) and not e.isTransportedBy and e ~= any
			and not safe(function() return e:isLocalPlayer() end) and safe(function() return any:isAlliedWith(e) end)
			and profile(e.baseStats).spotter then
			ctx.allySpotters += 1
			table.insert(ctx.allySpotterUnits, e)
		end
		if not e.isDead and e.baseStats and not isBuilding(e) and not e.isTransportedBy and e ~= any
			and not safe(function() return e:isLocalPlayer() end) and safe(function() return any:isAlliedWith(e) end) then
			local ex, ey = loc(e)
			if ex then table.insert(ctx.allies, {e = e, x = ex, y = ey, pr = profile(e.baseStats)}) end
		end
		if not e.isDead and e.baseStats and not isBuilding(e) and not e.isTransportedBy and e ~= any
			and not safe(function() return e:isLocalPlayer() end) and safe(function() return any:isAlliedWith(e) end)
			and profile(e.baseStats).supplier then
			table.insert(ctx.allySuppliers, e) -- rifornitori di alleati NON miei: posso rifornirmi da loro
		end
	end
	for _, u in ipairs(ctx.units) do
		local pr = profile(u.baseStats)
		table.insert(values, pr.value)
		if pr.value > ctx.maxValue then ctx.maxValue = pr.value end
		if pr.armored and (not ctx.armorSample or (u.baseStats.armor or 0) > (ctx.armorSample.armor or 0)) then
			ctx.armorSample = u.baseStats
		end
	end
	table.sort(values, function(a, b) return a > b end)
	local top, n = 0, math.min(3, #values)
	for i = 1, n do top += values[i] end
	ctx.baitValue = n > 0 and (top / n) * 0.5 or 0

	-- nemici visibili + memoria ultima posizione
	local seen = {}
	for _, e in pairs(Entity.entities) do
		if not e.isDead and e.baseStats and not isBuilding(e) and isEnemyOf(any, e) then
			if safe(function() return e:isRevealed() end) and not e.isTransportedBy then
				local x, y = loc(e)
				if x then
					seen[e.uniqueID] = true
					local prev = mem[e.uniqueID]
					if prev and prev.shooter and turnCount - prev.seen <= 1 then
						-- ha appena sparato dalla nebbia ed ora e' visibile: bersaglio prioritario
						ctx.sos[e.uniqueID] = math.max(ctx.sos[e.uniqueID] or 0, 14 + math.min(prev.hits or 1, 3) * 2)
					end
					mem[e.uniqueID] = {x = x, y = y, stats = e.baseStats, seen = turnCount, id = e.uniqueID}
					table.insert(ctx.visible, {e = e, x = x, y = y, stats = e.baseStats, id = e.uniqueID})
				end
			end
		end
	end
	for id, m in pairs(mem) do
		if not seen[id] then
			local ent = Entity:get(id)
			if not ent or turnCount - m.seen > (m.shooter and 10 or 8) then
				mem[id] = nil
			else
				local searched = false
				for _, u in ipairs(ctx.units) do
					local ux, uy = loc(u)
					if ux and dist(ux, uy, m.x, m.y) <= 1 then searched = true break end
				end
				if searched then
					mem[id] = nil -- ci siamo arrivati e non c'e' piu'
				else
					local g = {x = m.x, y = m.y, stats = m.stats, id = id, age = turnCount - m.seen, shooter = m.shooter, hits = m.hits}
					table.insert(ctx.ghosts, g)
					-- chi ha SPARATO dalla nebbia di recente: meta di risposta e bersaglio prioritario quando verra' rivelato
					if m.shooter and g.age <= 1 then
						table.insert(ctx.shooters, g)
						ctx.sos[id] = math.max(ctx.sos[id] or 0, 12 + math.min((m.hits or 1), 3) * 2)
					end
				end
			end
		end
	end

	for _, rec in ipairs(ctx.visible) do addThreat(ctx, rec) end
	for _, g in ipairs(ctx.ghosts) do addThreat(ctx, g, g.age) end

	-- COMPOSIZIONE NEMICA per TIPO (nemici visibili peso 1 + ricordati di recente peso 0.6). Non dipende dalle mie unita' corazzate:
	-- il riferimento di corazza e' la mia unita' piu' corazzata, altrimenti il corazzato nemico piu' robusto che ho visto.
	-- Serve alla produzione (cosa serve davvero in campo) e al rischio (AT / contraerea).
	do
		local comp = ctx.comp
		local byStats = {}
		local function addFoe(st, w, rec)
			local f = byStats[st]
			if not f then
				local fp = profile(st)
				f = {st = st, pr = fp, w = 0, group = foeGroup(st, fp)}
				byStats[st] = f
				table.insert(ctx.foeList, f)
			end
			f.w += w
			if rec and rec.e then
				-- bersaglio visibile: in copertura / trincerato (serve all'artiglieria con spotter)
				local covered = isFortified(rec.e) or coverOf(terrainAt(rec.x, rec.y)) >= 0.4
				if covered and f.group ~= "air" then comp.covered += w end
			end
		end
		for _, rec in ipairs(ctx.visible) do addFoe(rec.stats, 1, rec) end
		for _, g in ipairs(ctx.ghosts) do
			if (g.age or 0) <= 4 then addFoe(g.stats, 0.6) end
		end
		ctx.armorRef = ctx.armorSample
		if not ctx.armorRef then
			for _, f in ipairs(ctx.foeList) do
				if f.pr.armored and f.st.health and (not ctx.armorRef or (f.st.armor or 0) > (ctx.armorRef.armor or 0)) then ctx.armorRef = f.st end
			end
		end
		for _, f in ipairs(ctx.foeList) do
			local w, fp = f.w, f.pr
			comp.total += w
			comp[f.group] = (comp[f.group] or 0) + w
			if fp.aa then comp.aa += w end
			if fp.isAir then comp.air += w end
			if fp.spotter then comp.radio += w end
			if fp.radioWeapon then comp.arty += w end
			if fp.supplier or fp.medic then comp.support += w end
			if fp.maxRange >= 5 and not fp.isAir and not fp.radioWeapon then comp.long += w end
			if ctx.armorRef and ctx.armorRef.health and #fp.offense > 0 then
				if bestDmgVs(fp, ctx.armorRef) / ctx.armorRef.health >= 0.25 then comp.ap += w end
			end
		end
	end

	-- edifici (punti di cattura) + unita' neutrali catturabili
	for _, e in pairs(Entity.entities) do
		if not e.isDead and e.baseStats then
			if isBuilding(e) then
				local x, y = loc(e)
				if x then
					if safe(function() return any:isAlliedWith(e) end) then
						table.insert(ctx.allyBuildings, {e = e, x = x, y = y})
						if e.classData and e.classData.canBeCaptured then
							table.insert(ctx.keyPoints, {e = e, x = x, y = y})
						end
					elseif (e.classData and e.classData.canBeCaptured) or safe(function() return e:isNeutral() end) then
						table.insert(ctx.captureGoals, {e = e, x = x, y = y})
					end
				end
			elseif not e.isTransportedBy and safe(function() return e:isNeutral() end) then
				-- unita' neutrale (mezzo abbandonato...): catturabile da chi ha il perk
				local x, y = loc(e)
				if x then table.insert(ctx.captureGoals, {e = e, x = x, y = y, neutralUnit = true}) end
			end
		end
	end

	-- ruoli di supporto, feriti, bisogno di rifornimento, radio
	for _, u in ipairs(ctx.units) do
		local pr = profile(u.baseStats)
		if pr.spotter and (safe(function() return u:get("radio") end) or 0) > 0 then table.insert(ctx.spotters, u) end
		if pr.supplier then table.insert(ctx.suppliers, u) end
		if pr.medic then table.insert(ctx.medics, u) end
		if hpRatio(u) < 0.6 then table.insert(ctx.wounded, u) end
		local lowStuff = safe(function() return u:isMissingAmmo() end) or lowFuelOf(u)
		if lowStuff then
			table.insert(ctx.needSupply, u)
		end
		if supplyNeed(u) > 0 then
			table.insert(ctx.needy, u)
		end
	end

	-- spotter radio: prima i miei, poi quelli degli alleati (con radio attiva)
	for _, u in ipairs(ctx.spotters) do table.insert(ctx.allSpotters, u) end
	for _, e in ipairs(ctx.allySpotterUnits) do
		if (safe(function() return e:get("radio") end) or 0) > 0 then table.insert(ctx.allSpotters, e) end
	end

	for _, u in ipairs(ctx.units) do
		if profile(u.baseStats).transport then ctx.hasCarrier = true break end
	end

	-- unita' immobili / bloccate (artiglieria trainata ecc.): un trasporto vuoto puo' andare a prenderle
	for _, u in ipairs(ctx.units) do
		local pr = profile(u.baseStats)
		local cls = u.baseStats.class
		if not pr.transport and not pr.heli and cls ~= "Building" and cls ~= "Fortification"
			and (pr.mobility <= 0 or cls == "Towed" or ((#pr.offense > 0 or pr.capturer) and pr.mobility <= 8)) then
			table.insert(ctx.stranded, u)
		end
	end

	for _, g in ipairs(ctx.captureGoals) do
		local best
		for _, a in ipairs(ctx.allies) do
			if a.pr.capturer and a.pr.mobility > 0 and #a.pr.offense > 0 then
				local d = dist(a.x, a.y, g.x, g.y)
				local turns = d <= 1 and 0 or math.ceil(d / math.max(a.pr.mobility, 1))
				if not best or turns < best then best = turns end
			end
		end
		g.allyTurns = best
	end
	for _, a in ipairs(ctx.allies) do
		local ap = a.pr
		if #ap.offense > 0 and not ap.isAir and ap.maxRange >= 2 and #ctx.lanes + #ctx.splash < 10 then
			local tgt, td
			for _, v in ipairs(ctx.visible) do
				local d = dist(a.x, a.y, v.x, v.y)
				if d >= 2 and d <= ap.maxRange + 1 and (not td or d < td) then tgt, td = v, d end
			end
			if tgt then
				local sp, bw = 0, nil
				if ap.radioWeapon then
					for _, o in ipairs(ap.offense) do
						local br = blastRadius(o.w)
						if br > sp then sp, bw = br, o.w end
					end
				end
				if sp > 0 then
					table.insert(ctx.splash, {x = tgt.x, y = tgt.y, r = sp, w = bw})
				elseif not ap.radioWeapon then
					table.insert(ctx.lanes, {sx = a.x, sy = a.y, ex = tgt.x, ey = tgt.y})
				end
			end
		end
	end
	for _, u in ipairs(ctx.units) do
		local up = profile(u.baseStats)
		local ux, uy = loc(u)
		if ux and #up.offense > 0 and up.mobility > 0 and not up.isAir then table.insert(ctx.friends, {e = u, x = ux, y = uy}) end
	end
	for _, a in ipairs(ctx.allies) do
		if #a.pr.offense > 0 and a.pr.mobility > 0 and not a.pr.isAir then table.insert(ctx.friends, {e = a.e, x = a.x, y = a.y}) end
	end

	local hz = ctx.hazard
	local zones = 0
	local radioK = ctx.comp.radio > 0 and 1 or 0.5
	local function addZone(cx, cy, reach, rmin, entry)
		for dx = -reach, reach do
			local rem = reach - math.abs(dx)
			for dy = -rem, rem do
				if math.abs(dx) + math.abs(dy) >= rmin then
					local k = (cx + dx) .. "," .. (cy + dy)
					local c = hz[k]
					if not c then
						c = {list = {}, r = 0, f = 0}
						hz[k] = c
					end
					table.insert(c.list, entry)
					if entry.r > c.r then c.r = entry.r end
					c.f += entry.f
				end
			end
		end
	end
	for _, th in ipairs(ctx.threats) do
		for _, tw in ipairs(th.weapons) do
			if tw.blast and tw.reach <= 16 and zones < 40 then
				zones += 1
				addZone(th.x, th.y, tw.reach, tw.rmin, {w = tw.w, f = th.factor * (tw.radio and radioK or 1), r = tw.splash})
			end
		end
		if th.atgmR > 0 then
			th.scouted = false
			for _, f in ipairs(ctx.friends) do
				local fp = f.e.baseStats and profile(f.e.baseStats)
				if fp and not fp.armored and dist(f.x, f.y, th.x, th.y) <= 6 then
					th.scouted = true
					break
				end
			end
		end
	end
	for _, sp in ipairs(ctx.splash) do
		if sp.w then addZone(sp.x, sp.y, sp.r + 1, 0, {w = sp.w, f = 1, r = sp.r}) end
	end

	-- riserva un solo catturatore per edificio (turni di arrivo minori), gli altri si disperdono.
	-- Solo unita' armate (le non combattenti ignorano i punti, salvo NONCOMBAT_CAPTURE). Chi e' gia' adiacente ha priorita'
	-- (con il blocco post-movimento deve catturare PRIMA di muoversi: turni = 0).
	local pairsList = {}
	for _, g in ipairs(ctx.captureGoals) do
		for _, u in ipairs(ctx.units) do
			local pr = profile(u.baseStats)
			if pr.capturer and pr.mobility > 0 and (#pr.offense > 0 or CFG.NONCOMBAT_CAPTURE) then
				local ux, uy = loc(u)
				if ux then
					local d = dist(ux, uy, g.x, g.y)
					-- costo del percorso reale (dislivelli, fiumi, terreno pesante) al posto della linea d'aria
					local dd = d
					if d > 1 and pathCostFwd and #ctx.units * #ctx.captureGoals <= 80 then
						local okP, pd = pcall(pathCostFwd, u, pr, g, ux, uy)
						if okP and pd then dd = math.max(pd, 1) end
					end
					local turns = d <= 1 and 0 or math.ceil(dd / math.max(pr.mobility, 1))
					if not (g.allyTurns and g.allyTurns <= turns) then
						table.insert(pairsList, {u = u, g = g, turns = turns + dd * 0.01})
					end
				end
			end
		end
	end
	table.sort(pairsList, function(a, b) return a.turns < b.turns end)
	local usedU, usedG = {}, {}
	for _, p in ipairs(pairsList) do
		if not usedU[p.u] and not usedG[p.g] then
			usedU[p.u], usedG[p.g] = true, true
			ctx.reserved[p.u.uniqueID] = p.g
		end
	end

	-- soccorso veicoli bloccati / morale basso
	local mc = CONFIG and CONFIG.unit and CONFIG.unit.morale
	for _, v in ipairs(ctx.units) do
		local pr = profile(v.baseStats)
		if pr.armored and v.classData and v.classData.hasMorale then
			local st = safe(function() return v:get("status") end) or 0
			local mo = safe(function() return v:get("morale") end) or 100
			local low = mc and mo <= ((tonumber(mc.retreat) or 30) + 8)
			if st == 1 or st == 3 or low then
				local vx, vy = loc(v)
				for _, rec in ipairs(ctx.visible) do
					local rp = profile(rec.stats)
					local threatens = false
					for _, o in ipairs(rp.offense) do
						local reach = (type(o.w.range) == "table" and tonumber(o.w.range[2]) or 1) + (o.w.fireOnMove ~= false and rp.mobility or 0)
						if vx and dist(vx, vy, rec.x, rec.y) <= reach and effDmg(o.w, v.baseStats) > 0 then threatens = true break end
					end
					if threatens then
						ctx.sos[rec.id] = math.max(ctx.sos[rec.id] or 0, 25 + (rp.armored and 10 or 0))
						-- soccorritori: chi fa piu' danno contro quella minaccia, i piu' vicini
						local cands = {}
						for _, u in ipairs(ctx.units) do
							local up = profile(u.baseStats)
							if u ~= v and #up.offense > 0 and not ctx.rescue[u.uniqueID] then
								local ux, uy = loc(u)
								if ux then
									local ratio = bestDmgVs(up, rec.stats) / math.max(rec.stats.health or 1, 1)
									table.insert(cands, {u = u, d = dist(ux, uy, rec.x, rec.y), ok = ratio >= 0.12})
								end
							end
						end
						table.sort(cands, function(a, b)
							if a.ok ~= b.ok then return a.ok end
							return a.d < b.d
						end)
						for i = 1, math.min(2, #cands) do ctx.rescue[cands[i].u.uniqueID] = rec end
					end
				end
			end
		end
	end

	-- difesa punti di cattura alleati: i 1-3 piu' vicini rispondono al catturatore nemico
	for _, b in ipairs(ctx.allyBuildings) do
		for _, rec in ipairs(ctx.visible) do
			local rp = profile(rec.stats)
			if rp.capturer then
				local d = dist(rec.x, rec.y, b.x, b.y)
				if d <= math.max(rp.mobility, 1) * 2 + 1 then
					ctx.sos[rec.id] = math.max(ctx.sos[rec.id] or 0, d <= 1 and 35 or 18)
					table.insert(ctx.pointsThreat, {x = b.x, y = b.y}) -- punto alleato sotto cattura: i nuovi arrivi vanno a difenderlo
					local cands = {}
					for _, u in ipairs(ctx.units) do
						local up = profile(u.baseStats)
						local ux, uy = loc(u)
						if ux and #up.offense > 0 and not ctx.rescue[u.uniqueID] and not ctx.defend[u.uniqueID] then
							table.insert(cands, {u = u, d = dist(ux, uy, rec.x, rec.y)})
						end
					end
					table.sort(cands, function(a, c) return a.d < c.d end)
					for i = 1, math.min(3, #cands) do ctx.defend[cands[i].u.uniqueID] = rec end
				end
			end
		end
	end

	-- centro della mia base (per esplorare quando non c'e' nessuna meta)
	do
		local sx, sy, n = 0, 0, 0
		local list = #ctx.allyBuildings > 0 and ctx.allyBuildings or nil
		if list then
			for _, b in ipairs(list) do sx += b.x sy += b.y n += 1 end
		else
			for _, u in ipairs(ctx.units) do local x, y = loc(u) if x then sx += x sy += y n += 1 end end
		end
		if n > 0 then ctx.homeX, ctx.homeY = sx / n, sy / n end
	end

	-- ruoli di squadra: GUARNIGIONE (tiene i punti chiave / resta in bunker e trincea) vs SPINTA (attacca e cattura)
	local combat = {}
	for _, u in ipairs(ctx.units) do
		local pr = profile(u.baseStats)
		if #pr.offense > 0 and not pr.heli and not pr.transport and not pr.isAir then table.insert(combat, u) end
	end
	local maxGar = (#combat >= 3 and not holdReleased(false)) and math.max(1, math.floor(#combat * CFG.GARRISON_RATIO + 0.5)) or 0
	local nGar = 0
	for _, u in ipairs(combat) do
		if not holdReleased(true) and isFortified(u) then
			local ux, uy = loc(u)
			if ux then
				ctx.role[u.uniqueID] = {kind = "hold", x = ux, y = uy, r = 0, fort = true}
				nGar += 1
			end
		end
	end
	for _, kp in ipairs(ctx.keyPoints) do
		if nGar >= maxGar then break end
		local covered = false
		for _, u in ipairs(combat) do
			local r = ctx.role[u.uniqueID]
			if r and dist(r.x, r.y, kp.x, kp.y) <= 3 then covered = true break end
		end
		if not covered then
			local best, bs
			for _, u in ipairs(combat) do
				local pr = profile(u.baseStats)
				local ux, uy = loc(u)
				if ux and not ctx.role[u.uniqueID] and not ctx.reserved[u.uniqueID] and not ctx.rescue[u.uniqueID]
					and not ctx.defend[u.uniqueID] and pr.mobility > 0
					and (u.baseStats.class == "Infantry" or u.baseStats.class == "Towed") then -- i veicoli non fanno la guarnigione
					local d = dist(ux, uy, kp.x, kp.y)
					-- chi sta gia' vicino e chi e' "difensivo" (ambush / senza torretta / artiglieria) tiene meglio il punto
					local s = d - ((pr.ambusher or pr.noTurret or pr.radioWeapon) and 4 or 0) - (pr.capturer and -3 or 0)
					if d <= 12 and (not bs or s < bs) then best, bs = u, s end
				end
			end
			if best then
				ctx.role[best.uniqueID] = {kind = "hold", x = kp.x, y = kp.y, r = 2}
				nGar += 1
			end
		end
	end

	-- chi ha sparato dalla nebbia: se il suo tile e' ormai in vista e vuoto non e' piu' un bersaglio "alla cieca"
	if verifyShooters then
		local okV, errV = pcall(verifyShooters)
		if not okV then dbg("errore verifyShooters", tostring(errV)) end
	end

	return ctx
end

-- ===================== RISCHIO (gittata nemica + ambush) =====================
local function isBait(unit)
	return T.hasAmbush and profile(unit.baseStats).value <= T.baitValue
end

local ambushCache = setmetatable({}, {__mode = "k"})
local function ambushHits(st, tst)
	local f = st.ambush and st.ambush.filter
	if not f then return true end
	local c = ambushCache[st]
	if not c then
		c = setmetatable({}, {__mode = "k"})
		ambushCache[st] = c
	end
	local v = c[tst]
	if v ~= nil then return v end
	v = true
	local classes = safe(function() return f:getClasses() end)
	if type(classes) == "table" and #classes > 0 then
		v = false
		for _, cl in ipairs(classes) do
			if cl == "all" or cl == tst.class or (CONFIG and CONFIG.unit and safe(function() return CONFIG.unit:isClassGroup(cl, tst.class) end)) then
				v = true
				break
			end
		end
	end
	c[tst] = v
	return v
end

local function exposure(unit, x, y)
	local st = unit.baseStats
	local key = x .. "," .. y
	local c = T.expCache[st]
	if not c then c = {} T.expCache[st] = c end
	local hit = c[key]
	if hit then return hit[1], hit[2] end
	local imm, later = 0, 0
	for _, th in ipairs(T.threats) do
		local d = dist(x, y, th.x, th.y)
		local bestNow, bestLater = 0, 0
		for _, tw in ipairs(th.weapons) do
			if d <= tw.reach then
				local dm = effDmg(tw.w, st)
				local triggers = tw.ambushNow and ambushHits(th.stats, st)
				if tw.atgm and not triggers and not profile(st).armored then dm *= 0.25 end
				if dm > bestLater then bestLater = dm end
				if triggers and d <= tw.r and dm > bestNow then bestNow = dm end
			end
		end
		imm += bestNow * th.factor
		later += bestLater * th.factor
	end
	c[key] = {imm, later}
	return imm, later
end

-- penalita' di rischio in "punti" e frazione di vita attesa persa
-- IMBOSCATE NELLA NEBBIA: foreste, siepi, montagne, edifici e bunker bloccano la vista (blockFOW + isHideable): dentro puo' esserci un
-- nemico che non vedo (un RPG da imboscata colpisce i mezzi corazzati). Un tile con diversi terreni "ciechi" vicini e non ancora
-- esplorati (nessuna mia unita' adiacente) e' sospetto: i mezzi di valore lo evitano / lo passano dopo la fanteria (che fa da
-- esca e da ricognitore), le unita' economiche meno. Piu' forte se si e' gia' visto un imboscatore.
local function hiddenCount(x, y, air)
	local key = x .. "," .. y .. (air and "a" or "")
	local c = T.fowCache[key]
	if c ~= nil then return c end
	local n = 0
	if CONFIG and CONFIG.terrain then
		for dx = -2, 2 do
			local rem = 2 - math.abs(dx)
			for dy = -rem, rem do
				if dx ~= 0 or dy ~= 0 then
					local tn = terrainAt(x + dx, y + dy)
					local td = tn and CONFIG.terrain[tn]
					if td and ((air and td.blockAirFOW) or (not air and td.blockFOW and td.isHideable)) then
						local seenBy = false
						for _, u in ipairs(T.units) do
							local ux, uy = loc(u)
							if ux and dist(ux, uy, x + dx, y + dy) <= 1 then seenBy = true break end
						end
						if not seenBy then n += 1 end
					end
				end
			end
		end
	end
	T.fowCache[key] = n
	return n
end

local function hiddenPenalty(unit, pr, x, y)
	if #pr.offense == 0 and not pr.armored and not pr.isAir then return 0 end
	local n = hiddenCount(x, y, pr.isAir)
	if n == 0 then return 0 end
	local vw
	if pr.armored or unit.baseStats.class == "Vehicle" then vw = 1
	elseif pr.value / T.maxValue >= 0.5 then vw = 0.7
	else vw = 0.25 end
	local contact = (#T.visible + #T.ghosts) > 0
	return math.min(n, 6) * 1.3 * vw * (T.hasAmbush and 1.6 or 1) * (contact and 1 or 0.6)
end

local function riskPenalty(unit, pr, x, y)
	local imm, later = exposure(unit, x, y)
	local hp = math.max(hpOf(unit), 1)
	local bait = isBait(unit)
	local frac = (imm * (bait and 0.25 or 1) + later * 0.6) / hp
	local w = 0.4 + 1.2 * (pr.value / T.maxValue)
	if #pr.offense == 0 then w *= 1.8 end                      -- ambulanze / rifornitori: lontano dal fuoco
	if pr.armored and T.comp.ap >= 2 then w *= 1.4 end          -- carri dietro la fanteria se tanti AT
	if (pr.isAir or pr.heli) and T.comp.aa >= 1 then w *= 1.8 end -- aerei / elicotteri lontano dalla contraerea (AA halftrack / tank / SPAAG / SAM)
	local pen = math.min(frac, 2) * 32 * w
	if frac >= 1 and not bait then pen += 20 end
	pen += hiddenPenalty(unit, pr, x, y)
	local zone = 0
	for _, th in ipairs(T.threats) do
		if (th.atgmR or 0) > 0 and dist(x, y, th.x, th.y) <= th.atgmR + 1 and ambushHits(th.stats, unit.baseStats) then
			zone += th.factor * (th.scouted and 1 or 1.5)
		end
	end
	if zone > 0 and not bait then pen += math.min(zone, 2) * 10 * (0.5 + pr.value / T.maxValue) end
	if T.aggr then pen *= 0.25 end
	return pen, frac
end

local function splashPenalty(unit, pr, x, y, neighbors, exempt, carry)
	local h = T.hazard[x .. "," .. y]
	if not h then return 0 end
	local st = unit.baseStats
	local hp = math.max(hpOf(unit), 1)
	local frac = 0
	for _, e in ipairs(h.list) do
		local dm = effDmg(e.w, st)
		if dm > 0 then frac += dm * e.f * 0.5 / hp end
	end
	local pen = math.min(frac, 1.5) * 20 * (0.6 + pr.value / T.maxValue) * (1 + 0.4 * (carry or 0))
	if neighbors and not exempt and h.r > 0 then
		local crowd = 0
		for _, f in ipairs(neighbors) do
			if dist(x, y, f.x, f.y) <= h.r and T.hazard[f.x .. "," .. f.y] then crowd += 1 end
		end
		pen += math.min(crowd, 3) * 3 * math.min(h.f, 1.5)
	end
	if T.aggr then pen *= 0.25 end
	return pen
end

-- ===================== ARMI / BERSAGLI =====================
local function usableOffense(unit, pr, afterMove)
	local list = {}
	for _, o in ipairs(pr.offense) do
		if not (afterMove and o.w.fireOnMove == false) then
			if safe(function() return unit:weaponCanBeUsed(o.id) end) then
				table.insert(list, o)
			end
		end
	end
	return list
end

local function targetValue(t)
	local tp = profile(t.baseStats)
	local v = tp.value / T.maxValue
	if tp.supplier or tp.medic or tp.spotter or tp.radioWeapon then v += 0.35 end -- fragili e di alto valore
	return math.min(v, 1.6)
end

-- punteggio di un attacco: danno atteso, uccisione, fuoco concentrato, stato (pin/mobility kill), minacce
local function collateral(unit, o, t, ax, ay)
	local r = blastRadius(o.w)
	if r <= 0 then return 0, false end
	local tx, ty = loc(t)
	if not tx then return 0, false end
	local sum, saves = 0, false
	local function hit(f, fx, fy)
		local d = dist(fx, fy, tx, ty)
		if hpRatio(f) < 0.35 and d <= 3 then saves = true end
		if d <= r then
			local st = f.baseStats
			local hp = math.max(hpOf(f), 1)
			local dm = effDmg(o.w, st) * (1 - 0.25 * d / r)
			sum += math.min(dm / hp, 1.5) * (0.5 + profile(st).value / T.maxValue)
		end
	end
	for _, u in ipairs(T.units) do
		if u ~= unit and not u.isDead and not u.isTransportedBy then
			local fx, fy = loc(u)
			if fx then hit(u, fx, fy) end
		end
	end
	for _, a in ipairs(T.allies) do
		if not a.e.isDead then hit(a.e, a.x, a.y) end
	end
	if ax and dist(ax, ay, tx, ty) <= r then hit(unit, ax, ay) end
	return sum, saves
end

local function scoreAttack(unit, pr, o, t, est, ax, ay)
	local hp = hpOf(t)
	local already = T.focus[t.uniqueID] or 0
	local remaining = hp - already
	if remaining <= 0 then return nil end               -- gia' "morto" con il fuoco previsto: non sprecare colpi
	local kill = est >= remaining
	local frac = math.min(est, remaining) / math.max(t.baseStats.health or 1, 1)
	local val = targetValue(t)
	local s = frac * 40 * (0.6 + val)
	if kill then s += 35 + val * 10 end
	if not kill and already > 0 and est + already >= hp then s += 10 end -- completa un focus iniziato
	s += T.sos[t.uniqueID] or 0
	local tp = profile(t.baseStats)
	-- colpi radio (artiglieria): +10 contro bersagli fermi / trincerati, artiglieria e spotter nemici, o nemici raggruppati
	if o.w.range and o.w.range[3] then
		local tx, ty = loc(t)
		local clustered = 0
		if tx then
			for _, v in ipairs(T.visible) do
				if v.id ~= t.uniqueID and dist(tx, ty, v.x, v.y) <= 2 then clustered += 1 end
			end
		end
		if tp.mobility <= 0 or tp.radioWeapon or tp.spotter or clustered >= 2 or isFortified(t) then s += 10 end
	end
	if pr.armored == false and tp.armored and est / math.max(t.baseStats.health or 1, 1) >= 0.25 then s += 8 end -- anti-carro su carri
	-- minaccia ad alto AP verso le nostre unita' corazzate: elimina/blocca per prima
	if T.armorSample and bestDmgVs(tp, T.armorSample) / math.max(T.armorSample.health or 1, 1) >= 0.25 then s += 8 end
	if safe(function() return o.w:willMobilityKill(t, est, false, unit) end) then s += 8 end
	if safe(function() return o.w:willPinDown(t, est, unit, false) end) then s += 6 end
	-- munizioni scarse: niente colpi deboli
	local ammo = safe(function() return unit:getWeapon(o.id).ammo end)
	if ammo and ammo < 6 and not kill and frac < 0.35 then s -= 8 end
	-- PENETRAZIONE / DANNO SPRECATO: un'arma leggera contro un bersaglio corazzato rimbalza (danno < 8% della vita): meglio un altro
	-- bersaglio; un colpo molto oltre la vita residua di un bersaglio economico spreca un'unita' di valore (e le munizioni)
	local hpMaxT = math.max(t.baseStats.health or 1, 1)
	if tp.armored and est / hpMaxT < 0.08 then s -= 14 end
	if kill and est > remaining * 2.2 and val < 0.3 and pr.value / T.maxValue > 0.6 then s -= math.min(8, (est / remaining - 2.2) * 3) end
	if pr.atgmIds[o.id] then
		local tc = t.baseStats.class
		if tc == "Infantry" or tc == "Towed" then
			if not kill and pr.secondary then return nil end
			s -= kill and 6 or 25
		elseif tp.armored or tc == "Vehicle" or tc == "Fortification" or tc == "Train" then
			s += 8
		end
	end
	if tp.atgmAmbush then
		s += 14
		if not pr.armored then s += 8 end
		if pr.radioWeapon then s += 6 end
		local aw = safe(function() return t:getWeapon(t.baseStats.ambush.weaponId) end)
		local weak = (safe(function() return t:get("status") end) or 0) ~= 0
			or safe(function() return t:get("isMoving") end) == true
			or (aw ~= nil and (tonumber(aw.ammo) or 1) <= 0)
		if weak then s += 10 end
		if pr.armored and not kill then s -= 6 end
	end
	local col, saves = collateral(unit, o, t, ax, ay)
	if col > 0 then
		if (kill and val >= 0.6) or saves then s -= col * 8
		elseif col >= 0.6 then return nil
		else s -= col * 45 end
	end
	return s, kill
end

local function targetsFrom(unit, o, x, y, radioId)
	-- firma del gioco: FiringRange(unit, weapon, x, y, {PreferRadio = id})
	local opts = radioId and {PreferRadio = radioId} or nil
	local _, _, targets = safe(FiringRange, unit, o.w, x, y, opts)
	return type(targets) == "table" and targets or {}
end

-- tile colpibili da (x,y) (anche quelli fuori dalla visuale: "isBlind"), come la griglia di tiro del client
local function tilesFrom(unit, o, x, y)
	local tiles = safe(FiringRange, unit, o.w, x, y, nil)
	return type(tiles) == "table" and tiles or {}
end

-- controllo a inizio turno: per ogni punto di sparo ricordato guarda (con le mie unita' vicine armate a tiro diretto, max 3) se il
-- tile e' a tiro ma IN VISTA (non isBlind): se lo e' e nessun nemico vi e' visibile, il nemico e' andato via -> punto scartato
verifyShooters = function()
	if not CFG.BLIND_FIRE or not T or #T.shooters == 0 then return end
	local drop = {}
	for _, g in ipairs(T.shooters) do
		local near = {}
		for _, u in ipairs(T.units) do
			local up = profile(u.baseStats)
			local ux, uy = loc(u)
			if ux and #up.offense > 0 and not up.radioWeapon and not up.isAir and not up.heli then
				local d = dist(ux, uy, g.x, g.y)
				if d <= 14 then table.insert(near, {u = u, up = up, ux = ux, uy = uy, d = d}) end
			end
		end
		table.sort(near, function(a, b) return a.d < b.d end)
		local checked = 0
		for _, c in ipairs(near) do
			if checked >= 3 or drop[g] then break end
			for _, o in ipairs(c.up.offense) do
				local r = type(o.w.range) == "table" and o.w.range or {}
				local rmin, rmax = math.max(tonumber(r[1]) or 1, 1), tonumber(r[2]) or 1
				if not r[3] and c.d >= rmin and c.d <= rmax then
					checked += 1
					for _, tl in ipairs(tilesFrom(c.u, o, c.ux, c.uy)) do
						if tl.x == g.x and tl.y == g.y then
							if tl.isBlind ~= true then drop[g] = true end
							break
						end
					end
					break
				end
			end
		end
	end
	for g in pairs(drop) do dropShooter(g, "tile in vista e vuoto (controllo di inizio turno)") end
end

-- miglior attacco da (x,y) -> {o, target, score, est, kill, radio}
local function bestAttackFrom(unit, pr, x, y, afterMove)
	local weapons = usableOffense(unit, pr, afterMove)
	local cands = {}
	for _, o in ipairs(weapons) do
		local lists = {{nil, targetsFrom(unit, o, x, y)}}
		if o.w.range and o.w.range[3] and #lists[1][2] == 0 then
			for i = 1, math.min(4, #T.allSpotters) do
				local sp = T.allSpotters[i]
				if sp ~= unit then lists[#lists + 1] = {sp.uniqueID, targetsFrom(unit, o, x, y, sp.uniqueID)} end
			end
		end
		for _, L in ipairs(lists) do
			for _, t in ipairs(L[2]) do
				if isEnemyOf(unit, t) and not isBuilding(t) and not t.isTransportedBy
					and safe(function() return t:isRevealed() end)
					and safe(function() return unit:weaponCanTarget(t, o.w) end) ~= false then
					local est = safe(function() return o.w:roughDamageEstimate(unit, t) end) or effDmg(o.w, t.baseStats)
					local s, kill = scoreAttack(unit, pr, o, t, est, x, y)
					if s then
						table.insert(cands, {o = o, target = t, score = s, est = est, kill = kill, radio = L[1]})
					end
				end
			end
		end
	end
	-- FUOCO DI RISPOSTA dalla nebbia: ULTIMA SCELTA. Il tiro alla cieca sul tile di chi ha appena sparato vale SOLO se
	--  1) da (x, y) non c'e' nessun bersaglio visibile a tiro (#cands == 0): un nemico chiaramente visibile ha sempre la precedenza;
	--  2) non c'e' nessun nemico visibile vicino (lo si raggiunge / lo si colpisce, non si spara a un tile vuoto);
	--  3) il tile e' ancora FUORI VISTA (isBlind): se e' in vista e vuoto, il nemico e' andato via dopo aver sparato -> il punto
	--     di sparo viene scartato (T.shooters / sos / ricerca prioritaria).
	-- Al massimo 2 colpi per sparatore a turno; un colpo a vuoto lo scarta subito (doAttack).
	if CFG.BLIND_FIRE and #cands == 0 and T.shooters and #T.shooters > 0 then
		local nearVis = false
		for _, v in ipairs(T.visible) do
			if dist(x, y, v.x, v.y) <= math.max(pr.maxRange, 1) + 1 then nearVis = true break end
		end
		if not nearVis then
			local stale = {}
			for _, g in ipairs(T.shooters) do
				local gp = profile(g.stats)
				if not gp.isAir and (T.blindShots[g.id] or 0) < 2 then
					local ent = Entity:get(g.id)
					if ent and not ent.isDead then
						local d = dist(x, y, g.x, g.y)
						for _, o in ipairs(weapons) do
							local r = type(o.w.range) == "table" and o.w.range or {}
							local rmin, rmax = math.max(tonumber(r[1]) or 1, 1), tonumber(r[2]) or 1
							if not r[3] and d >= rmin and d <= rmax and effDmg(o.w, g.stats) > 0 and o.w.targets and o.w.targets[1] ~= "air" then
								local tileInfo
								for _, tl in ipairs(tilesFrom(unit, o, x, y)) do
									if tl.x == g.x and tl.y == g.y then tileInfo = tl break end
								end
								if tileInfo and tileInfo.isBlind ~= true then
									stale[g] = true -- tile a tiro e in vista, ma nessun nemico visibile: se n'e' andato
								elseif tileInfo then
									local est = effDmg(o.w, g.stats) * 0.6 -- non si vede: stima prudente
									local hpMax = math.max(g.stats.health or 1, 1)
									local v = math.min(gp.value / T.maxValue, 1.6)
									local sc = math.min(est, hpMax) / hpMax * 40 * (0.6 + v) + 10 + (T.sos[g.id] or 0) * 0.5
									table.insert(cands, {o = o, target = ent, score = sc, est = est, kill = false, radio = nil,
										tile = {x = g.x, y = g.y}, blind = g.id})
								end
							end
						end
					end
				end
			end
			for g in pairs(stale) do dropShooter(g, "tile in vista e vuoto") end
		end
	end
	if #cands == 0 then return nil end
	table.sort(cands, function(a, b) return a.score > b.score end)
	local best = cands[1]
	-- se un'arma meno preziosa (munizioni abbondanti) uccide comunque, usa quella e conserva gli ATGM/colpi pesanti
	if best.kill then
		for i = 2, #cands do
			local c = cands[i]
			if c.kill and c.target == best.target and c.o ~= best.o then
				local a1 = safe(function() return unit:getWeapon(best.o.id).ammo end) or 99
				local a2 = safe(function() return unit:getWeapon(c.o.id).ammo end) or 99
				if a2 > a1 and a1 <= 3 then best = c break end
			end
		end
	end
	return best
end

-- cura / rifornimento da (x,y)
-- esiste una fonte di rifornimento FISSA (HQ / deposito / edificio con arma di rifornimento)?
local function hasFixedSupply()
	for _, b in ipairs(T.allyBuildings) do
		if not b.e.isDead and b.e.baseStats and profile(b.e.baseStats).supplier then return true end
	end
	return false
end

local function bestSupportFrom(unit, pr, x, y)
	local best
	-- un camion mobile non va dietro ad altri camion (ci pensano HQ / depositi); HQ, depositi e ambulanze servono chiunque
	local mobileSrc = pr.mobility > 0 and not isBuilding(unit) and hasFixedSupply()
	for _, s in ipairs(pr.support) do
		if safe(function() return unit:weaponCanBeUsed(s.id) end) then
			for _, t in ipairs(targetsFrom(unit, s, x, y)) do
				local tprof = t.baseStats and profile(t.baseStats)
				if t ~= unit and not t.isDead and safe(function() return t:isAlliedWith(unit) end)
					and not (s.w.resupply and mobileSrc and tprof and tprof.supplier and tprof.mobility > 0) then
					local need = 0
					local hpW = (s.w.resupply and safe(function() return s.w.targets:canTargetGrid("air") end)) and 0.1 or 1
					if s.w.resupply then
						if tprof and tprof.landedForm then
							local rest = 0
							if not safe(function() return t:isFullyHealed() end) then need += (1 - hpRatio(t)) * 50 * hpW end
							if safe(function() return t:isMissingAmmo(true) end) then rest += 30 end
							if safe(function() return t:isMissingFuel(true) end) then rest += 30 end
							need += rest
							if rest > 0 or (hpW == 1 and need > 0) then need += 25 end
						else
							local hr = hpRatio(t)
							if hr < CFG.SUPPLY_HP then need += (1 - hr) * 50 * hpW end
							if safe(function() return t:isMissingAmmo() end) then need += 22 end
							if lowFuelOf(t) then need += 22 end
						end
					elseif not safe(function() return t:isFullyHealed() end) then
						need += (1 - hpRatio(t)) * 50 -- medico: cura chiunque sia ferito
					end
					if need > 5 and (not best or need > best.score) then
						best = {o = s, target = t, score = need}
					end
				end
			end
		end
	end
	return best
end

-- ===================== OBIETTIVI =====================
local function nearestOf(list, x, y)
	local best, bd
	for _, g in ipairs(list) do
		local d = dist(x, y, g.x, g.y)
		if not bd or d < bd then best, bd = g, d end
	end
	return best, bd
end

-- rifornitori: unita' di supporto E edifici alleati (HQ / depositi) con arma di rifornimento
local function supplyPoints(except)
	local list = {}
	local epr = except and except.baseStats and profile(except.baseStats)
	local needAir = epr and epr.isAir and not epr.heli and not epr.seaplane -- aerei: solo rifornitori che colpiscono bersagli aerei
	local fixedOnly = epr and epr.supplier and hasFixedSupply() -- un rifornitore (camion) vuoto va a una fonte FISSA, non da un altro camion
	for _, s in ipairs(T.suppliers) do
		-- un rifornitore a sua volta vuoto non puo' rifornire nessuno
		if s ~= except and not s.isDead and not safe(function() return s:isMissingAmmo() end)
			and not (fixedOnly and profile(s.baseStats).mobility > 0)
			and (not needAir or profile(s.baseStats).supplyAir) then
			local x, y = loc(s)
			if x then table.insert(list, {x = x, y = y}) end
		end
	end
	for _, b in ipairs(T.allyBuildings) do
		if not b.e.isDead and b.e.baseStats and profile(b.e.baseStats).supplier and (not needAir or profile(b.e.baseStats).supplyAir) then
			table.insert(list, {x = b.x, y = b.y})
		end
	end
	-- rifornitori di giocatori alleati (non miei) con scorte: ci si puo' rifornire anche da loro (evidenziati in ciano)
	for _, s in ipairs(T.allySuppliers or {}) do
		if not s.isDead and not safe(function() return s:isMissingAmmo() end)
			and not (fixedOnly and profile(s.baseStats).mobility > 0)
			and (not needAir or profile(s.baseStats).supplyAir) then
			local x, y = loc(s)
			if x then table.insert(list, {x = x, y = y, e = s, ally = true}) end
		end
	end
	return list
end

-- zona tranquilla: nessun nemico visibile, ricordato di recente o che abbia appena sparato entro `r` tile
local function areaQuiet(x, y, r)
	for _, v in ipairs(T.visible) do
		if dist(x, y, v.x, v.y) <= r then return false end
	end
	for _, g in ipairs(T.ghosts) do
		if g.age <= 3 and dist(x, y, g.x, g.y) <= r then return false end
	end
	return true
end

local function nearestEnemyDist(x, y)
	local best
	for _, r in ipairs(T.visible) do
		local d = dist(x, y, r.x, r.y)
		if not best or d < best then best = d end
	end
	return best
end

-- ---- percorso a piedi con LIVELLI e RAMPE ----
-- Le mappe hanno piani a quote diverse collegati solo da rampe (Map.canEnterTerrain: unit:canEnter3DTerrain) e terreni che
-- certe unita' non possono attraversare (unit:canAccessTerrainAt). Una distanza in linea d'aria porta l'unita' sul bordo
-- del dislivello, dove resta bloccata. Qui si calcola, UNA volta per tipo di unita' e per meta, un campo di distanze
-- (ricerca a onda che parte dai tile da cui la meta e' in gittata e risale verso l'unita'): il valore di un tile e'
-- il numero di passi reali (rampe comprese) per arrivare a tiro. Le unita' scelgono i tile che lo riducono.
local ADJ4 = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
local function tileKey(x, y) return (x + 512) * 2048 + (y + 512) end

local FIELD_LIMIT = 220   -- costo massimo esplorato dal campo (punti movimento): oltre, si usa la distanza semplice
local FIELD_MAX_POPS = 14000

local function walkField(unit, pr, goal, ux, uy)
	if not CFG.SMART_PATH or pr.isAir or pr.heli or not Grid3d or not goal then return nil end
	local st = unit.baseStats
	if not st or not ux then return nil end
	local cache = T.fields[st]
	if not cache then cache = {} T.fields[st] = cache end
	local key = goal.x .. "," .. goal.y .. ":" .. tostring(goal.desired)
	local hit = cache[key]
	if hit ~= nil then return hit or nil end
	if T.routeTime > CFG.ROUTE_BUDGET then return nil end -- troppo tempo speso in questo turno: usa la distanza semplice
	local t0 = os.clock()
	local acc = T.access[st]
	if not acc then acc = {} T.access[st] = acc end
	-- costo di ENTRARE nel tile (movimento reale: foresta 3, siepe 10, strada 1...) oppure false se il terreno e' vietato.
	-- canAccessTerrainAt ritorna il costo (numero) o nil
	local function costAt(x, y)
		local k = tileKey(x, y)
		local v = acc[k]
		if v == nil then
			local tile = safe(function() return Grid3d:getAt("terrain", x, y) end)
			if type(tile) ~= "table" then
				v = false
			else
				local cost = safe(function() return unit:canAccessTerrainAt(x, y) end)
				v = (type(cost) == "number" and cost > 0) and cost or (cost ~= nil and cost ~= false and 1 or false)
			end
			acc[k] = v
		end
		return v
	end

	-- coda a priorita' (heap binario) per la ricerca di Dijkstra
	local heap, hn = {}, 0
	local function push(d, x, y)
		hn += 1
		local i = hn
		heap[i] = {d, x, y}
		while i > 1 do
			local par = i // 2
			if heap[par][1] <= heap[i][1] then break end
			heap[par], heap[i] = heap[i], heap[par]
			i = par
		end
	end
	local function pop()
		local top = heap[1]
		heap[1] = heap[hn]
		heap[hn] = nil
		hn -= 1
		local i = 1
		while true do
			local l, r, m = i * 2, i * 2 + 1, i
			if l <= hn and heap[l][1] < heap[m][1] then m = l end
			if r <= hn and heap[r][1] < heap[m][1] then m = r end
			if m == i then break end
			heap[m], heap[i] = heap[i], heap[m]
			i = m
		end
		return top
	end

	local field = {}
	local r = math.max(goal.desired or 1, 1)
	local seeds = 0
	for dx = -r, r do
		local rem = r - math.abs(dx)
		for dy = -rem, rem do
			local x, y = goal.x + dx, goal.y + dy
			if costAt(x, y) then
				field[tileKey(x, y)] = 0
				push(0, x, y)
				seeds += 1
			end
		end
	end
	if seeds == 0 then cache[key] = false return nil end -- nessun tile di partenza valido: niente campo (si usa la distanza semplice)

	local exhausted = true
	local okRun = pcall(function()
		local pops = 0
		while hn > 0 do
			local cur = pop()
			local cd, cx, cy = cur[1], cur[2], cur[3]
			if cd <= field[tileKey(cx, cy)] then
				pops += 1
				if cd >= FIELD_LIMIT or pops > FIELD_MAX_POPS then
					exhausted = false
				else
					local stepCost = costAt(cx, cy) or 1 -- muoversi (n -> c) costa il terreno del tile in cui si entra (c)
					for _, o in ipairs(ADJ4) do
						local nx, ny = cx + o[1], cy + o[2]
						if costAt(nx, ny) then
							local nk = tileKey(nx, ny)
							local nd = cd + stepCost
							local old = field[nk]
							if old == nil or nd < old then
								-- il gioco controlla la direzione dell'ingresso (rampe a senso unico per quota)
								if safe(function() return unit:canEnter3DTerrain(nx, ny, cx, cy) end) ~= false then
									field[nk] = nd
									push(nd, nx, ny)
								end
							end
						end
					end
				end
			end
		end
	end)
	T.routeTime += os.clock() - t0
	if not okRun then cache[key] = false return nil end
	local rec = {d = field, exhausted = exhausted}
	cache[key] = rec
	return rec
end

-- passi reali per arrivare a tiro dalla meta (0 = gia' a tiro); nil = tile non raggiunto
local function fieldSteps(fld, x, y)
	return fld and fld.d[tileKey(x, y)] or nil
end

pathCostFwd = function(u, pr, g, ux, uy)
	local fld = walkField(u, pr, {x = g.x, y = g.y, desired = 1}, ux, uy)
	return fld and fieldSteps(fld, ux, uy) or nil
end

-- false solo se si e' SICURI che a piedi non si arriva mai (isole, muri, dislivelli senza rampa)
local function reachableGoal(unit, pr, goal, ux, uy)
	local fld = walkField(unit, pr, goal, ux, uy)
	if not fld then return true end
	if fld.d[tileKey(ux, uy)] ~= nil then return true end
	return not fld.exhausted
end

-- punto di rifornimento piu' vicino (rifornitore con scorte, HQ, deposito): {x, y}, distanza
local function suppliersNear(unit)
	local ux, uy = loc(unit)
	if not ux then return nil end
	return nearestOf(supplyPoints(unit), ux, uy)
end

local function needsRefill(unit, pr)
	local st = unit.baseStats
	local lowHp = hpRatio(unit) < 0.4
	local noAmmo = false
	if #pr.offense > 0 then
		noAmmo = true
		for _, o in ipairs(pr.offense) do
			local rw = safe(function() return unit:getWeapon(o.id) end)
			if rw and (tonumber(rw.ammo) or 0) > 0 then noAmmo = false break end
		end
	end
	local lowFuel = false
	if (st.fuel or 0) > 0 then
		local fuel = safe(function() return unit:get("fuel") end) or st.fuel
		local sup, d = suppliersNear(unit)
		local mob, moves = pr.mobility, st.movesPerTurn or 1
		if pr.landedForm then
			local ts = safe(function() return unit:getTransformStats() end)
			if type(ts) == "table" then
				mob = profile(ts).mobility
				moves = ts.movesPerTurn or moves
			end
		end
		local step = math.max(mob * moves, 1)
		local need = 1
		if sup then need = math.ceil(d / step) end
		local turns = safe(function() return st:fuelTurns(fuel) end) or fuel
		local burns = (unit.classData and unit.classData.canDieAfterNofuel) or pr.heli or pr.isAir
		local margin = burns and 2 or 1
		if burns and T.comp.aa >= 1 then margin += 1 end
		if sup and burns then need = math.ceil(d * 1.25 / step) end
		local topped = not safe(function() return unit:isMissingFuel(true) end)
		lowFuel = not topped and turns <= need + margin
	end
	return lowHp or noAmmo or lowFuel
end

local function desiredRange(pr, rec)
	local r = 1
	for _, o in ipairs(pr.offense) do
		if effDmg(o.w, rec.stats) > 0 then
			local mx = type(o.w.range) == "table" and (tonumber(o.w.range[2]) or 1) or 1
			if mx > r then r = mx end
		end
	end
	return r
end

-- sceglie il nemico visibile piu' utile da raggiungere: vicino, colpibile, prioritario E raggiungibile a piedi
-- (un nemico su un altro piano senza rampa vicina, o oltre un fiume, non e' una meta: l'unita' resterebbe sul bordo)
local function enemyGoalFor(unit, pr, ux, uy)
	local list = {}
	for _, rec in ipairs(T.visible) do
		local dmg = bestDmgVs(pr, rec.stats)
		if dmg > 0 or #pr.offense == 0 then
			local ratio = dmg / math.max(rec.stats.health or 1, 1)
			local d = dist(ux, uy, rec.x, rec.y)
			local base = 100 + (T.sos[rec.id] or 0) + math.min(ratio, 1.5) * 20
			table.insert(list, {rec = rec, base = base, d = d, s = base - d * 3})
		end
	end
	table.sort(list, function(a, b) return a.s > b.s end)
	-- fra i primi candidati (per distanza in linea d'aria) sceglie quello con il PERCORSO REALE piu' corto: un nemico vicino
	-- ma dietro un dislivello / fiume / bosco fitto costa piu' di uno un po' piu' lontano ma raggiungibile (niente giri lunghi)
	local best, bs
	for i = 1, math.min(#list, 4) do
		local it = list[i]
		local g = {x = it.rec.x, y = it.rec.y, desired = desiredRange(pr, it.rec)}
		local cost = it.d
		local fld = walkField(unit, pr, g, ux, uy)
		if fld then
			local steps = fieldSteps(fld, ux, uy)
			if steps then cost = g.desired + steps
			elseif fld.exhausted then cost = it.d + 60   -- a piedi non ci si arriva (il taxi se ne occupa)
			else cost = it.d + 20 end                    -- oltre il limite di ricerca: lontano
		end
		local sc = it.base - cost * 3
		if not bs or sc > bs then best, bs = it.rec, sc end
	end
	return best or (list[1] and list[1].rec)
end

-- ha bisogno di tornare a rifornirsi: una qualunque arma (anche quella di rifornimento dei camion) a 0 munizioni,
-- o poche munizioni residue sull'arma principale. Usa le funzioni del gioco (isMissingAmmo) invece di indovinare.
local function outOfAmmo(unit, pr)
	local st = unit.baseStats
	if not st or st.class == "Building" or st.class == "Fortification" then return false end
	if safe(function() return unit:isMissingAmmo() end) then return true end -- qualche arma a 0
	-- poche munizioni (< 25% del massimo) sulle armi principali
	local low = false
	pcall(function()
		st:loopArmament(function(w, id)
			local max = tonumber(w.ammo) or 0
			if max > 0 and max < 999 then
				local cur = unit:weaponProperty(w.id or id, "ammo")
				if cur and cur / max < 0.25 then low = true return "stop" end
			end
		end)
	end)
	return low
end

local slowTripOf -- definita dopo goalFor (taxi: la meta e' troppo lontana a piedi)
local heliCanCarry -- definita con gli elicotteri: l'elicottero puo' trasportare questa classe di unita'?
local heliLandSpot -- definita dopo getNodes: tile valido (e sicuro) dove un elicottero puo' posarsi vicino a una meta

-- ritorna goal = {x, y, desired, kind}
local function goalFor(unit, pr, ux, uy)
	-- aerei / elicotteri / unita' che volano a rischio di precipitare (poco carburante): priorita' assoluta al rifornimento
	-- (unita' rifornitrice con scorte, HQ o deposito piu' vicino)
	if (pr.heli or pr.isAir) and CFG.AUTO_SUPPORT and needsRefill(unit, pr) then
		local sup = suppliersNear(unit)
		if sup then
			-- elicottero in volo: punta a un tile VALIDO per posarsi accanto al rifornitore (non al rifornitore stesso)
			if (pr.heli or pr.seaplane) and not pr.landedForm and heliLandSpot then
				local key = tostring(unit.uniqueID) .. ":" .. tostring(ux) .. "," .. tostring(uy)
				local sp = T.landSpot[key]
				if sp == nil then
					sp = false
					-- il rifornitore piu' vicino che ha accanto un tile valido (terreno ammesso, libero, sicuro)
					local sups = supplyPoints(unit)
					table.sort(sups, function(a, b) return dist(ux, uy, a.x, a.y) < dist(ux, uy, b.x, b.y) end)
					for i = 1, math.min(#sups, 4) do
						local c = heliLandSpot(unit, pr, sups[i], 1)
						if c then
							sp = {x = c.x, y = c.y, ally = sups[i].ally and sups[i].e or nil}
							break
						end
					end
					T.landSpot[key] = sp
				end
				if sp then return {x = sp.x, y = sp.y, desired = 0, kind = "refill", ally = sp.ally} end
			end
			return {x = sup.x, y = sup.y, desired = 1, kind = "refill", ally = sup.ally and sup.e or nil}
		end
	end

	-- senza munizioni (qualunque arma a 0, anche il rifornimento dei camion): torna al rifornimento piu' vicino.
	-- Un rifornitore vuoto va da un altro rifornitore (con scorte) o all'HQ/deposito.
	if CFG.AUTO_SUPPORT and outOfAmmo(unit, pr) then
		local g = nearestOf(supplyPoints(unit), ux, uy)
		if g then return {x = g.x, y = g.y, desired = 1, kind = "refill", ally = g.ally and g.e or nil} end
	end

	local rr = T.rescue[unit.uniqueID] or T.defend[unit.uniqueID]
	if rr then return {x = rr.x, y = rr.y, desired = desiredRange(pr, rr), kind = "rescue"} end

	if CFG.AUTO_CAPTURE and pr.capturer then
		local g = T.reserved[unit.uniqueID]
		if g then return {x = g.x, y = g.y, desired = 1, kind = "capture"} end
	end

	-- supporto attivo: il rifornitore / medico cerca di continuo alleati con poche munizioni, poco carburante o pochi HP.
	-- Sceglie il piu' bisognoso/vicino (anche se non e' la meta piu' vicina) e punta a restargli adiacente.
	local carrying = false
	if pr.transport then
		local ps = safe(function() return unit:getTransported() end)
		carrying = type(ps) == "table" and #ps > 0
	end
	if CFG.AUTO_SUPPORT and #pr.offense == 0 and #pr.support > 0 and not carrying then -- (un cargo con passeggeri a bordo prima li consegna)
		local pool, bs, best = {}, nil, nil
		local function consider(w, need)
			if w == unit or w.isDead or w.isTransportedBy then return end
			if not supportCanReach(pr, w) then return end
			local x, y = loc(w)
			if not x then return end
			local s = need * 10 - dist(ux, uy, x, y)
			if not bs or s > bs then best, bs = {x = x, y = y}, s end
		end
		if pr.supplier then
			for _, w in ipairs(T.needy) do
				-- niente abbracci fra rifornitori: i camion mobili non sono mete (si riforniscono da HQ / depositi)
				local wp = w.baseStats and profile(w.baseStats)
				if not (wp and wp.supplier and wp.mobility > 0 and hasFixedSupply()) then consider(w, supplyNeed(w, pr.supplyAir)) end
			end -- elicotteri a terra prima, poi chi ha davvero bisogno
		end
		if pr.medic then
			for _, w in ipairs(T.wounded) do consider(w, 1 + (1 - hpRatio(w)) * 3) end
		end
		if best then return {x = best.x, y = best.y, desired = 1, kind = "support"} end
	end

	-- guarnigione: resta sul punto chiave / in bunker (le priorita' piu' alte qui sopra la scavalcano)
	local role = T.role[unit.uniqueID]
	if role and role.kind == "hold" and #pr.offense > 0 then
		return {x = role.x, y = role.y, desired = role.r or 2, kind = "hold", fort = role.fort}
	end

	-- trasporti: portano i passeggeri verso il fronte (scarico in gittata); a vuoto vanno a prendere unita' bloccate
	if pr.transport and CFG.AUTO_SUPPORT and not carrierUnusable(unit) then
		local pass = safe(function() return unit:getTransported() end)
		pass = type(pass) == "table" and pass or {}
		if #pass > 0 then
			local rng, hasOff = 0, false
			local minR, radioLo, radioHi
			for _, p in ipairs(pass) do
				if p.baseStats then
					local pp = profile(p.baseStats)
					if #pp.offense > 0 then hasOff = true end
					if pp.maxRange > rng then rng = pp.maxRange end
					if #pp.offense > 0 and pp.radioWeapon then
						local lo = 1
						for _, o in ipairs(pp.offense) do
							local r1 = type(o.w.range) == "table" and tonumber(o.w.range[1]) or 1
							if r1 > lo then lo = r1 end
						end
						radioLo = math.max(radioLo or 1, lo)
						radioHi = math.min(radioHi or math.huge, pp.maxRange)
					end
					-- la gittata che conta e' quella dei passeggeri (non quella del nemico): la PIU' CORTA fra gli armati a tiro
					-- diretto, cosi' tutti riescono a colpire dopo essere scesi (artiglieria radio esclusa)
					if #pp.offense > 0 and not pp.radioWeapon and (not minR or pp.maxRange < minR) then minR = pp.maxRange end
				end
			end
			if minR then rng = minR end
			-- solo artiglieria radio / supporto a bordo (nessun tiratore diretto): il trasporto si ferma a distanza di sicurezza
			-- (gittata utile, al massimo 5) e non si getta nel fuoco nemico
			local standoff
			if not minR and radioHi then standoff = math.max((radioLo or 1) + 1, math.min(radioHi, 5)) end
			-- il trasporto va dove i passeggeri potranno SCARICARE con un motivo: vicino a un punto da catturare (se c'e' un
			-- catturatore a bordo) oppure a una distanza da cui, scendendo sul tile accanto, colpiscono il nemico (gittata + 1)
			local hasCap = false
			for _, p in ipairs(pass) do
				local pp = p.baseStats and profile(p.baseStats)
				if pp and pp.capturer and #pp.offense > 0 then hasCap = true end
			end
			local rec, rd = nearestOf(T.visible, ux, uy)
			local cg, cd
			if hasCap then cg, cd = nearestOf(T.captureGoals, ux, uy) end
			if cg and (not rec or cd <= rd + 4) then return {x = cg.x, y = cg.y, desired = 2, kind = "ferry"} end
			if rec then return {x = rec.x, y = rec.y, desired = standoff or (math.max(rng, 1) + 1), kind = "ferry"} end
			local g = nearestOf(T.ghosts, ux, uy)
			if g then return {x = g.x, y = g.y, desired = rng + 2, kind = "ferry"} end
			local o = nearestOf(T.captureGoals, ux, uy)
			if o then return {x = o.x, y = o.y, desired = 2, kind = "ferry"} end
		else
			local pool = {}
			for _, s in ipairs(T.stranded) do
				if not s.isDead and not s.isTransportedBy then
					local x, y = loc(s)
					local sr = T.role[s.uniqueID]
					local nd = x and nearestEnemyDist(x, y)
					local sp = profile(s.baseStats)
					local stuck = sp.mobility <= 0 or s.baseStats.class == "Towed"
					-- bloccati: sempre; gli altri solo se sono lontani dal combattimento e non stanno tenendo una posizione
					if x and (stuck or (slowTripOf and slowTripOf(s, sp, x, y)))
						and (safe(function() return unit:canTransport(s) end) or (pr.heli and heliCanCarry and heliCanCarry(unit, s.baseStats.class))) then
						table.insert(pool, {x = x, y = y})
					end
				end
			end
			local g, gd = nearestOf(pool, ux, uy)
			if g and gd <= 14 then return {x = g.x, y = g.y, desired = 1, kind = "pickup"} end
		end
	end

	-- feriti o a corto di munizioni/carburante: tornano verso ambulanza / rifornitore
	if CFG.AUTO_SUPPORT and hpRatio(unit) < 0.4 and #T.medics > 0 and not pr.medic then
		local pool = {}
		for _, m in ipairs(T.medics) do local x, y = loc(m) if x then table.insert(pool, {x = x, y = y}) end end
		local g = nearestOf(pool, ux, uy)
		if g and dist(ux, uy, g.x, g.y) <= pr.mobility * 2 + 2 then return {x = g.x, y = g.y, desired = 1, kind = "retreat"} end
	end
	if CFG.AUTO_SUPPORT and not pr.supplier and (#T.suppliers > 0 or #T.allySuppliers > 0) and (safe(function() return unit:isMissingAmmo() end) or lowFuelOf(unit)) then
		local sup, d = suppliersNear(unit)
		if sup and d <= pr.mobility * 6 + 6 then
			return {x = sup.x, y = sup.y, desired = 1, kind = "resupply", ally = sup.ally and sup.e or nil}
		end
	end

	-- fuoco dalla nebbia: se nessun nemico visibile e' alla portata, le unita' armate di terra vicine vanno verso il punto di fuoco
	if #pr.offense > 0 and #T.shooters > 0 and not pr.isAir and not pr.radioWeapon and not pr.heli then
		local close = false
		for _, v in ipairs(T.visible) do
			if dist(ux, uy, v.x, v.y) <= pr.maxRange + pr.mobility + 1 then close = true break end
		end
		if not close then
			local reach = pr.mobility * 2 + math.max(pr.maxRange, 1) + 2
			local pool = {}
			for _, g in ipairs(T.shooters) do
				if dist(ux, uy, g.x, g.y) <= reach then table.insert(pool, g) end
			end
			local g = nearestOf(pool, ux, uy)
			if g then
				return {x = g.x, y = g.y, desired = math.max(1, math.min(pr.maxRange, unit.baseStats.sight or 2)), kind = "search"}
			end
		end
	end

	-- combattimento
	if #pr.offense > 0 then
		local rec = enemyGoalFor(unit, pr, ux, uy)
		if rec then return {x = rec.x, y = rec.y, desired = desiredRange(pr, rec), kind = "combat", enemy = rec} end
	end

	-- nessun nemico visibile: memoria ultime posizioni (ricognitori e unita' mobili)
	local gh = {}
	local recon = pr.spotter or pr.isAir or (unit.baseStats.sight or 1) >= 3
	for _, g in ipairs(T.ghosts) do
		if recon or g.age <= 3 then table.insert(gh, g) end
	end
	local g = nearestOf(gh, ux, uy)
	if g and (#pr.offense > 0 or pr.spotter) then return {x = g.x, y = g.y, desired = 1, kind = "search"} end

	-- obiettivi: edifici nemici/neutrali (anche se riservati ad altri: serve solo come direzione di marcia).
	-- Le unita' senza armi (rifornitori, ambulanze...) ignorano punti e neutrali.
	if #pr.offense > 0 or (pr.capturer and CFG.NONCOMBAT_CAPTURE) then
		local open = {}
		for _, g in ipairs(T.captureGoals) do
			if not (g.allyTurns and g.allyTurns <= 1) then open[#open + 1] = g end
		end
		local o = nearestOf(#open > 0 and open or T.captureGoals, ux, uy)
		if o then return {x = o.x, y = o.y, desired = pr.capturer and 1 or 3, kind = "objective"} end
	end

	-- segue il fronte: l'alleato da combattimento piu' vicino
	if #pr.offense == 0 then
		local pool = {}
		for _, u in ipairs(T.units) do
			if u ~= unit and #profile(u.baseStats).offense > 0 then
				local x, y = loc(u)
				if x then table.insert(pool, {x = x, y = y}) end
			end
		end
		local f = nearestOf(pool, ux, uy)
		if f then return {x = f.x, y = f.y, desired = 2, kind = "follow"} end
	end
	return nil
end

-- taxi: true se a piedi la meta e' troppo lontana (piu' di 2 turni di cammino sul percorso reale, o irraggiungibile a piedi)
local function slowTripRaw(unit, pr, ux0, uy0)
	if pr.transport or pr.heli or pr.isAir or #pr.offense + (pr.capturer and 1 or 0) == 0 then return false end
	local id = unit.uniqueID
	local cached = T.ride[id]
	if cached ~= nil then return cached end
	local res = false
	local role = T.role[id]
	local nd = nearestEnemyDist(ux0, uy0)
	-- chi e' Cumbersome (muoversi = niente tiro) usa il trasporto solo quando la zona e' tranquilla (nessun nemico in arrivo)
	local calm = (nd == nil or nd >= 4)
	if pr.cumbersome then calm = areaQuiet(ux0, uy0, 12) end
	if not (role and role.kind == "hold") and not T.reserved[id] and not isFortified(unit) and calm then
		local g = goalFor(unit, pr, ux0, uy0)
		if g and g.kind ~= "hold" then
			local far = dist(ux0, uy0, g.x, g.y) > pr.mobility + math.max(pr.maxRange, 1) + 2
			local fld = walkField(unit, pr, g, ux0, uy0)
			if fld then
				local steps = fieldSteps(fld, ux0, uy0)
				if steps then far = steps > math.max(pr.mobility, 1) * (pr.cumbersome and 1 or 2)
				elseif fld.exhausted then far = true end
			end
			res = far
		end
	end
	T.ride[id] = res
	return res
end
slowTripOf = function(unit, pr, ux0, uy0)
	local ok, r = pcall(slowTripRaw, unit, pr, ux0, uy0)
	if not ok then dbg("errore slowTrip", tostring(r)) return false end
	return r
end

-- ===================== MOVIMENTO =====================
local function getNodes(unit)
	local list, map, pf = safe(function() return Pathfinding:newMovement(unit) end)
	local nodes = {}
	if type(list) == "table" then
		for _, n in pairs(list) do
			if type(n) == "table" and n.x and n.y then table.insert(nodes, n) end
		end
	end
	if #nodes == 0 and type(map) == "table" then
		for _, n in pairs(map) do
			if type(n) == "table" and n.x and n.y then table.insert(nodes, n) end
		end
	end
	return nodes, pf
end

-- Invia il Move e aspetta SOLO la conferma del server (azioni / punti movimento che cambiano), non l'animazione.
-- Poi aggiorna subito lo stato interno: posizione, tile occupato. `settle` = aspetta anche il modello (trasporti, multi-mossa).
local function sendMove(unit, pf, tx, ty, settle)
	local path = safe(function() return pf:generatePath(tx, ty) end)
	if type(path) ~= "table" or #path < 2 then return false end
	local out = {}
	for i = 1, #path do out[i] = {x = path[i].x, y = path[i].y} end
	local dx, dy = out[#out].x, out[#out].y

	local rx0, ry0 = realLoc(unit)
	local moves0 = safe(function() return unit:get("moveActions") end) or 0
	local mp0 = safe(function() return unit:get("movePoints") end) or 0
	local ok = pcall(Socket.emit, "Move", unit.uniqueID, out)
	if not ok then return false end

	local acked = ackWait(function()
		local m = safe(function() return unit:get("moveActions") end) or 0
		local p = safe(function() return unit:get("movePoints") end) or 0
		local rx, ry = realLoc(unit)
		return m < moves0 or p ~= mp0 or rx ~= rx0 or ry ~= ry0
	end, CFG.ACK_TIMEOUT * 1.5)
	if not acked then return false end

	-- stato interno immediato
	posOverride[unit.uniqueID] = {dx, dy}
	claimed[dx .. "," .. dy] = true
	claimed[rx0 .. "," .. ry0] = nil

	local mAfter = safe(function() return unit:get("moveActions") end) or 0
	local pAfter = safe(function() return unit:get("movePoints") end) or 0
	local aAfter = safe(function() return unit:get("attackActions") end) or 0
	local pr0 = profile(unit.baseStats)
	-- se dopo il movimento deve ancora sparare/curare aspetta l'arrivo: ordini a un'unita' ancora in movimento vanno persi
	if settle or (mAfter > 0 and pAfter > 0) or (aAfter > 0 and (#pr0.offense > 0 or #pr0.support > 0)) then
		-- servono nodi / scarico dalla posizione reale: aspetta che il modello sia arrivato
		local arrived, fx, fy = settleAt(unit, dx, dy, CFG.SETTLE_TIMEOUT)
		if not arrived and fx and fy then
			-- fermata prima della meta (imboscata / percorso accorciato): da ora conta il tile reale
			claimed[dx .. "," .. dy] = nil
			claimed[fx .. "," .. fy] = true
			dbg("movimento interrotto", unit.uniqueID, "meta", dx, dy, "reale", fx, fy)
		end
	end
	return true
end

-- Percorso reale verso la meta: ricerca a onda (Pathfinding:searchMovement) che rispetta muri, fiumi e terreni invalicabili.
-- Ritorna la lista di tile dal punto attuale fino a quello da cui la meta e' in gittata. Serve a scegliere il tile
-- raggiungibile che accorcia davvero il cammino, non quello piu' vicino "in linea d'aria".
local function routeTo(unit, pr, goal, ux, uy)
	if pr.isAir or not Pathfinding or not CFG.SMART_PATH then return nil end
	local d0 = dist(ux, uy, goal.x, goal.y)
	if d0 <= 2 then return nil end
	local key = unit.uniqueID .. ":" .. goal.x .. "," .. goal.y .. ":" .. goal.desired
	local cached = T.routes[key]
	if cached ~= nil then return cached or nil end
	if T.routeTime > CFG.ROUTE_BUDGET then return nil end -- troppo tempo speso questo turno: usa la distanza semplice
	local t0 = os.clock()
	local pf = safe(function() return Pathfinding.new(unit) end)
	local found
	if pf then
		safe(function()
			return pf:searchMovement(function(x, y, node)
				if dist(x, y, goal.x, goal.y) <= goal.desired then found = node return true end
				return false
			end, math.min(70, d0 * 2 + 12))
		end)
	end
	T.routeTime += os.clock() - t0
	if not found then T.routes[key] = false return nil end
	local chain, n, guard = {}, found, 0
	while type(n) == "table" and n.x and guard < 250 do
		table.insert(chain, 1, {x = n.x, y = n.y})
		if n.parent == n then break end
		n = n.parent
		guard += 1
	end
	if #chain < 2 then T.routes[key] = false return nil end
	T.routes[key] = chain
	return chain
end

local function routeRemaining(route, x, y)
	local len, best = #route, math.huge
	for i, n in ipairs(route) do
		local r = dist(x, y, n.x, n.y) + (len - i)
		if r < best then best = r end
	end
	return best
end

-- ritorna lista ordinata di candidati {x, y, stay}; il primo e' il migliore
local function dropReachAt(unit, x, y)
	local pass = safe(function() return unit:getTransported() end)
	if type(pass) ~= "table" or #pass == 0 then return 0 end
	local best, n = 0, 0
	for _, p in ipairs(pass) do
		if n >= 3 then break end
		if not p.isDead and p.baseStats then
			local pp = profile(p.baseStats)
			if #pp.offense > 0 and not pp.radioWeapon then
				n += 1
				for _, off in ipairs(ADJ4) do
					local ax, ay = x + off[1], y + off[2]
					local okTile = not claimed[ax .. "," .. ay]
					if okTile then
						local okC, cost = pcall(function() return p:canAccessTerrainAt(ax, ay) end)
						if okC and not cost then okTile = false end
					end
					if okTile then
						local g = Grid3d and safe(function() return Grid3d:getAt("ground", ax, ay) end)
						if type(g) == "table" and not g.isDead and g.baseStats then okTile = false end
					end
					if okTile then
						local covered, val = {}, 0
						for _, o in ipairs(pp.offense) do
							if o.w.fireOnMove ~= false and safe(function() return p:weaponCanBeUsed(o.id) end) ~= false then
								for _, tg in ipairs(targetsFrom(p, o, ax, ay)) do
									if isEnemyOf(p, tg) and not isBuilding(tg) and not covered[tg] and safe(function() return tg:isRevealed() end) then
										covered[tg] = true
										val += 1 + targetValue(tg)
									end
								end
							end
						end
						if val > best then best = val end
					end
				end
			end
		end
	end
	return best
end

local function planMove(unit, pr, nodes, goal, canAtk, route, field, blockedPass)
	local ux, uy = loc(unit)
	local hist = visited[unit.uniqueID] or {}

	local nodeAt = {}
	for _, n in ipairs(nodes) do nodeAt[n.x .. "," .. n.y] = n end
	local vehicle = (pr.armored or unit.baseStats.class == "Vehicle") and not pr.isAir and unit.baseStats.class ~= "Infantry"
	local function isFree(x, y)
		local k = x .. "," .. y
		local n = nodeAt[k]
		return n ~= nil and not n.occupied and not claimed[k]
	end

	-- movimento multiplo: valuta la destinazione finale (punti movimento rimasti, vicoli ciechi), non solo il primo passo
	local moveActs = safe(function() return unit:get("moveActions") end) or 1
	local mpTotal = safe(function() return unit:get("movePoints") end) or 0
	local multi = (unit.baseStats.movesPerTurn or 1) > 1 and moveActs > 1

	local stall = math.min(3, math.max(0, turnCount - lastEngageTurn - 1)) -- nessuno scontro da un po': piu' aggressivita'
	local appW = 2.2 * (1 + 0.5 * stall) * (T.aggr and 2.5 or 1) * (blockedPass and 2 or 1)

	-- distanza "efficace" dalla meta: passi reali (rampe / livelli / fiumi) per arrivare a tiro, al posto della linea d'aria
	local function goalD(x, y)
		local dReal = dist(x, y, goal.x, goal.y)
		if dReal <= goal.desired then return dReal, dReal end
		if field then
			local f = fieldSteps(field, x, y)
			if f then return goal.desired + math.max(f, 1), dReal end
			-- tile non nel campo: si torna alla distanza semplice (non si congela mai l'unita')
		elseif route then
			return goal.desired + routeRemaining(route, x, y), dReal
		end
		return dReal, dReal
	end

	local costs = CONFIG and CONFIG.unit and CONFIG.unit.movementTypeCost and CONFIG.unit.movementTypeCost[unit.baseStats.movementType]
	local step = math.max(pr.mobility * (unit.baseStats.movesPerTurn or 1), 1)
	local fuelTurns
	if (unit.baseStats.fuel or 0) > 0 and unit.classData and unit.classData.consumeFuelEachTurn then
		local fuel = safe(function() return unit:get("fuel") end) or unit.baseStats.fuel
		fuelTurns = safe(function() return unit.baseStats:fuelTurns(fuel) end) or fuel
	end
	local sups = (CFG.AUTO_SUPPORT and not pr.supplier and not pr.medic) and supplyPoints(unit) or {}
	local spotPos = {}
	if not pr.spotter and not pr.isAir then
		for _, sp in ipairs(T.allSpotters) do
			local sx, sy = loc(sp)
			if sx and sp ~= unit then spotPos[#spotPos + 1] = {x = sx, y = sy, r = tonumber(sp.baseStats.radio and sp.baseStats.radio.range) or 8} end
		end
	end
	local infantry = unit.baseStats.class == "Infantry"
	local friendPos = {}
	if next(T.hazard) then
		for _, u in ipairs(T.units) do
			if u ~= unit and not u.isTransportedBy then
				local fx, fy = loc(u)
				if fx then friendPos[#friendPos + 1] = {x = fx, y = fy} end
			end
		end
		for _, a in ipairs(T.allies) do friendPos[#friendPos + 1] = {x = a.x, y = a.y} end
	end
	local roleHold = T.role[unit.uniqueID]
	local stackRole = infantry or pr.medic or pr.supplier or (roleHold ~= nil and roleHold.kind == "hold")
	local carryN = 0
	if pr.transport then
		local ps = safe(function() return unit:getTransported() end)
		carryN = type(ps) == "table" and #ps or 0
	end

	local stallK = math.min(3, math.max(0, turnCount - lastEngageTurn - 1))
	local soften = (T.aggr and 0.25 or 1) / (1 + stallK * 0.7) * (CFG.TEAM_WEIGHT or 0.6)

	local function teamTerm(x, y, terrainName, isStay)
		local hard, soft = 0, 0
		local kind = goal and goal.kind
		local fighting = kind == "combat" or kind == "search" or kind == "objective" or kind == "rescue"
		if not pr.isAir then
			for _, ln in ipairs(T.lanes) do
				local dx, dy = ln.ex - ln.sx, ln.ey - ln.sy
				local l2 = dx * dx + dy * dy
				local px, py = x - ln.sx, y - ln.sy
				local f = l2 > 0 and math.clamp((px * dx + py * dy) / l2, 0, 1) or 0
				local ddx, ddy = x - (ln.sx + f * dx), y - (ln.sy + f * dy)
				if f > 0.05 and f < 0.95 and ddx * ddx + ddy * ddy < 1.2 then hard -= 3 end
			end
		end
		if not isStay then
			for _, a in ipairs(T.allies) do
				if (a.pr.ambusher or a.pr.radioWeapon) and dist(x, y, a.x, a.y) <= 1 then hard -= 1.5 end
			end
		end
		if next(T.hazard) then
			local exempt = kind == "capture" or terrainName == "Bunker" or terrainName == "Trench" or terrainName == "Urban"
			hard -= splashPenalty(unit, pr, x, y, stackRole and friendPos or nil, exempt, carryN)
		end
		if fighting and #pr.offense > 0 and not pr.isAir and #T.friends >= 4 then
			local near = 0
			for _, f in ipairs(T.friends) do
				if f.e ~= unit and dist(x, y, f.x, f.y) <= 5 then near += 1 end
			end
			local ne = nearestEnemyDist(x, y)
			if near == 0 and ne and ne <= pr.maxRange + pr.mobility + 2 then soft -= 3 * (0.5 + pr.value / T.maxValue) end
			if #T.allies > 0 then
				local rec, dm = nearestOf(T.visible, x, y)
				if rec then
					local da
					for _, a in ipairs(T.allies) do
						if #a.pr.offense > 0 and a.pr.mobility > 0 and not a.pr.isAir then
							local d = dist(a.x, a.y, rec.x, rec.y)
							if not da or d < da then da = d end
						end
					end
					if da and dm < da - 5 then soft -= math.min((da - 5 - dm) * 0.5, 3) end
				end
			end
		end
		if fighting and not pr.isAir and #sups > 0 then
			local _, d = nearestOf(sups, x, y)
			if d and d > 18 then soft -= math.min((d - 18) * 0.25, 3) end
		end
		if fighting and #spotPos > 0 then
			local near = math.huge
			for _, sp in ipairs(spotPos) do near = math.min(near, dist(x, y, sp.x, sp.y) - sp.r) end
			if near > 6 then soft -= math.min((near - 6) * 0.3, 3) * (pr.radioWeapon and 1.5 or 0.5) end
		end
		if fuelTurns and kind ~= "refill" and kind ~= "resupply" and #sups > 0 then
			local _, d = nearestOf(sups, x, y)
			if d then
				local short = math.ceil(d * 1.25 / step) + 1 - fuelTurns
				if short > 0 then hard -= math.min(short, 3) * 5 end
			end
		end
		if goal and (kind == "combat" or kind == "rescue") and pr.minRange >= 2 then
			local dReal = dist(x, y, goal.x, goal.y)
			if dReal < pr.minRange then hard -= (pr.minRange - dReal) * 6 end
		end
		if costs and terrainName and vehicle and not isStay and kind ~= "capture" then
			local c = tonumber(costs[terrainName])
			if c and c >= 3 then soft -= math.min(c - 2, 4) * 0.6 end
		end
		if infantry and kind ~= "capture" then
			local ne = nearestEnemyDist(x, y)
			if ne and ne <= 12 then
				if coverOf(terrainName) < 0.15 then soft -= 2
				elseif terrainName == "Trench" or terrainName == "Urban" or terrainName == "Bunker" then hard += 2 end
			end
		end
		return hard + math.max(soft * soften, -5)
	end

	local function baseScore(x, y, terrainName, isStay, n)
		local s = 0
		if goal then
			local d, dReal = goalD(x, y)
			local deff = d
			if multi and n and n.moveCost and d > goal.desired then
				local left = mpTotal - n.moveCost
				if left > 0 then
					deff = math.max(goal.desired, d - math.floor(left * 0.6)) -- potra' ancora avanzare con i punti rimasti
					local fwd = 0
					for _, off in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
						local nx, ny = x + off[1], y + off[2]
						if isFree(nx, ny) and (goalD(nx, ny)) < d then fwd += 1 end
					end
					if fwd == 0 and d > goal.desired + 1 then s -= 5 end -- vicolo cieco: butterebbe via le mosse rimaste
				end
			end
			if deff > goal.desired then
				s -= (deff - goal.desired) * appW
			elseif goal.desired >= 3 then
				s -= (goal.desired - deff) * 0.35
			end
			-- corsie: dietro a unita' lente / in un collo di bottiglia non si spara; meglio un tile con via libera in avanti o di lato
			if not isStay and (goal.kind == "combat" or goal.kind == "capture" or goal.kind == "rescue" or goal.kind == "objective")
				and dReal > goal.desired + 1 then
				local fwdFree, crowd = 0, 0
				for _, off in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
					local nx, ny = x + off[1], y + off[2]
					local nn = nodeAt[nx .. "," .. ny]
					if nn and (nn.occupied or claimed[nx .. "," .. ny]) then crowd += 1 end
					if isFree(nx, ny) and dist(nx, ny, goal.x, goal.y) < dReal then fwdFree += 1 end
				end
				if fwdFree == 0 then s -= 3 end
				if crowd >= 3 then s -= 1.5 end
			end
			if goal.kind == "hold" and dReal > goal.desired then s -= (dReal - goal.desired) * 4 end
			if goal.kind == "capture" and dReal == 1 then s += 30 end
			if goal.kind == "refill" and dReal == 1 then s += 30 end
			if goal.kind == "support" and dReal == 1 then s += 20 end
			if goal.kind == "pickup" and dReal == 1 then s += 20 end
			-- Cumbersome: dopo il movimento non spara. Un tile da cui il nemico e' a gittata (spara dal turno dopo) e' una POSTAZIONE
			if pr.cumbersome and not isStay and goal.kind == "combat" and dReal <= goal.desired then s += 6 end
		elseif #pr.offense > 0 and T.homeX and not isStay then
			-- nessuna meta nota (niente nemici ne' punti): esplora allontanandosi dalla base invece di restare fermo
			s += dist(x, y, T.homeX, T.homeY) * 0.8
		elseif #pr.offense > 0 and T.homeX and isStay then
			s += 0
		end
		local pen = riskPenalty(unit, pr, x, y)
		if goal and goal.kind == "ferry" then pen *= 0.4 end
		if pr.cumbersome and not isStay then pen *= 1.25 end -- muovendosi non puo' rispondere al fuoco: rischia meno -- consegnare le truppe in gittata e' il suo compito: non si ferma al limite del tiro nemico
		s -= pen
		-- veicoli: strada se c'e', terreno difficile solo se necessario (costo del percorso oltre la distanza + fuori strada)
		if vehicle and not isStay and terrainName then
			-- niente obbligo di strada: si evitano solo i terreni pesanti (percorso che costa molto piu' della distanza)
			if n and n.moveCost then
				local excess = n.moveCost - dist(x, y, ux, uy)
				if excess > 1 then s -= math.min(excess - 1, 6) * 1.2 end
			end
		end
		-- copertura (foreste, trincee, EDIFICI e bunker): le unita' a piedi la cercano di piu', e soprattutto quando il nemico e' vicino
		do
			local cw = 8 * ((pr.ambusher or pr.noTurret) and 2 or 1)
			if not vehicle and not pr.isAir then cw *= 1.5 end
			local ne = nearestEnemyDist(x, y)
			if not (ne and ne <= 14) then cw *= 0.4 end
			s += coverOf(terrainName) * cw
		end
		local key = x .. "," .. y
		for _, h in ipairs(hist) do if h == key then s -= 3 end end
		if isStay then s += 1.5 end
		-- non bloccare ponti / strade strette con veicoli lenti o danneggiati
		if (pr.armored or vehicle) and (pr.mobility <= 4 or hpRatio(unit) < 0.5) and goal and not (goal.kind == "capture" or goal.kind == "refill") then
			local open = 0
			for _, off in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
				if nodeAt[(x + off[1]) .. "," .. (y + off[2])] then open += 1 end
			end
			if open <= 2 then s -= 4 end
		end
		return s + teamTerm(x, y, terrainName, isStay)
	end

	local tiles = {{x = ux, y = uy, stay = true, base = baseScore(ux, uy, terrainAt(ux, uy), true, nil)}}  -- il tile attuale conta con la SUA copertura (prima: nessuna)
	if CFG.AUTO_MOVE then
		for _, n in ipairs(nodes) do
			if not n.occupied and not n.transport and not claimed[n.x .. "," .. n.y] and (n.x ~= ux or n.y ~= uy) then
				table.insert(tiles, {x = n.x, y = n.y, stay = false, base = baseScore(n.x, n.y, n.terrain, false, n)})
			end
		end
	end
	table.sort(tiles, function(a, b) return a.base > b.base end)

	-- valuta l'attacco / il supporto solo sui migliori tile (FiringRange e' costoso); il tile attuale e' sempre incluso
	local K = CFG.MAX_CANDIDATES
	local picked, hasStay = {}, false
	for i = 1, math.min(K, #tiles) do
		table.insert(picked, tiles[i])
		if tiles[i].stay then hasStay = true end
	end
	if not hasStay then
		for _, t in ipairs(tiles) do if t.stay then table.insert(picked, t) break end end
	end
	-- i tile "sicuri / in copertura" non devono escludere dalla verifica del tiro quelli a gittata nominale dalla meta:
	-- aggiunge fino a 6 tile (i migliori per punteggio) che stanno entro la gittata voluta dal bersaglio
	if goal and canAtk and #pr.offense > 0 and (goal.kind == "combat" or goal.kind == "rescue") then
		local inPicked = {}
		for _, t in ipairs(picked) do inPicked[t] = true end
		local extra = 0
		for _, t in ipairs(tiles) do
			if extra >= 6 then break end
			if not inPicked[t] and not t.stay and dist(t.x, t.y, goal.x, goal.y) <= goal.desired then
				table.insert(picked, t)
				inPicked[t] = true
				extra += 1
			end
		end
	end
	-- un tiro vero conta piu' di una posizione "bella": soprattutto se non si combatte da un po' o l'esercito era fermo
	local stalledShot = (turnCount - lastEngageTurn >= 2) or T.aggr
	local shotBonus = 4 + (stalledShot and 10 or 0) + (T.aggr and 6 or 0)
	for _, t in ipairs(picked) do
		local av = 0
		if canAtk and #pr.offense > 0 then
			local atk = bestAttackFrom(unit, pr, t.x, t.y, not t.stay)
			if atk then av = atk.score * 0.9 + shotBonus end
		end
		if canAtk and CFG.AUTO_SUPPORT and #pr.support > 0 then
			-- il rifornitore / medico sceglie un tile da cui puo' servire subito qualcuno
			local sp = bestSupportFrom(unit, pr, t.x, t.y)
			if sp and sp.score * 0.9 > av then av = sp.score * 0.9 end
		end
		-- trasporto con passeggeri: un tile da cui almeno uno, sceso accanto, puo' attaccare vale come un attacco (drop a portata di range)
		if pr.transport and goal and goal.kind == "ferry" then
			local dv = dropReachAt(unit, t.x, t.y)
			if dv > 0 then av = math.max(av, dv * 22 + shotBonus) end
		end
		t.total = t.base + av
		t.atk = av
	end
	table.sort(picked, function(a, b) return a.total > b.total end)

	-- TIRO BLOCCATO: se la meta e' un nemico, qualche tile e' gia' "a gittata" (distanza) ma da NESSUN tile si puo' sparare davvero
	-- (dislivello, copertura totale, un'altra unita' in mezzo), non ci si ferma al limite della gittata: si riprova con una
	-- distanza voluta piu' corta (1 per le armi a tiro diretto corto) e un avvicinamento doppio, per girare l'ostacolo.
	if not blockedPass and goal and canAtk and #pr.offense > 0 and (goal.kind == "combat" or goal.kind == "rescue") then
		local anyShot = false
		for _, t in ipairs(picked) do if (t.atk or 0) > 0 then anyShot = true break end end
		if not anyShot then
			local nominal = false
			for _, t in ipairs(tiles) do
				if dist(t.x, t.y, goal.x, goal.y) <= goal.desired then nominal = true break end
			end
			local direct = not pr.radioWeapon
			for _, o in ipairs(pr.offense) do
				local r1 = type(o.w.range) == "table" and tonumber(o.w.range[1]) or 0
				if r1 >= 2 then direct = false end -- artiglieria / gittata minima: avvicinarsi non aiuta
			end
			if nominal and direct and #usableOffense(unit, pr, true) > 0 then
				local d2 = (pr.maxRange <= 4) and 1 or math.max(1, goal.desired - 2)
				if d2 < goal.desired then
					local g2 = {x = goal.x, y = goal.y, desired = d2, kind = goal.kind, enemy = goal.enemy}
					local f2 = walkField(unit, pr, g2, ux, uy)
					dbg("tiro bloccato", unit.uniqueID, "mi avvicino: gittata voluta", goal.desired, "->", d2)
					return planMove(unit, pr, nodes, g2, canAtk, nil, f2, true)
				end
			end
		end
	end
	return picked
end

-- ===================== AZIONI =====================
-- Cattura. Regole del gioco: il client emette Capture solo se l'unita' ha ancora azioni di movimento, e dopo un Move le unita'
-- a 1 mossa per turno le perdono. Quindi: si cattura PRIMA di muoversi; dopo un movimento nello stesso turno non si cattura
-- (CAPTURE_LOCKOUT), si resta adiacenti e si cattura all'inizio del turno dopo.
local function captureReady(unit, pr)
	if not CFG.AUTO_CAPTURE or not pr.capturer then return nil end
	if #pr.offense == 0 and not CFG.NONCOMBAT_CAPTURE then return nil end  -- i non combattenti ignorano punti e neutrali
	if T.moved[unit.uniqueID] and CFG.CAPTURE_LOCKOUT then return nil end
	if not safe(function() return unit:canMove() end) then return nil end
	local ux, uy = loc(unit)
	if not ux then return nil end
	for _, g in ipairs(T.captureGoals) do
		local e = g.e
		if not e.isDead and dist(ux, uy, g.x, g.y) == 1 and not (g.allyTurns == 0 and not T.reserved[unit.uniqueID]) then
			local neutral = g.neutralUnit or safe(function() return e:isNeutral() end)
			local safeHere = true
			if neutral then
				local _, frac = riskPenalty(unit, pr, ux, uy)
				safeHere = frac < 1 -- i neutrali si catturano solo se non si finisce in fuoco letale
			end
			if safeHere then return e end
		end
	end
	return nil
end

local function tryCapture(unit, pr)
	local e = captureReady(unit, pr)
	if not e then return nil end
	-- (solo senza blocco) la posizione reale serve a canBeCaptured
	local o = posOverride[unit.uniqueID]
	if o then settleAt(unit, o[1], o[2], CFG.SETTLE_TIMEOUT) end
	if not safe(function() return e:canBeCaptured(unit) end) then return nil end
	dbg("cattura", e.uniqueID)
	waitReady(unit, 4)
	local before = safe(function() return unit:get("attackActions") end) or 0
	local before2 = safe(function() return unit:get("moveActions") end) or 0
	pcall(Socket.emit, "Capture", unit.uniqueID, e.uniqueID)
	local ok = ackWait(function()
		if unit.isDead then return true end
		local a = safe(function() return unit:get("attackActions") end) or 0
		local m = safe(function() return unit:get("moveActions") end) or 0
		return a < before or m < before2 or safe(function() return e:isAlliedWith(unit) end) == true
	end, CFG.ACK_TIMEOUT * 2)
	return ok
end

local function doAttack(unit, atk)
	dbg(atk.tile and "attacco alla cieca" or "attacco", unit.uniqueID, "->", atk.tile and (atk.tile.x .. "," .. atk.tile.y) or atk.target.uniqueID)
	waitReady(unit, 4)
	local before = safe(function() return unit:get("attackActions") end) or 0
	local hp0 = safe(function() return atk.target:get("health") end)
	T.focus[atk.target.uniqueID] = (T.focus[atk.target.uniqueID] or 0) + (atk.est or 0) -- fuoco concentrato
	-- tiro su un tile: il client emette Attack con {x, y} al posto dell'id del bersaglio
	pcall(Socket.emit, "Attack", unit.uniqueID, atk.o.id, atk.tile and {atk.tile.x, atk.tile.y} or atk.target.uniqueID, nil, atk.radio)
	local ok = ackWait(function()
		local a = safe(function() return unit:get("attackActions") end) or 0
		local hp = safe(function() return atk.target:get("health") end)
		return a < before or atk.target.isDead or (hp0 ~= nil and hp ~= nil and hp ~= hp0)
	end, 3)
	if ok and atk.blind then T.blindShots[atk.blind] = (T.blindShots[atk.blind] or 0) + 1 end
	if ok then
		lastEngageTurn = turnCount
		T.nAttacks = (T.nAttacks or 0) + 1
		-- la stima di danno e' solo provvisoria: appena arriva la vita reale si azzera (altrimenti gli altri
		-- credono il bersaglio gia' morto e non sparano piu')
		ackWait(function()
			local hp = safe(function() return atk.target:get("health") end)
			return atk.target.isDead or (hp0 ~= nil and hp ~= nil and hp ~= hp0)
		end, 0.7)
		T.focus[atk.target.uniqueID] = 0
		if atk.blind then
			-- tiro alla cieca: se il bersaglio non ha perso vita (ne' e' morto) il colpo e' andato a vuoto -> il nemico non e'
			-- piu' li': punto di sparo scartato, niente altri colpi sullo stesso tile
			ackWait(function()
				local hp = safe(function() return atk.target:get("health") end)
				return atk.target.isDead or (hp0 ~= nil and hp ~= nil and hp ~= hp0)
			end, 0.8)
			local hpNow = safe(function() return atk.target:get("health") end)
			if not atk.target.isDead and (hp0 == nil or hpNow == nil or hpNow == hp0) then
				local m = mem[atk.blind]
				local gg = {id = atk.blind}
				if m then gg.x, gg.y = m.x, m.y end
				for _, sg in ipairs(T.shooters) do if sg.id == atk.blind then gg = sg break end end
				dropShooter(gg, "colpo a vuoto")
			end
		end
		return true
	end
	T.focus[atk.target.uniqueID] = math.max(0, (T.focus[atk.target.uniqueID] or 0) - (atk.est or 0))
	return false
end

local function doSupport(unit, sup)
	dbg("supporto", unit.uniqueID, "->", sup.target.uniqueID)
	waitReady(unit, 4)
	local before = safe(function() return unit:get("attackActions") end) or 0
	local hr0 = hpRatio(sup.target)
	pcall(Socket.emit, "Attack", unit.uniqueID, sup.o.id, sup.target.uniqueID, nil, nil)
	local ok = ackWait(function()
		local a = safe(function() return unit:get("attackActions") end) or 0
		return a < before or hpRatio(sup.target) ~= hr0
	end, CFG.ACK_TIMEOUT * 2)
	return ok
end

local heliLandedFirst = {}
local heliNoMoveLearned = false

local function transformReady(unit, pr)
	local tf = pr.transform
	local rw = tf and safe(function() return unit:getWeapon(tf.id) end)
	return rw ~= nil and (tonumber(rw.cooldown) or 0) == 0
end

local function heliBlocksMove(pr)
	local tf = pr.transform
	return heliNoMoveLearned or (tf ~= nil and tf.w.fireOnMove == false)
end

local function heliTransform(unit, pr, failed, why, tx, ty)
	local tag = tx and (tostring(tx) .. "," .. tostring(ty)) or "-"
	local key = unit.uniqueID .. ":tf:" .. why .. ":" .. tag .. ":" .. turnCount
	if failed[key] then return false end
	local tf = pr.transform
	if not tf or not transformReady(unit, pr) then return false end
	local ux, uy = loc(unit)
	local x, y = tx or ux, ty or uy
	local cls0 = unit.baseStats.class
	dbg("trasforma", unit.uniqueID, why, "su", x, y, "terreno", tostring(terrainAt(x, y)))
	pcall(Socket.emit, "Ability", unit.uniqueID, tf.id, x, y)
	if ackWait(function() return unit.baseStats.class ~= cls0 end, 3) then
		if tx and (tx ~= ux or ty ~= uy) then
			if ux then claimed[ux .. "," .. uy] = nil end
			posOverride[unit.uniqueID] = {tx, ty}
			claimed[tx .. "," .. ty] = true
			ackWait(function()
				local rx, ry = realLoc(unit)
				return rx == tx and ry == ty
			end, 1.5)
		end
		task.wait(0.1)
		T.transformed = T.transformed or {}
		T.floated = T.floated or {}
		T.floated[unit.uniqueID] = true
		if heliBlocksMove(pr) then T.transformed[unit.uniqueID] = true end
		T.epoch += 1
		return true
	end
	failed[key] = true
	dbg("trasformazione NON riuscita", unit.uniqueID, why, "su", x, y, "terreno", tostring(terrainAt(x, y)))
	return false
end

local function supplierAdjacent(unit)
	local ux, uy = loc(unit)
	if not ux then return false end
	for _, p in ipairs(supplyPoints(unit)) do
		if dist(ux, uy, p.x, p.y) <= 1 then return true end
	end
	return false
end

local function passengersOf(unit)
	local list = safe(function() return unit:getTransported() end)
	return type(list) == "table" and list or {}
end

local LAND_TERRAIN = {Plains = true, Snow = true, Road = true, Railroad = true, Railcross = true, Dunes = true, Forest = true}
local NO_LAND_TERRAIN = {Urban = true, Bunker = true, Hedgerow = true, Mountain = true, Trench = true, Ramp = true, Wall = true}

local function landTerrainOk(x, y, ts)
	if not x or not Grid3d then return false end
	local tile = safe(function() return Grid3d:getAt("terrain", x, y) end)
	if type(tile) ~= "table" or not tile.terrain then return false end
	local tn = tile.terrain
	local costs = CONFIG and CONFIG.unit and CONFIG.unit.movementTypeCost
	local mt = type(ts) == "table" and ts.movementType
	if mt and mt ~= "landing-spots" and costs and type(costs[mt]) == "table" then
		local c = costs[mt][tn]
		return c ~= nil and c ~= false
	end
	if LAND_TERRAIN[tn] then return true end
	if NO_LAND_TERRAIN[tn] then return false end
	local td = CONFIG and CONFIG.terrain and CONFIG.terrain[tn]
	if td and (td.isWater or td.isDevTerrain or td.isFullCover) then return false end
	local ls = costs and costs["landing-spots"]
	if type(ls) == "table" and next(ls) ~= nil then
		local c = ls[tn]
		return c ~= nil and c ~= false
	end
	return false
end

local function groundOccupied(x, y, except)
	local g = Grid3d and safe(function() return Grid3d:getAt("ground", x, y) end)
	if type(g) == "table" and g ~= except and not g.isDead and g.baseStats then return true end
	for _, e in pairs(Entity.entities) do
		if e ~= except and not e.isDead and e.baseStats and not e.isTransportedBy and e.classData and e.classData.gridGroup == "ground" then
			local ex, ey = loc(e)
			if ex == x and ey == y then return true end
		end
	end
	return false
end

local function heliLandOk(unit, x, y)
	local ts = safe(function() return unit:getTransformStats() end)
	if not x or not landTerrainOk(x, y, ts) then return false end
	local ux, uy = loc(unit)
	if not (ux == x and uy == y) and claimed[x .. "," .. y] then return false end
	if groundOccupied(x, y, unit) then return false end
	return true
end

local function transformTiles(unit, pr)
	local tf = pr.transform
	if not tf then return nil end
	local list = safe(function() return unit:getTransformNodes(tf.w, true) end)
	if type(list) ~= "table" then return nil end
	local map = {}
	for _, nd in pairs(list) do
		if type(nd) == "table" and nd.x and nd.y and not nd.occupied then
			map[nd.x .. "," .. nd.y] = nd
		end
	end
	return map
end

local function heliCritical(unit)
	local st = unit.baseStats
	if (st.fuel or 0) <= 0 then return false end
	local fuel = safe(function() return unit:get("fuel") end) or st.fuel
	local turns = safe(function() return st:fuelTurns(fuel) end) or fuel
	return turns <= 2
end

local function landedRisk(unit, pr, x, y)
	local ts = safe(function() return unit:getTransformStats() end)
	if type(ts) ~= "table" then return riskPenalty(unit, pr, x, y) end
	local hp = math.max(hpOf(unit), 1)
	local sum = 0
	for _, th in ipairs(T.threats) do
		local d = dist(x, y, th.x, th.y)
		local top = 0
		for _, tw in ipairs(th.weapons) do
			if d <= tw.reach then
				local dm = effDmg(tw.w, ts)
				if dm > top then top = dm end
			end
		end
		sum += top * th.factor
	end
	local frac = sum * 0.6 / hp
	return math.min(frac, 2) * 32, frac
end

local function heliLandCandidates(unit, pr, target, maxD, relaxed, standoff)
	local ux, uy = loc(unit)
	local list = {}
	maxD = maxD or 1
	for dx = -maxD, maxD do
		local rem = maxD - math.abs(dx)
		for dy = -rem, rem do
			if dx ~= 0 or dy ~= 0 then
				local x, y = target.x + dx, target.y + dy
				if heliLandOk(unit, x, y) then
					local pen, frac = landedRisk(unit, pr, x, y)
					if frac < 0.5 or (relaxed and frac < 1) then
						local d = ux and dist(ux, uy, x, y) or 0
						local sc = pen + d * 0.8
						if standoff then sc += math.abs(dist(x, y, target.x, target.y) - standoff) * 3 end
						table.insert(list, {x = x, y = y, pen = pen, frac = frac, score = sc})
					end
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.score < b.score end)
	return list
end

heliLandSpot = function(unit, pr, target, maxD)
	if not target then return nil end
	return heliLandCandidates(unit, pr, target, maxD or 1, heliCritical(unit))[1]
end

local function heliGetUp(unit, pr, failed)
	if not transformReady(unit, pr) then return false end
	if heliTransform(unit, pr, failed, "getup") then return true end
	local tmap = transformTiles(unit, pr)
	if not tmap then return false end
	local ux, uy = loc(unit)
	local list = {}
	for _, nd in pairs(tmap) do table.insert(list, nd) end
	table.sort(list, function(a, b) return dist(ux, uy, a.x, a.y) < dist(ux, uy, b.x, b.y) end)
	local n = 0
	for _, nd in ipairs(list) do
		if n >= 2 then break end
		if nd.x ~= ux or nd.y ~= uy then
			n += 1
			if heliTransform(unit, pr, failed, "getup", nd.x, nd.y) then return true end
		end
	end
	return false
end

local function resupplyUsable(pr)
	for _, s in ipairs(pr.support) do
		if s.w.resupply and s.w.locked ~= true then return true end
	end
	return false
end

heliCanCarry = function(unit, cls)
	local ts = safe(function() return unit:getTransformStats() end)
	local tr = (type(ts) == "table" and ts.transport) or unit.baseStats.transport
	if type(tr) == "table" then
		for _, key in ipairs({"classes", "types", "allowed"}) do
			local list = tr[key]
			if type(list) == "table" then
				for k, v in pairs(list) do
					if k == cls or v == cls then return true end
				end
				return false
			end
		end
	end
	return cls == "Infantry"
end

local function heliStayJob(unit, pr, ux, uy)
	if CFG.AUTO_SUPPORT and #pr.support > 0 then
		for _, w in ipairs(T.needy) do
			local wx, wy = loc(w)
			if w ~= unit and wx and dist(ux, uy, wx, wy) <= 1 and supportCanReach(pr, w) then return true end
		end
	end
	if pr.transport then
		for _, s in ipairs(T.stranded) do
			if not s.isDead and not s.isTransportedBy then
				local sx, sy = loc(s)
				if sx and dist(ux, uy, sx, sy) <= 2 and safe(function() return unit:canTransport(s) end) then return true end
			end
		end
	end
	return false
end

local function heliJobs(unit, pr, ux, uy, refill, hasPass)
	local jobs = {}
	local function add(target, maxD, standoff, why)
		jobs[#jobs + 1] = {t = target, maxD = maxD, standoff = standoff, why = why}
	end
	if refill and not hasPass then
		local sups = supplyPoints(unit)
		table.sort(sups, function(a, b) return dist(ux, uy, a.x, a.y) < dist(ux, uy, b.x, b.y) end)
		for i = 1, math.min(#sups, 3) do add(sups[i], 1, nil, "rifornimento") end
		if #jobs > 0 then return jobs end
	end
	if hasPass then
		if not safe(function() return unit:canUnload() end) then
			local rng
			for _, p in ipairs(passengersOf(unit)) do
				local pp = p.baseStats and profile(p.baseStats)
				if pp and #pp.offense > 0 and not pp.radioWeapon and (not rng or pp.maxRange < rng) then rng = pp.maxRange end
			end
			local rec = nearestOf(T.visible, ux, uy)
			local cg = nearestOf(T.captureGoals, ux, uy)
			if rec and (not cg or dist(ux, uy, rec.x, rec.y) <= dist(ux, uy, cg.x, cg.y) + 4) then
				local so = math.max(rng or 1, 1) + 1
				if dist(ux, uy, rec.x, rec.y) <= 16 then add(rec, so + 1, so, "consegna truppe") end
			elseif cg and dist(ux, uy, cg.x, cg.y) <= 16 then
				add(cg, 3, 2, "consegna truppe")
			end
		end
		return jobs
	end
	local ts = safe(function() return unit:getTransformStats() end)
	if CFG.AUTO_SUPPORT and #pr.support > 0 and type(ts) == "table" and resupplyUsable(profile(ts)) and not resupplyUsable(pr) then
		local bestW, bs
		for _, w in ipairs(T.needy) do
			local wx, wy = loc(w)
			if w ~= unit and not w.isTransportedBy and wx and dist(ux, uy, wx, wy) <= 14 then
				local s = supplyNeed(w) * 10 - dist(ux, uy, wx, wy)
				if not bs or s > bs then bestW, bs = {x = wx, y = wy}, s end
			end
		end
		if bestW then add(bestW, 1, nil, "rifornimento a terra") return jobs end
	end
	if CFG.AUTO_SUPPORT and pr.transport then
		local pool = {}
		for _, s in ipairs(T.stranded) do
			if not s.isDead and not s.isTransportedBy and heliCanCarry(unit, s.baseStats.class)
				and safe(function() return unit:canTransport(s) end) ~= true then
				local sx, sy = loc(s)
				if sx then
					local sp = profile(s.baseStats)
					local stuck = sp.mobility <= 0 or s.baseStats.class == "Towed"
					if stuck or (slowTripOf and slowTripOf(s, sp, sx, sy)) then table.insert(pool, {x = sx, y = sy}) end
				end
			end
		end
		local g, gd = nearestOf(pool, ux, uy)
		if g and gd <= 12 then add(g, 1, nil, "carico unita'") end
	end
	return jobs
end

local function heliStep(unit, pr, failed)
	if not (pr.heli or pr.seaplane) or not pr.transform then return false end
	local id = unit.uniqueID
	local ux, uy = loc(unit)
	local refill = needsRefill(unit, pr)
	local hasPass = #passengersOf(unit) > 0
	if pr.landedForm then
		heliLandedFirst[id] = heliLandedFirst[id] or turnCount
		local age = turnCount - heliLandedFirst[id]
		if ux then
			local _, fr = landedRisk(unit, pr, ux, uy)
			if fr >= 1 then return heliGetUp(unit, pr, failed) end
		end
		local function stay(why)
			local k = tostring(id) .. ":stay:" .. turnCount
			if not failed[k] then
				failed[k] = true
				dbg("elicottero resta a terra:", id, why)
			end
			return false
		end
		if hasPass then
			if age < 2 then return stay("passeggeri a bordo") end
			return heliGetUp(unit, pr, failed)
		end
		if refill and #supplyPoints(unit) > 0 then
			local d = ux and nearestEnemyDist(ux, uy)
			if not (d and d <= 5 and not supplierAdjacent(unit)) then return stay("rifornimento in corso") end
		elseif age < 2 and ux and heliStayJob(unit, pr, ux, uy) then
			return stay("rifornisce / carica chi e' accanto")
		end
		return heliGetUp(unit, pr, failed)
	end
	heliLandedFirst[id] = nil

	if not ux or not CFG.AUTO_SUPPORT or not transformReady(unit, pr) then return false end
	if T.moved[id] and heliBlocksMove(pr) then return false end
	local jobs = heliJobs(unit, pr, ux, uy, refill, hasPass)
	local crit = refill and heliCritical(unit)
	local tmap, tmapLoaded
	local anyCand = false
	for _, job in ipairs(jobs) do
		local sp = job.t
		if dist(ux, uy, sp.x, sp.y) <= 16 then
			local cands = heliLandCandidates(unit, pr, sp, job.maxD, crit, job.standoff)
			if #cands > 0 then
				anyCand = true
				if not tmapLoaded then tmap = transformTiles(unit, pr) tmapLoaded = true end
				local tries = 0
				for _, c in ipairs(cands) do
					local here = c.x == ux and c.y == uy
					if (tmap and tmap[c.x .. "," .. c.y]) or here then
						if tries >= 3 then break end
						tries += 1
						dbg("elicottero: atterro su", c.x, c.y, "(" .. tostring(terrainAt(c.x, c.y)) .. ")", job.why, "vicino a", sp.x, sp.y,
							"rischio", ("%.2f"):format(c.frac))
						if heliTransform(unit, pr, failed, "land", c.x, c.y) then return true end
					end
				end
				local best = cands[1]
				local lkey = tostring(id) .. ":landmove:" .. best.x .. "," .. best.y .. ":" .. turnCount
				if not failed[lkey] and CFG.AUTO_MOVE and not (best.x == ux and best.y == uy) and safe(function() return unit:canMove() end) then
					local nodes, pf = getNodes(unit)
					local reachable = false
					for _, n in ipairs(nodes) do
						if n.x == best.x and n.y == best.y and not n.occupied and not claimed[n.x .. "," .. n.y] then reachable = true break end
					end
					if reachable and pf then
						failed[lkey] = true
						dbg("elicottero: mi sposto sul tile di atterraggio", best.x, best.y, "(" .. tostring(terrainAt(best.x, best.y)) .. ")", job.why)
						if sendMove(unit, pf, best.x, best.y, true) then
							T.moved[id] = true
							T.epoch += 1
							return true
						end
					end
				end
			end
		end
	end
	if not anyCand and #jobs > 0 then
		local nkey = tostring(id) .. ":nolandspot:" .. turnCount
		if not failed[nkey] then
			failed[nkey] = true
			dbg("elicottero: nessun tile valido e sicuro per posarsi (" .. tostring(jobs[1].why) .. "): terreno / unita' / fuoco nemico, resto in volo")
		end
	end
	return false
end

-- Valuta un tile di scarico per un passeggero: bersagli dentro la gittata utile (min/max, LOS e copertura le calcola
-- FiringRange) adesso o in arrivo, e rischio. Ritorna score, bersagliInGittata, inArrivo, rischio.
local function dropScore(p, pp, n)
	local pen, frac = riskPenalty(p, pp, n.x, n.y)
	local inNow, valNow, incoming = 0, 0, 0
	local covered = {}
	local rmax = 0
	for _, o in ipairs(pp.offense) do
		local r = type(o.w.range) == "table" and (tonumber(o.w.range[2]) or 1) or 1
		if r > rmax then rmax = r end
		-- scendere conta come muoversi (applyMovePenalty azzera la ricarica): le armi "non spara in movimento" non possono
		-- colpire subito, e l'arma deve essere davvero usabile (munizioni / ricarica)
		local fires = o.w.fireOnMove ~= false and safe(function() return p:weaponCanBeUsed(o.id) end) ~= false
		for _, t in ipairs(fires and targetsFrom(p, o, n.x, n.y) or {}) do
			if isEnemyOf(p, t) and not isBuilding(t) and not covered[t] and safe(function() return t:isRevealed() end) then
				covered[t] = true
				inNow += 1
				valNow += targetValue(t)
			end
		end
	end
	-- minacce che entreranno in gittata (anche memorie di posizioni): considera il loro movimento
	local reachSelf = rmax + ((pp.mobility > 0) and pp.mobility or 0)
	for _, th in ipairs(T.threats) do
		local d = dist(n.x, n.y, th.x, th.y)
		local thMob = th.stats and profile(th.stats).mobility or 0
		if d <= reachSelf + thMob + 1 then incoming += th.factor end
	end
	local dEn = nearestEnemyDist(n.x, n.y) or 10
	local cover = coverOf(n.terrain)
	local s = -pen - splashPenalty(p, pp, n.x, n.y, nil, false, 0) + valNow * 22 + math.min(incoming, 3) * 5
	if pp.spotter and not pp.ambusher then
		s += cover * 14 - math.abs(dEn - 6) * 0.5               -- spotter radio: dietro, in copertura
	elseif pp.ambusher then
		s += cover * 18 - math.abs(dEn - 5) * 1.5               -- imboscata sulla via di avvicinamento
	elseif pp.maxRange >= 4 then
		s += cover * 6 - math.abs(dEn - pp.maxRange) * 1.2       -- tiratore a distanza utile
	else
		s += (12 - dEn) * 1.0 + cover * 4                        -- attaccante di prima linea: vicino al fronte
	end
	return s, inNow, incoming, frac
end

-- scarico trasporti in base al ruolo del passeggero (sempre in gittata utile, mai in fuoco letale)
local function unloadStep(unit, pr, failed)
	local pass = passengersOf(unit)
	if #pass == 0 or not CFG.AUTO_SUPPORT then return false end
	if not safe(function() return unit:canUnload() end) then return false end
	local ux, uy = loc(unit)
	if not ux then return false end
	-- il trasporto stesso e' in pericolo di vita? (allora i passeggeri scendono per salvarsi)
	local _, carrierFrac = riskPenalty(unit, pr, ux, uy)
	local canMoveSelf = safe(function() return unit:canMove() end)
	local down = carrierDown(unit) -- mobility kill / senza carburante: tutti i passeggeri scendono
	for _, p in ipairs(pass) do
		if not p.isDead and p.baseStats then
			local pp = profile(p.baseStats)
			local armed = #pp.offense > 0
			local capt = pp.capturer and CFG.AUTO_CAPTURE and (armed or CFG.NONCOMBAT_CAPTURE)
			local key = unit.uniqueID .. ":unload:" .. tostring(p.uniqueID)
			if not failed[key] then
				-- SI SCARICA SOLO SE c'e' un motivo concreto da un tile adiacente:
				--  1) il passeggero puo' ATTACCARE un nemico da li' (gittata / visuale calcolate da FiringRange)
				--  2) e' un catturatore e il tile e' accanto (o vicino) a un punto da catturare / unita' neutrale
				--  3) il trasporto sta per essere distrutto e il tile e' sicuro
				-- Altrimenti resta a bordo: il trasporto prima va dove serve (non si scaricano tutti all'inizio del turno)
				local tiles = safe(function() return unit:getAdjacentMovement(p.baseStats) end)
				local cands = {}
				for _, n in ipairs(type(tiles) == "table" and tiles or {}) do
					if n.x and not n.occupied and not claimed[n.x .. "," .. n.y] then
						local s, inNow, incoming, frac = dropScore(p, pp, n)
						-- unita' radio (artiglieria): solo tiles FUORI dal fuoco diretto nemico, da cui un tiro radio e' confermato
						local radioAtk, radioSafe, radioSkip = nil, false, false
						if pp.radioWeapon and armed then
							local imm, later = exposure(p, n.x, n.y)
							if later > math.max(hpOf(p), 1) * 0.35 and carrierFrac < 1 then
								radioSkip = true -- mai dove puo' perdere piu' del 35% di vita (salvo trasporto in pericolo)
							else
								radioSafe = imm == 0 and later == 0
								radioAtk = bestAttackFrom(p, pp, n.x, n.y, false)
							end
						end
						if (frac < 1 or down) and not radioSkip then              -- mai dentro fuoco letale (salvo trasporto fuori uso)
							local value, reason
							if radioAtk then
								local lo = 1
								for _, o in ipairs(pp.offense) do
									local r1 = type(o.w.range) == "table" and tonumber(o.w.range[1]) or 1
									if r1 > lo then lo = r1 end
								end
								local dEn = nearestEnemyDist(n.x, n.y)
								value, reason = s + 100, "puo' attaccare (radio)"
								if radioSafe then value += 30 end
								if n.terrain == "Urban" or n.terrain == "Forest" or n.terrain == "Trench" then value += 15 end
								if dEn and dEn >= lo and dEn <= pp.maxRange then value += 10 end
							elseif not pp.radioWeapon and armed and inNow > 0 then
								value, reason = s + 100 + inNow * 10, "puo' attaccare"
							elseif capt then
								local g, gd = nearestOf(T.captureGoals, n.x, n.y)
								if g and gd == 1 then value, reason = s + 90, "accanto a un punto da catturare"
								elseif g and gd <= 2 and pp.mobility >= 2 then value, reason = s + 40, "vicino a un punto da catturare" end
							end
							-- il trasporto non puo' piu' avvicinarsi: scendono i mobili che da li' raggiungono il nemico in questo turno
							if not value and armed and not canMoveSelf and pp.mobility > 0 and not pp.radioWeapon then
								local dEn = nearestEnemyDist(n.x, n.y)
								if dEn and dEn <= pp.mobility + pp.maxRange then value, reason = s + 20, "raggiunge il nemico a piedi" end
							end
							if not value and down then value, reason = s, "il trasporto e' immobilizzato / senza carburante" end
							if not value and carrierFrac >= 1 then value, reason = s, "il trasporto e' in pericolo" end
							if value then
								-- gli edifici (Urban) sono la prima scelta: copertura forte e il passeggero ci puo' stare dentro
								if n.terrain == "Urban" then value += 25 end
								table.insert(cands, {n = n, value = value, reason = reason, urban = n.terrain == "Urban"})
							end
						end
					end
				end
				-- Ordine: Urban (se valido) -> altri tile. Se il piazzamento non viene confermato (es. il server rifiuta l'edificio) si prova
				-- un altro tile SOLO se da li' il passeggero puo' colpire un nemico; altrimenti resta nel trasporto.
				table.sort(cands, function(a, b) return a.value > b.value end)
				local tried = 0
				for _, cd in ipairs(cands) do
				local bestT, why = cd.n, cd.reason
				local tkey = key .. ":" .. bestT.x .. "," .. bestT.y
				if not failed[tkey] and tried < 3 and (tried == 0 or why:find("puo' attaccare", 1, true) ~= nil) then
					tried += 1
					dbg("scarico", p.uniqueID, "da", unit.uniqueID, "su", bestT.x, bestT.y, "(" .. why .. ")",
						"nemico a", nearestEnemyDist(bestT.x, bestT.y), "gittata passeggero", pp.maxRange)
					pcall(Socket.emit, "Transport", unit.uniqueID, p.uniqueID, bestT.x, bestT.y)
					local ok = ackWait(function() return #passengersOf(unit) < #pass or p.isTransportedBy == nil end, CFG.ACK_TIMEOUT * 2)
					if ok then
						posOverride[p.uniqueID] = {bestT.x, bestT.y}
						claimed[bestT.x .. "," .. bestT.y] = true
						T.unloaded[p.uniqueID] = true
						T.epoch += 1
						-- il passeggero deve essere davvero a terra (modello creato, fine animazione) prima di agire
						ackWait(function() return p.model ~= nil and not p:actionInQueue() end, CFG.SETTLE_TIMEOUT)
						settleAt(p, bestT.x, bestT.y, 3)
						T.moved[p.uniqueID] = true -- scendere conta come muoversi (niente cattura / armi che non sparano in movimento)
						-- subito dopo lo scarico spara a quello che e' a tiro (se puo': altrimenti niente)
						if armed and CFG.AUTO_ATTACK then
							ackWait(function() return p.isTransportedBy == nil and not p:actionInQueue() end, 1.5)
							if not p.isDead and safe(function() return p:canAttack() end) then
								local atk = bestAttackFrom(p, pp, bestT.x, bestT.y, true)
								if atk then
									local akey = p.uniqueID .. ":atk:" .. tostring(atk.target.uniqueID) .. ":" .. tostring(atk.o.id)
									if (failed[akey] or 0) < 3 then
										if not doAttack(p, atk) then failed[akey] = (failed[akey] or 0) + 1 end
									end
								end
							end
						end
						return true
					end
					failed[tkey] = true
					dbg("scarico non confermato su", bestT.x, bestT.y, cd.urban and "(edificio)" or "", "-> altro tile se puo' colpire, altrimenti resta a bordo")
				end
				end
				if tried > 0 then failed[key] = true end -- nessun piazzamento riuscito: il passeggero resta nel trasporto (per questo turno)
				-- nessun tile con un motivo valido: NON si segna come fallito, si rivaluta dopo che il trasporto si e' mosso
			end
		end
	end
	return false
end

-- imbarco: unita' senza tile liberi (artiglieria trainata, immobili, bloccate) salgono su un trasporto alleato vicino
local function boardStep(unit, pr, failed, canAtk, force)
	if not CFG.AUTO_SUPPORT or not CFG.AUTO_MOVE or not Pathfinding then return false end
	if pr.transport or pr.heli or unit.isTransportedBy then return false end
	if T.unloaded[unit.uniqueID] or T.boarded[unit.uniqueID] then return false end -- una sola salita per turno
	local cls = unit.baseStats.class
	if cls == "Building" or cls == "Fortification" then return false end
	-- chi sale: unita' bloccate / immobili / trainate / senza punti movimento, e la fanteria lenta lontana dal nemico
	-- che deve fare molta strada (il trasporto la porta al fronte molto piu' in fretta)
	local ux0, uy0 = loc(unit)
	if not ux0 then return false end
	local stranded, slowTrip = false, false
	do
		local mp = safe(function() return unit:get("movePoints") end) or 1
		stranded = force or pr.mobility <= 0 or cls == "Towed" or mp <= 0
		if not stranded then slowTrip = slowTripOf(unit, pr, ux0, uy0) end
	end
	if not stranded and not slowTrip then return false end
	local key = unit.uniqueID .. ":board"
	if failed[key] then return false end
	if not safe(function() return unit:canMove() end) then return false end
	local ux, uy = loc(unit)
	if not ux then return false end
	-- se da qui ha qualcosa da colpire resta a sparare (l'artiglieria trainata e' utile dov'e')
	if canAtk and #pr.offense > 0 and bestAttackFrom(unit, pr, ux, uy, false) then return false end
	local nodes, pf = getNodes(unit)
	if not pf then return false end
	local free, trans, transC = 0, nil, nil
	for _, n in ipairs(nodes) do
		if not n.occupied and not n.transport and not claimed[n.x .. "," .. n.y] and (n.x ~= ux or n.y ~= uy) then free += 1 end
	end
	-- IMPORTANTE: i nodi con un trasporto sono "occupati" e il Pathfinding NON li mette in node_list (solo in node_map):
	-- si cerca ogni trasporto alleato e si guarda il suo nodo nella mappa (n.transport lo imposta il gioco: alleato + canTransport)
	for _, c in ipairs(T.units) do
		if c ~= unit and not c.isDead and not c.isTransportedBy and not posOverride[c.uniqueID] and not carrierUnusable(c) then
			local cp = profile(c.baseStats)
			if cp.transport and (stranded or cp.mobility > pr.mobility) then
				local cx, cy = realLoc(c)
				local n = cx and safe(function() return pf:getNode(cx, cy) end)
				if type(n) == "table" and n.transport and safe(function() return c:canTransport(unit) end) then
					if not trans or (n.moveCost or 99) < (trans.moveCost or 99) then trans, transC = n, c end
				end
			end
		end
	end
	-- il gioco accetta il passo sul tile di un trasporto anche con 0 punti movimento (step.transport): se il Pathfinding non
	-- ha il nodo ma il trasporto e' adiacente e puo' caricarmi, si manda il Move diretto sul suo tile
	local direct
	if not trans then
		for _, c in ipairs(T.units) do
			if c ~= unit and not c.isDead and not c.isTransportedBy and not posOverride[c.uniqueID] and not carrierUnusable(c) then
				local cp = profile(c.baseStats)
				local cx, cy = realLoc(c)
				if cp.transport and cx and dist(ux, uy, cx, cy) == 1 and safe(function() return c:canTransport(unit) end) then
					direct = {x = cx, y = cy}
					transC = c
					break
				end
			end
		end
	end
	if not trans and not direct then return false end
	if trans and (stranded and not slowTrip and free > 0 and not force and pr.mobility > 0 and cls ~= "Towed") then
		return false
	end
	-- IL CARICO NON E' UN MOVE: il client del gioco (click su un trasporto alleato) emette Transport(idTrasporto, idPasseggero),
	-- senza percorso: e' il server a spostare il passeggero sul tile del trasporto. Un Move verso quel tile veniva trattato come
	-- movimento normale (consumava i punti movimento senza salire). Condizioni del client: il passeggero puo' muoversi, il tile
	-- del trasporto e' fra i tile raggiungibili (nodo con transport) e carrier:canTransport(passeggero).
	local tx, ty = (trans or direct).x, (trans or direct).y
	dbg("imbarco", unit.uniqueID, "su", transC.uniqueID, "(" .. tx .. "," .. ty .. ")", direct and "(adiacente)" or "")
	local m0 = safe(function() return unit:get("moveActions") end) or 0
	local p0 = safe(function() return unit:get("movePoints") end) or 0
	local ok = pcall(Socket.emit, "Transport", transC.uniqueID, unit.uniqueID)
	if ok and ackWait(function()
		return unit.isTransportedBy ~= nil
			or (safe(function() return unit:get("moveActions") end) or 0) < m0
			or (safe(function() return unit:get("movePoints") end) or 0) ~= p0
	end, CFG.ACK_TIMEOUT * 2) then
		ackWait(function() return unit.isTransportedBy ~= nil end, CFG.ACK_TIMEOUT * 2)
		if unit.isTransportedBy ~= nil then
			posOverride[unit.uniqueID] = nil
			claimed[tx .. "," .. ty] = nil
			T.boarded[unit.uniqueID] = true
			T.moved[unit.uniqueID] = true
			T.epoch += 1
			return true
		end
		dbg("imbarco: il server ha risposto ma l'unita' non risulta a bordo", unit.uniqueID, "azioni", m0, "->", safe(function() return unit:get("moveActions") end))
	end
	failed[key] = true
	return false
end

-- ===================== PRODUZIONE =====================
-- Strategia: 1) bisogni essenziali (rifornitori / ambulanze / catturatori / contraerea) subito, 2) UNITA' PESANTI (prezzo alto):
-- si risparmia una parte dell'incasso e appena si puo' si compra la piu' efficace contro il nemico visto, 3) con il resto si
-- producono in massa unita' economiche ed efficienti. Le unita' comprate nel turno contano subito (niente 4 camion uguali).
local prod = {lastEnd = nil, income = 0, start = 0, bought = {}, slots = 0, pot = 0}

local function prodBegin()
	local t = myTix()
	if prod.lastEnd then
		local gain = t - prod.lastEnd
		if gain > 0 then prod.income = prod.income > 0 and (prod.income * 0.5 + gain * 0.5) or gain end
	end
	prod.start = t
	prod.bought = {}
	-- SALVADANAIO per l'unita' migliore: ogni turno una quota dell'incasso viene messa da parte (niente nei primi turni: prima serve
	-- una linea di base; poi 30%, e 45% con un esercito consolidato). Il resto compra in massa unita' economiche. Il salvadanaio non
	-- supera mai i tix che ho e si svuota quando compro l'unita' pesante.
	do
		local combatN = 0
		for _, u in ipairs(T.units) do
			local up = profile(u.baseStats)
			if #up.offense > 0 and up.mobility > 0 and not up.transport then combatN += 1 end
		end
		local share = combatN < 5 and 0 or (combatN < 8 and 0.3 or 0.45)
		local gain = prod.lastEnd and math.max(t - prod.lastEnd, 0) or 0
		prod.pot = math.min((prod.pot or 0) + gain * share, t)
	end
	-- posti di produzione liberi nel turno: ogni produttore compra al massimo tante unita' quante azioni di attacco ha
	-- (la sede centrale 2, gli avamposti 1): con tanti soldi e pochi posti conviene comprare unita' costose
	prod.slots = 0
	for _, u in ipairs(T.units) do
		if #profile(u.baseStats).builds > 0 then
			prod.slots += math.max(tonumber(safe(function() return u:get("attackActions") end)) or 1, 1)
		end
	end
end

local function prodEnd()
	prod.lastEnd = myTix()
end

-- tutte le mie unita' mobili / combattenti (edifici esclusi) + quelle gia' comprate in questo turno
local function ownedStats()
	local list = {}
	for _, u in ipairs(T.units) do
		local c = u.baseStats.class
		if c ~= "Building" and c ~= "Fortification" then list[#list + 1] = u.baseStats end
	end
	for _, st in ipairs(prod.bought) do list[#list + 1] = st end
	return list
end

-- COMPOSIZIONE DEL CAMPO per la produzione: lista {st, pr, w, group} (pesi che sommano a 1). Mescola i nemici realmente visti /
-- ricordati di recente (T.foeList, peso proporzionale alla loro presenza) con un'IPOTESI DI BASE ricavata dal negozio (che tipi
-- esistono: fanteria / corazzati / veicoli / aria / fortificazioni), tanto piu' pesante quanto MENO si e' visto: con poche
-- informazioni si compra "generalista", non l'unita' col danno massimo. Se si sono visti almeno 3 nemici e un gruppo non c'e'
-- (corazzati, veicoli, aria) la sua quota di base cala (resta un po': possono arrivare).
local curMix, curRef = nil, {armor = nil, foot = nil, hasArty = false}
local PRIOR_MASS = {foot = 0.45, armor = 0.25, vehicle = 0.15, air = 0.10, fort = 0.05}

local function fieldMix(items)
	local comp = T.comp
	local seenW = comp.total
	local alpha = seenW / (seenW + 3)            -- 0 = niente visto ... -> 1 = molto visto
	local mix = {}
	if seenW > 0 then
		for _, f in ipairs(T.foeList) do
			table.insert(mix, {st = f.st, pr = f.pr, w = alpha * f.w / seenW, group = f.group})
		end
	end
	local groups = {}
	local hasArty = false
	local bestArmor, bestFoot
	for _, it in ipairs(items) do
		if it.class ~= "Building" then
			local ip = profile(it)
			local g = foeGroup(it, ip)
			groups[g] = groups[g] or {}
			table.insert(groups[g], {st = it, pr = ip, group = g})
			if ip.radioWeapon then hasArty = true end
			if g == "armor" and (not bestArmor or (it.armor or 0) > (bestArmor.armor or 0)) then bestArmor = it end
			if g == "foot" and #ip.offense > 0 and (not bestFoot or (it.health or 0) > (bestFoot.health or 0)) then bestFoot = it end
		end
	end
	local mass = 0
	local gm = {}
	for g in pairs(groups) do
		local m = PRIOR_MASS[g] or 0.05
		if seenW >= 3 and (g == "armor" or g == "vehicle" or g == "air") and (comp[g] or 0) == 0 then m *= 0.4 end
		gm[g] = m
		mass += m
	end
	if mass > 0 then
		for g, list in pairs(groups) do
			local gw = gm[g] / mass * (1 - alpha)
			for _, e in ipairs(list) do
				table.insert(mix, {st = e.st, pr = e.pr, w = gw / #list, group = g})
			end
		end
	end
	-- riferimenti per riconoscere gli specialisti anti-carro: corazza (la mia / nemica vista / negozio), fanteria (la piu' vista / del negozio)
	local refFoot
	for _, f in ipairs(T.foeList) do
		if f.group == "foot" and (not refFoot or f.w > refFoot.w) then refFoot = f end
	end
	curMix = mix
	curRef = {armor = T.armorRef or bestArmor, foot = (refFoot and refFoot.st) or bestFoot, hasArty = hasArty}
end

-- efficacia grezza (senza prezzo): quanto danno UTILE fa l'unita' in produzione ai nemici del campo (e quanto ne prende).
-- Il danno oltre la vita del bersaglio e' sprecato (un colpo da 150 su un fante da 60 vale 60, e in piu' si spreca): niente piu'
-- unita' pesanti anti-carro contro soli fanti.
local function rawEff(item, ipr)
	if not curMix then return 0 end
	local sumOff, sumDef, wsum = 0, 0, 0
	for _, f in ipairs(curMix) do
		local es = f.st
		local hpE = math.max(es.health or 1, 1)
		local dmg = bestDmgVs(ipr, es)
		local useful = math.min(dmg, hpE) / hpE
		local waste = dmg > hpE and (dmg - hpE) / dmg or 0
		local off = useful * (1 - 0.6 * waste)
		local def = 0
		for _, o in ipairs(f.pr.offense) do
			def = math.max(def, effDmg(o.w, item) / math.max(item.health or 1, 1))
		end
		sumOff += f.w * off
		sumDef += f.w * math.min(def, 1.5)
		wsum += f.w
	end
	if wsum <= 0 then return 0 end
	-- efficacia = danno utile fatto, ridotto dalla fragilita' (danno subito in rapporto alla propria vita) come DIVISORE e non come
	-- sottrazione: sottraendo, le unita' economiche (poca vita -> molto danno subito in proporzione) finivano a punteggio <= 0
	-- prima ancora del confronto con il prezzo e non venivano mai prodotte
	return (sumOff / wsum) / (1 + 0.5 * (sumDef / wsum)) * 100
end

-- specialista anti-carro: fa danno serio ai corazzati (>= 25% della loro vita per colpo) ma contro la fanteria o spreca
-- (colpo molto oltre la vita) o rende poco rispetto a come rende contro i corazzati
local function atSpecialist(st, pr)
	if #pr.offense == 0 or pr.isAir then return false end
	local ra, rf = curRef.armor, curRef.foot
	if not ra or not rf then return false end
	local vsA = bestDmgVs(pr, ra) / math.max(ra.health or 1, 1)
	local vsF = bestDmgVs(pr, rf) / math.max(rf.health or 1, 1)
	return vsA >= 0.25 and (vsF >= 1.3 or vsF < vsA * 0.6)
end

-- fattore per gli specialisti anti-carro in base ai corazzati davvero visti (nessun corazzato: penalita' forte; tanti: nessuna,
-- anzi un piccolo bonus) e tetto al loro numero se i corazzati sono pochi
local function atFactor(st, pr, atOwned, combat)
	if not atSpecialist(st, pr) then return 1 end
	local comp = T.comp
	local share = comp.total >= 2 and (comp.armor + 0.5 * comp.vehicle) / comp.total or nil
	local k = share and math.clamp(0.25 + 2 * share, 0.25, 1.15) or 0.7
	if (not share or share < 0.3) and atOwned >= math.max(1, math.floor(combat * 0.25)) then k *= 0.3 end
	return k
end

-- radio: quanti spotter (miei + alleati) e quante armi che hanno bisogno di radio (artiglieria) ho gia'
local function radioState(owned)
	local spot, arty = T.allySpotters or 0, 0
	for _, st in ipairs(owned) do
		local up = profile(st)
		if up.spotter then spot += 1 end
		if up.radioWeapon then arty += 1 end
	end
	return spot, arty
end

-- punteggio "economico" (efficacia per costo + bisogni REALI del campo). Ritorna punteggio, bisogno essenziale?
local function itemScore(item, ipr, owned)
	local price = math.max(unitValue(item), 10)
	local comp = T.comp
	local s = rawEff(item, ipr) / (price ^ 0.85) -- quasi "efficacia per tix": le unita' economiche competono davvero con le costose
	local need = false

	local capUnits, aaUnits, objs = 0, 0, #T.captureGoals
	local sup, med, combat, same, sameClass = 0, 0, 0, 0, 0
	local carriers, foot, slow, atOwned = 0, 0, 0, 0
	local baseLine, fuelN = 0, 0   -- baseLine: combattenti mobili NON artiglieria (la linea che protegge l'artiglieria); fuelN: unita' che consumano carburante
	local spot, arty = radioState(owned)
	for _, st in ipairs(owned) do
		local up = profile(st)
		if up.transport then carriers += 1 end
		if (st.class == "Infantry" or st.class == "Towed") and #up.offense > 0 then foot += 1 end
		if not up.transport and #up.offense > 0 and (st.class == "Towed" or up.mobility <= 1 or up.noTurret) then slow += 1 end
		if up.capturer then capUnits += 1 end
		if up.aa then aaUnits += 1 end
		if #up.offense > 0 then combat += 1 end
		if #up.offense > 0 and not up.radioWeapon and up.mobility > 0 and not up.transport then baseLine += 1 end
		if (st.fuel or 0) > 0 and (up.heli or up.isAir or st.class == "Vehicle") then fuelN += 1 end
		if atSpecialist(st, up) then atOwned += 1 end
		-- rifornitori / ambulanze MOBILI (HQ e depositi sono edifici e non contano: non seguono l'esercito)
		if up.supplier and #up.offense == 0 and up.mobility > 0 then sup += 1 end
		if up.medic and #up.offense == 0 and up.mobility > 0 then med += 1 end
		if st.id == item.id then same += 1 end
		if st.class == item.class and #up.offense > 0 and up.mobility > 0 and not up.transport then sameClass += 1 end
	end
	if ipr.capturer and #ipr.offense > 0 and objs > capUnits then s += 12 + 6 * (objs - capUnits) need = true end

	-- anti-carro specializzato: solo se i corazzati ci sono davvero (altrimenti penalizzato e con un tetto al numero)
	if s > 0 then s *= atFactor(item, ipr, atOwned, combat) end

	-- prima una LINEA SOLIDA: finche' ci sono pochi combattenti le unita' da combattimento efficaci pesano di piu'.
	-- Il supporto aspetta SOLO se non c'e' un bisogno concreto (feriti / a secco / armi radio senza spotter)
	local nNeedSup, nWound = #T.needSupply, #T.wounded
	local concrete = combat >= 2 and (nNeedSup > 0 or nWound > 0)
	local isSupportOnly = #ipr.offense == 0 and (ipr.supplier or ipr.medic or ipr.transport)
	if combat < 3 and isSupportOnly and not (concrete and not ipr.transport) then s = 0 need = false end
	if combat < 8 and #ipr.offense > 0 and ipr.mobility > 0 and not ipr.transport and s > 0 then s *= 1.0 + 0.35 * (1 - combat / 8) end

	-- rifornitori: crescono con il bisogno reale (unita' a corto di munizioni / carburante). Contano solo quelli ATTIVI (con
	-- scorte): uno vuoto non rifornisce nessuno. Tetto: al massimo 1 ogni 3 combattenti.
	local emptySup = 0
	for _, u in ipairs(T.units) do
		local up = profile(u.baseStats)
		if up.supplier and #up.offense == 0 and up.mobility > 0 and safe(function() return u:isMissingAmmo() end) then emptySup += 1 end
	end
	sup = math.max(0, sup - emptySup)
	if ipr.supplier and #ipr.offense == 0 and ipr.mobility > 0 then
		-- SOGLIA MINIMA di rifornitori ATTIVI (con scorte): almeno 1 con un esercito in campo (3+ combattenti), 2 con un esercito
		-- grande (8+), tanti consumatori di carburante (4+ elicotteri / aerei / veicoli) o unita' lontane dai punti fissi (HQ / depositi);
		-- 3 con 14+ combattenti. Piu' i rifornitori in proporzione all'esercito (1 ogni 6) e al bisogno reale (unita' a secco)
		local farFromBase = 0
		do
			local fixed = {}
			for _, b in ipairs(T.allyBuildings) do
				if not b.e.isDead and b.e.baseStats and profile(b.e.baseStats).supplier then fixed[#fixed + 1] = b end
			end
			if #fixed > 0 then
				for _, u in ipairs(T.units) do
					local up = profile(u.baseStats)
					local ux, uy = loc(u)
					if ux and #up.offense > 0 and up.mobility > 0 and not up.transport then
						local _, d = nearestOf(fixed, ux, uy)
						if d and d > 10 then farFromBase += 1 end
					end
				end
			end
		end
		local minSup = combat >= 3 and 1 or 0
		if combat >= 8 or fuelN >= 4 or farFromBase >= 3 then minSup = 2 end
		if combat >= 14 then minSup = 3 end
		local capSup = math.max(1, math.ceil(combat / 3), minSup)
		local wantSup = math.max(minSup, combat >= 5 and math.ceil(combat / 6) or 0)
		if nNeedSup > 0 and combat >= 2 then wantSup = math.max(wantSup, math.min(capSup, math.ceil(nNeedSup / 2))) end
		if farFromBase >= 2 then wantSup = math.max(wantSup, math.min(capSup, math.ceil(farFromBase / 4))) end
		if wantSup == 0 or sup >= capSup then s = 0 need = false
		elseif sup >= wantSup then s *= 0.3
		else
			s = math.max(s, 0) + 16 + 8 * (wantSup - sup) + 3 * math.min(nNeedSup, 6) + (sup < minSup and 10 or 0)
			-- a parita' di bisogno: il piu' economico, di terra (gli elicotteri cargo servono anche da trasporto / lontano dal fronte di terra)
			s -= price / 30
			if ipr.heli then s -= 3 end
			need = sup < minSup or nNeedSup > 0 or combat >= 5
		end
	end
	-- ambulanze: crescono con i feriti (vita < 60%). Tetto: al massimo 1 ogni 4 combattenti
	if ipr.medic and #ipr.offense == 0 and ipr.mobility > 0 then
		local capMed = math.max(1, math.ceil(combat / 4))
		local wantMed = combat >= 6 and math.max(1, math.ceil(combat / 10)) or 0
		if nWound > 0 and combat >= 2 then wantMed = math.max(wantMed, math.min(capMed, math.ceil(nWound / 2))) end
		if wantMed == 0 or med >= capMed then s = 0 need = false
		elseif med >= wantMed then s *= 0.3
		else
			s = math.max(s, 0) + 20 + 8 * (wantMed - med) + 3 * math.min(nWound, 6)
			need = true
		end
	end

	-- trasporti / carrier: pochi (uno ogni ~4 fanti), mai prima di avere i fanti da portare. SBLOCCO: senza nessun trasporto ATTIVO
	-- ma con unita' lente / trainate / fanteria o obiettivi lontani da raggiungere (o troppi combattenti senza un modo rapido di
	-- muoversi) se ne produce almeno uno (priorita' alta: meglio che lasciare soldi e posti di produzione inutilizzati)
	if ipr.transport then
		local activeCar = 0
		for _, u in ipairs(T.units) do
			local uc = u.baseStats.class
			if uc ~= "Building" and uc ~= "Fortification" and profile(u.baseStats).transport and not carrierDown(u) then activeCar += 1 end
		end
		for _, st in ipairs(prod.bought) do if profile(st).transport then activeCar += 1 end end
		if T.frontFar == nil then
			T.frontFar = false
			if T.homeX then
				local best
				for _, list in ipairs({T.visible, T.ghosts, T.captureGoals}) do
					for _, g in ipairs(list) do
						local d = dist(T.homeX, T.homeY, g.x, g.y)
						if not best or d < best then best = d end
					end
				end
				T.frontFar = best ~= nil and best > 14
			end
		end
		local capC = math.min(2, math.max(math.ceil(slow / 2), math.floor(foot / 4)))
		local mobileCarrier = ipr.mobility > 0 and item.class ~= "Fortification" and item.class ~= "Building" -- (bunker / edifici con posti non sono trasporti)
		local wantFirst = mobileCarrier and activeCar == 0 and (slow >= 1 or foot >= 3 or T.frontFar or combat >= 6)
		if wantFirst then
			local pri = 14 + (T.frontFar and 6 or 0) + math.min(slow, 3) * 3 + (myTix() >= price * 3 and 6 or 0) - price / 25
			if ipr.heli then pri *= 0.7 end               -- gli elicotteri si posano solo su pochi terreni: meglio un mezzo di terra
			if #ipr.offense > 0 then pri *= 0.9 end
			s = math.max(s, 0) + math.max(pri, 4)
			need = true
		elseif need then
			-- gia' un bisogno essenziale (es. cargo che e' anche rifornitore): resta
		elseif carriers >= capC or (slow < 1 and foot < 4) then s = 0 need = false
		elseif #ipr.offense > 0 then s *= 0.6 end
	end

	-- RADIO: l'artiglieria / le armi radio sparano solo con uno spotter. Armi radio e nessuno spotter (miei o alleati) -> lo
	-- spotter viene PRIMA. Servono anche contro nemici trincerati / in copertura / a lunga gittata / fortificazioni (se il negozio
	-- ha artiglieria). Con gia' abbastanza spotter non se ne producono altri; niente altra artiglieria senza uno spotter.
	local dug = comp.covered + comp.fort + comp.long
	local needSpot = arty > 0 and math.max(1, math.ceil(arty / 2)) or (combat >= 6 and 1 or 0)
	if dug >= 2 and combat >= 4 and curRef.hasArty then needSpot = math.max(needSpot, 1) end
	needSpot = math.min(needSpot, 2)
	if ipr.spotter then
		if spot >= needSpot then s *= 0.2
		elseif arty > 0 and spot == 0 then s = math.max(s, 0) + 45 need = true
		elseif dug >= 2 and combat >= 4 and curRef.hasArty then s = math.max(s, 0) + 22 need = true
		else s = math.max(s, 0) + 12 end
	end
	if ipr.radioWeapon and not ipr.spotter then
		-- ARTIGLIERIA (mortai, cannoni / obici, razzi, carri con cannone HE "Case"): serve prima una LINEA DI BASE (4+ combattenti
		-- non artiglieria che la proteggono), almeno uno spotter (mio o alleato: senza radio non spara) e un motivo nella
		-- composizione nemica (trincerati / in copertura / fortificazioni / lunga gittata / artiglieria / gruppi fermi). Tetto: 1 pezzo
		-- ogni 3 combattenti di linea e al massimo 2 per spotter. Se non e' giustificata il punteggio crolla (non e' mai zero:
		-- niente blocchi se e' l'unica scelta)
		local fixed = comp.covered + comp.fort + comp.arty + comp.radio + comp.long
		local reason = fixed + comp.foot * 0.4
		local capArty = math.max(1, math.floor(baseLine / 3))
		if spot == 0 then s *= 0.03
		elseif baseLine < 4 or arty >= capArty or arty >= spot * 2 then s *= 0.08
		elseif reason < 2 then s *= 0.2
		else s = math.max(s, 0) + 6 + 2 * math.min(reason, 5) end
	end

	-- contraerea: solo se si e' visto qualcosa che vola (altrimenti poco utile)
	if ipr.aa then
		if comp.air >= 0.6 and comp.air > aaUnits then s = math.max(s, 0) + 25 need = true
		elseif comp.air == 0 then s *= 0.5 end
	end
	-- DIVERSITA' (unita' da combattimento): la fanteria economica vinceva sempre il confronto efficacia / prezzo e l'esercito era
	-- fatto di copie dello stesso fante. Ora: penalita' forte per ogni copia, tetto di copie dello stesso modello (oltre il tetto il
	-- punteggio crolla ma non va a zero: se e' l'unica scelta si compra lo stesso), penalita' per la quota della stessa CLASSE
	-- nell'esercito e bonus per un modello / una classe che non ho ancora
	if #ipr.offense > 0 and ipr.mobility > 0 and not ipr.transport then
		local capSame = math.max(2, math.ceil(combat * 0.3))
		if same >= capSame then s *= 0.12 else s *= 0.7 ^ same end
		if combat >= 3 then
			s *= math.max(0.35, 1.1 - 0.75 * (sameClass / math.max(combat, 1)))
			if same == 0 then s *= 1.3 end
			if sameClass == 0 then s *= 1.2 end
		end
	else
		s *= 0.85 ^ same
	end
	return s, need
end

-- sceglie cosa produrre adesso (o nil). Ordine: bisogni essenziali -> unita' pesante -> massa economica (sopra la riserva)
local function pickItem(unit, b, items)
	local tix = myTix() - CFG.BUILD_RESERVE
	local owned = ownedStats()
	fieldMix(items) -- composizione del campo (nemici visti / ricordati + ipotesi di base dal negozio) per questa scelta

	-- fascia pesante = prezzo >= HEAVY_RATIO del combattente piu' caro in vendita da questo produttore
	local info, maxP = {}, 0
	for _, it in ipairs(items) do
		local ip = profile(it)
		local price = unitValue(it)
		local combatant = #ip.offense > 0 and ip.mobility > 0 and not ip.transport
		info[it] = {pr = ip, price = price, combatant = combatant}
		if combatant and price > maxP then maxP = price end
	end
	local heavyMin = maxP * CFG.HEAVY_RATIO
	local spotNow, artyNow = radioState(owned)  -- (artiglieria / armi radio: non e' una scelta "pesante" se non c'e' lo spotter / la linea di base)
	local nCombat, nHeavy, baseLineN = 0, 0, 0
	for _, st in ipairs(owned) do
		local sp = profile(st)
		if #sp.offense > 0 and sp.mobility > 0 and not sp.radioWeapon and not sp.transport then baseLineN += 1 end
		if #sp.offense > 0 and sp.mobility > 0 then
			nCombat += 1
			if maxP > 0 and unitValue(st) >= heavyMin then nHeavy += 1 end
		end
	end
	-- non tutto pesante: al massimo HEAVY_SHARE dell'esercito (almeno una unita' pesante).
	-- Se pero' i soldi bastano per un pesante in OGNI posto di produzione rimasto, il limite si allarga al 60%: sprecare
	-- posti con unita' economiche quando si e' ricchi e' uno spreco (i posti sono pochi, i soldi si accumulano), ma non sparisce
	local slotsLeft = math.max(prod.slots, 1)
	local rich = maxP > 0 and tix >= slotsLeft * heavyMin * 1.2
	-- ricco: il limite si allarga (60% invece di HEAVY_SHARE) ma NON sparisce: almeno il 40% dell'esercito resta economico,
	-- altrimenti con tanti soldi si compravano solo pesanti e le unita' economiche non comparivano mai
	local heavyShare = rich and math.max(CFG.HEAVY_SHARE, 0.6) or CFG.HEAVY_SHARE
	local heavyAllowed = maxP > 0 and nHeavy < math.max(1, math.floor((nCombat + 1) * heavyShare))

	local function affordable(it)
		return safe(function() return it:canAfford(tix, unit, b.id) end) == true
	end
	-- artiglieria consentita come scelta "pesante" / di massa: spotter + linea di base + motivo nella composizione + tetto di pezzi
	local artyOK
	do
		local cmp = T.comp
		local reason = cmp.covered + cmp.fort + cmp.arty + cmp.radio + cmp.long + cmp.foot * 0.4
		artyOK = spotNow > 0 and baseLineN >= 4 and reason >= 2 and artyNow < math.max(1, math.floor(baseLineN / 3)) and artyNow < spotNow * 2
	end

	-- 1) bisogni essenziali (rifornitori, ambulanze, catturatori, contraerea)
	local bestNeed, bns
	local scores = {}
	for _, it in ipairs(items) do
		local sc, need = itemScore(it, info[it].pr, owned)
		scores[it] = sc
		if need and sc > 0 and affordable(it) and (not bns or sc > bns) then bestNeed, bns = it, sc end
	end
	if bestNeed then return bestNeed end

	-- 2) unita' pesante: la piu' efficace contro il nemico tra quelle raggiungibili a breve (se nessuna, la piu' economica)
	local heavy, hs, cheapestHeavy
	if heavyAllowed then
		local inc = prod.income > 0 and prod.income or prod.start * 0.3
		local reach = tix + inc * 4
		local atOwned, combatOwned = 0, 0
		for _, st in ipairs(owned) do
			local sp = profile(st)
			if #sp.offense > 0 then combatOwned += 1 end
			if atSpecialist(st, sp) then atOwned += 1 end
		end
		for _, it in ipairs(items) do
			local i = info[it]
			if i.combatant and i.price >= heavyMin and not (i.pr.radioWeapon and not i.pr.spotter and not artyOK) then
				-- efficacia sul campo reale (danno utile) e limite agli specialisti anti-carro senza corazzati: un pesante che
				-- non serve a niente (raw <= 0) non e' mai una scelta, nemmeno come "il piu' economico"
				local same = 0
				for _, st in ipairs(owned) do if st.id == it.id then same += 1 end end
				local raw = rawEff(it, i.pr) * atFactor(it, i.pr, atOwned, combatOwned) * 0.8 ^ same
				if raw > 0 then
					if not cheapestHeavy or i.price < info[cheapestHeavy].price then cheapestHeavy = it end
					if i.price <= reach and (not hs or raw > hs) then heavy, hs = it, raw end
				end
			end
		end
		-- nessun pesante a portata di pochi turni: si compra solo massa (altrimenti si risparmierebbe per sempre)
		if not heavy and cheapestHeavy and info[cheapestHeavy].price <= tix + inc * 8 then heavy = cheapestHeavy end
	end
	local floorTix = 0
	if heavy then
		if affordable(heavy) then return heavy end
		local hp = info[heavy].price
		local inc = prod.income > 0 and prod.income or prod.start * 0.3
		if hp - tix <= inc * 2 or rich then
			floorTix = hp                                                   -- manca poco: si risparmia tutto per il pesante
		else
			floorTix = math.min(hp, prod.pot or 0) -- salvadanaio: una quota dell'incasso messa da parte turno dopo turno
		end
	end

	if nCombat < 6 and not rich then floorTix = 0 end -- esercito piccolo: prima la linea di base, niente risparmio per il pesante

	-- 3) massa: unita' economiche ed efficienti con quello che avanza sopra la riserva (niente pesanti oltre il limite)
	local best, bs
	for _, it in ipairs(items) do
		local i = info[it]
		local heavyTier = i.combatant and i.price >= heavyMin and not (i.pr.radioWeapon and not i.pr.spotter and not artyOK)
		local sc = scores[it]
		-- mentre si risparmia per il pesante si preferiscono le unita' da combattimento ECONOMICHE (piu' unita' in campo per tix)
		if heavy and i.combatant and not heavyTier then sc = sc * (1 + 0.5 * math.max(0, 1 - i.price / math.max(heavyMin, 1))) end
		local artyBlocked = i.pr.radioWeapon and not i.pr.spotter and not artyOK
		if sc > 0 and not artyBlocked and (not heavyTier or heavyAllowed) and tix - i.price >= floorTix and affordable(it) and (not bs or sc > bs) then
			best, bs = it, sc
		end
	end
	return best
end

-- pericolo di un tile di nascita per l'unita' st: danno atteso dalle minacce note (visibili / ricordate, con il loro movimento) in
-- rapporto alla vita. Serve a non far nascere unita' fragili dentro una zona di fuoco o un'imboscata nota
local function spawnDanger(st, x, y)
	local hp = math.max(st.health or 1, 1)
	local sum = 0
	for _, th in ipairs(T.threats) do
		local d = dist(x, y, th.x, th.y)
		local top = 0
		for _, tw in ipairs(th.weapons) do
			if d <= tw.reach then top = math.max(top, effDmg(tw.w, st)) end
		end
		sum += top * th.factor
	end
	return sum * 0.6 / hp
end

local function produceStep(unit, pr, failed, maxBuys)
	if not CFG.AUTO_BUILD or not ShopItems or #pr.builds == 0 then return false end
	local did = false
	local why = "nessuna azione di produzione"
	-- Le azioni di attacco dell'HQ sono i posti di produzione E anche quelle del suo Supply / cura. Producendo per primo
	-- l'HQ finiva le azioni e non poteva piu' rifornire / curare chi arrivava (camion a secco, unita' ferite): se un'unita'
	-- bisognosa e' abbastanza vicina da raggiungerlo in questo turno, si tiene libera UNA azione.
	local reserve = 0
	if #pr.support > 0 and CFG.AUTO_SUPPORT then
		local hx, hy = loc(unit)
		for _, w in ipairs(T.needy) do
			local wx, wy = loc(w)
			if hx and wx and w ~= unit and not w.isTransportedBy then
				local wm = profile(w.baseStats).mobility
				if dist(hx, hy, wx, wy) <= math.max(wm, 1) * math.max(w.baseStats.movesPerTurn or 1, 1) + 2 then reserve = 1 break end
			end
		end
	end
	for _, b in ipairs(pr.builds) do
		for _ = 1, maxBuys or 6 do
			if not (alive and running) or unit.isDead then break end
			why = "azione di attacco tenuta libera per il rifornimento"
			if reserve > 0 and (tonumber(safe(function() return unit:get("attackActions") end)) or 1) <= reserve then break end
			why = "arma di produzione in cooldown / senza munizioni (azioni finite)"
			local rw = safe(function() return unit:getWeapon(b.id) end)
			if not rw or (tonumber(rw.cooldown) or 0) ~= 0 or (tonumber(rw.ammo) or 0) <= 0 then break end
			why = "nessun oggetto in vendita"
			local items = safe(function() return ShopItems:getFiltered("#MAIN", unit.baseStats, b.id) end)
			if type(items) ~= "table" or #items == 0 then break end
			why = "niente da comprare (soldi / riserva / punteggi)"
			local best = pickItem(unit, b, items)
			if not best then break end
			why = "nessun tile di nascita libero"
			local nodes = safe(function() return unit:getSpawnNodes(b.w, best) end)
			local tile, td
			local intoCarrier = false
			local goal = nearestOf(T.captureGoals, loc(unit)) -- il fronte: obiettivo o nemico piu' vicino
			local ux, uy = loc(unit)
			local ref = nearestOf(T.visible, ux, uy) or goal
			local bpr = profile(best)
			local rear = #bpr.offense == 0 and (bpr.supplier or bpr.medic) -- rifornitori / ambulanze nascono nel lato sicuro
			-- tile di nascita SICURO: fuori dalle zone di fuoco note (peso forte per le unita' fragili / di valore), il piu' vicino al
			-- fronte fra quelli sicuri. Se un mio punto di cattura e' sotto attacco ("disperato") nasce il piu' vicino a quel punto.
			-- Se ogni tile e' letale e non c'e' un punto da difendere non si compra (i soldi restano per il turno dopo), salvo
			-- esercito quasi inesistente
			local desperate = #T.pointsThreat > 0
			local mobileN = 0
			for _, u in ipairs(T.units) do
				local up = profile(u.baseStats)
				if #up.offense > 0 and up.mobility > 0 then mobileN += 1 end
			end
			local smallArmy = mobileN < 3
			local dw = (best.class == "Infantry" or best.class == "Towed") and 40 or 60
			for _, n in ipairs(type(nodes) == "table" and nodes or {}) do
				if n.x and not n.occupied and not claimed[n.x .. "," .. n.y] then
					local danger = spawnDanger(best, n.x, n.y)
					local d = ref and dist(n.x, n.y, ref.x, ref.y) or 0
					local sc
					if rear then sc = -d + danger * dw
					elseif desperate then
						local tp = nearestOf(T.pointsThreat, n.x, n.y)
						sc = (tp and dist(n.x, n.y, tp.x, tp.y) or d) + danger * 8
					else sc = d * 0.5 + danger * dw end
					if (danger < 1 or desperate or smallArmy) and (not td or sc < td) then tile, td = n, sc end
				end
			end
			-- fanteria / trainati: se il fronte e' lontano si comprano DIRETTAMENTE dentro un trasporto vuoto adiacente (taxi)
			if ref and (best.class == "Infantry" or best.class == "Towed") and dist(ux, uy, ref.x, ref.y) > 10 then
				for _, c in ipairs(T.units) do
					if c ~= unit and not c.isDead and profile(c.baseStats).transport
						and safe(function() return c:canShopInto(unit, best) end) == true then
						local cx, cy = loc(c)
						if cx and dist(ux, uy, cx, cy) == 1 then
							tile, intoCarrier = {x = cx, y = cy}, true
							break
						end
					end
				end
			end
			if not tile then break end
			why = "acquisto gia' fallito"
			local key = unit.uniqueID .. ":build:" .. tostring(best.id) .. ":" .. turnCount .. ":" .. #prod.bought
			if failed[key] then break end
			local tix0 = myTix()
			dbg("produco", best.name or best.id, "prezzo", unitValue(best), "su", tile.x, tile.y, "tix", tix0, "posti", prod.slots,
				intoCarrier and "(dentro il trasporto)" or "")
			local res = safe(function() return Socket.fetch("CreateEntity", unit.uniqueID, b.id, best.id, tile.x, tile.y) end)
			if res == "success" then
				did = true
				why = "ok"
				table.insert(prod.bought, best)
				prod.slots = math.max(prod.slots - 1, 0)
				if not intoCarrier then claimed[tile.x .. "," .. tile.y] = true end
				T.epoch += 1
				-- aspetta che i tix si aggiornino (altrimenti si ricalcola il budget con il saldo vecchio)
				ackWait(function() return myTix() < tix0 end, 1.0)
				prod.pot = math.max(0, math.min(prod.pot or 0, myTix())) -- il salvadanaio non puo' superare i tix rimasti (pesante comprato: si svuota)
			else
				failed[key] = true
				why = "il server ha rifiutato l'acquisto"
				break
			end
		end
	end
	if not did then dbg("produttore", unit.uniqueID, "fermo:", why) end
	return did
end

-- ===================== TURNO DI UNA UNITA =====================
-- perche' non spara: stato di ogni arma (usabile / cooldown / munizioni / bersagli visti) per il log
local function whyNoAttack(unit, pr, x, y)
	local parts = {}
	for _, o in ipairs(pr.offense) do
		local rw = safe(function() return unit:getWeapon(o.id) end)
		local ts = targetsFrom(unit, o, x, y)
		local en, rev = 0, 0
		for _, t in ipairs(ts) do
			if isEnemyOf(unit, t) and not isBuilding(t) then
				en += 1
				if safe(function() return t:isRevealed() end) then rev += 1 end
			end
		end
		table.insert(parts, ("%s[usabile=%s cd=%s ammo=%s noFireMove=%s bersagli=%d nemici=%d visibili=%d]"):format(
			tostring(o.id), tostring(safe(function() return unit:weaponCanBeUsed(o.id) end)), tostring(rw and rw.cooldown),
			tostring(rw and rw.ammo), tostring(o.w.fireOnMove == false), #ts, en, rev))
	end
	return table.concat(parts, " ")
end

-- Se puo' restare (bunker / trincea / guarnigione) non si muove, salvo costrizione, niente munizioni o ordine piu' importante
local function noUsableAmmo(unit, pr)
	if #pr.offense == 0 then return false end
	for _, o in ipairs(pr.offense) do
		local rw = safe(function() return unit:getWeapon(o.id) end)
		if rw and (tonumber(rw.ammo) or 0) > 0 then return false end
	end
	return true
end

local function mustLeaveFort(unit, pr, ux, uy)
	local id = unit.uniqueID
	if T.rescue[id] or T.defend[id] then return true end           -- ordine tattico piu' importante
	if T.reserved[id] and CFG.AUTO_CAPTURE then return true end     -- catturatore riservato
	if pr.heli then return true end
	local _, frac = riskPenalty(unit, pr, ux, uy)
	if frac >= 1 then return true end                                -- il nemico lo costringe a lasciare la posizione
	if outOfAmmo(unit, pr) and #supplyPoints(unit) > 0 then return true end -- niente munizioni e c'e' dove andare
	return false
end

-- ---- cedere il passo: una mia unita' che blocca un rifornitore / medico si sposta di lato; un alleato non mio no (evidenziato) ----
local function entitiesAt(x, y)
	local list = {}
	for _, e in pairs(Entity.entities) do
		if not e.isDead and e.baseStats and not isBuilding(e) and not e.isTransportedBy then
			local ex, ey = loc(e)
			if ex == x and ey == y then table.insert(list, e) end
		end
	end
	return list
end

local function yieldStep(unit, pr, goal, ux, uy, failed)
	if not CFG.AUTO_MOVE or not Pathfinding then return false end
	local gd = goal and dist(ux, uy, goal.x, goal.y) or nil
	if gd and gd <= 1 then return false end
	for _, off in ipairs(ADJ4) do
		local nx, ny = ux + off[1], uy + off[2]
		if not goal or dist(nx, ny, goal.x, goal.y) < gd then
			for _, b in ipairs(entitiesAt(nx, ny)) do
				if b ~= unit and safe(function() return b:isAlliedWith(unit) end) then
					local bname = b.baseStats.displayName or b.baseStats.name or tostring(b.uniqueID)
					if not safe(function() return b:isLocalPlayer() end) then
						-- alleato NON mio: non posso muoverlo. Lo segnalo con un ping sul suo tile (sistema di comunicazione del gioco)
						signal("block:" .. tostring(b.uniqueID), "alleato che blocca: " .. tostring(bname),
								{{kind = "ping", x = nx, y = ny}, {kind = "move", x = nx, y = ny}})
						dbg("percorso bloccato da alleato:", bname, "a", nx, ny)
						setStatus("Bloccato da alleato: " .. tostring(bname))
					else
						local bkey = "yield:" .. tostring(b.uniqueID) .. ":" .. turnCount
						local bpr = profile(b.baseStats)
						local role = T.role[b.uniqueID]
						if not failed[bkey] and safe(function() return b:canMove() end)
							and not (role and role.kind == "hold") and not isFortified(b) and not T.reserved[b.uniqueID] then
							failed[bkey] = true -- un solo tentativo per turno per ogni unita'
							-- se da dov'e' puo' ancora sparare, resta li'
							local keeps = safe(function() return b:canAttack() end) and #bpr.offense > 0 and bestAttackFrom(b, bpr, nx, ny, false)
							if not keeps then
								local nodes, pf = getNodes(b)
								local bestN, bp
								for _, n in ipairs(nodes) do
									if pf and not n.occupied and not n.transport and not claimed[n.x .. "," .. n.y] and dist(n.x, n.y, nx, ny) == 1
										and not (n.x == ux and n.y == uy) then
										local pen = riskPenalty(b, bpr, n.x, n.y)
										-- di lato, non sul passaggio del rifornitore (lontano dalla meta e dal rifornitore)
										local sc = pen - (goal and dist(n.x, n.y, goal.x, goal.y) or 0) * 0.1 - dist(n.x, n.y, ux, uy) * 0.1
										if not bp or sc < bp then bestN, bp = n, sc end
									end
								end
								if bestN then
									T.yieldFrom[nx .. "," .. ny] = true
									dbg("cedo il passo:", bname, "da", nx, ny, "a", bestN.x, bestN.y, "per", unit.uniqueID)
									if sendMove(b, pf, bestN.x, bestN.y, false) then
										T.moved[b.uniqueID] = true
										T.epoch += 1
										return true
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return false
end

-- ritorna true se ha fatto almeno un'azione. Ordine: servizi (elicottero / scarico / imbarco) -> cattura (prima di muoversi)
-- -> cura/rifornimento -> ATTACCO dal tile attuale (se un nemico e' a tiro non si muove prima) -> movimento -> (ripete dal nuovo tile)
local function playUnit(unit, failed)
	local acted = false
	for _ = 1, 8 do
		if not (alive and running) or unit.isDead or unit.isTransportedBy then break end
		local pr = profile(unit.baseStats) -- puo' cambiare dopo Get Up / atterraggio
		local canMove, canAtk = hasActions(unit)
		local rawCanMove = safe(function() return unit:canMove() end)
		local rawCanAtk = safe(function() return unit:canAttack() end)
		local did = false
		local landed = unit.baseStats.class == "HelicopterLanded"

		-- servizi: elicotteri (Get Up / atterraggio) e scarico trasporti
		if CFG.AUTO_SUPPORT then
			-- un elicottero posato con passeggeri li scarica per primo (il decollo viene dopo)
			if unit.baseStats.class == "HelicopterLanded" and unloadStep(unit, pr, failed) then acted, did = true, true end
			if not did and heliStep(unit, pr, failed) then acted, did = true, true end
			if not did and unloadStep(unit, pr, failed) then acted, did = true, true end
		end

		-- niente azioni utili (0 movimento, niente attacchi): salta subito senza sprecare tempo
		if not did and not (canMove or canAtk or rawCanMove or rawCanAtk) then break end

		-- cattura PRIMA di muoversi (solo movimento + azione Capture: mai sparare ai punti)
		if not did and not landed and rawCanMove then
			local key = unit.uniqueID .. ":cap"
			if not failed[key] then
				local res = tryCapture(unit, pr)
				if res then acted, did = true, true
				elseif res == false then failed[key] = true end
			end
		end

		-- cura / rifornimento dal tile attuale
		if not did and CFG.AUTO_SUPPORT and #pr.support > 0 and rawCanAtk then
			local ux, uy = loc(unit)
			local sup = ux and bestSupportFrom(unit, pr, ux, uy)
			if sup then
				local key = unit.uniqueID .. ":sup:" .. tostring(sup.target.uniqueID)
				if not failed[key] then
					if doSupport(unit, sup) then acted, did = true, true else failed[key] = true end
				end
			end
		end

		-- ATTACCO dal tile attuale: se un nemico e' gia' a tiro spara e NON si muove prima.
		-- Solo dopo aver ucciso / finito i bersagli va dove voleva andare.
		if not did and canAtk and not landed then
			local ux, uy = loc(unit)
			local afterMove = T.moved[unit.uniqueID] == true
			local atk = ux and bestAttackFrom(unit, pr, ux, uy, afterMove)
			if not atk and afterMove and ux and not T.fogWait[unit.uniqueID] and #pr.offense > 0 then
				-- appena arrivata la nebbia di guerra / la visibilita' si aggiorna con un attimo di ritardo: un solo secondo di attesa e riprova
				local nd = nearestEnemyDist(ux, uy)
				if nd and nd <= pr.maxRange + 1 then
					T.fogWait[unit.uniqueID] = true
					task.wait(0.8)
					atk = bestAttackFrom(unit, pr, ux, uy, afterMove)
				end
			end
			if not atk and afterMove and ux and #pr.offense > 0 then
				local nd = nearestEnemyDist(ux, uy)
				if nd and nd <= pr.maxRange then
					local usable = #usableOffense(unit, pr, afterMove)
					dbg("nessun attacco", unit.uniqueID, "nemico a", nd, "armi usabili", usable, "pos", ux, uy, "reale", realLoc(unit), whyNoAttack(unit, pr, ux, uy))
				end
			end
			if atk then
				local key = unit.uniqueID .. ":atk:" .. tostring(atk.target.uniqueID) .. ":" .. tostring(atk.o.id)
				if (failed[key] or 0) < 3 then
					if doAttack(unit, atk) then
						acted, did = true, true
					else
						-- nessuna conferma: riprova (massimo 3 volte) invece di rinunciare per tutto il turno
						failed[key] = (failed[key] or 0) + 1
						did = true
						task.wait(0.25)
					end
				end
			end
		end

		-- imbarco su un trasporto se non ha tile liberi
		if not did and canMove and not landed and not T.moved[unit.uniqueID] then
			local okB, resB = pcall(boardStep, unit, pr, failed, canAtk)
			if not okB then dbg("errore imbarco", tostring(resB)) elseif resB then acted, did = true, true end
		end

		-- movimento: confronta "restare" con ogni tile raggiungibile (gittata, ambush, copertura, obiettivo, multi-mossa)
		if not did and canMove and Pathfinding and not landed and not (pr.heli and T.transformed and T.transformed[unit.uniqueID]) then -- Cumbersome: dopo il decollo niente movimento
			local ux, uy = loc(unit)
			local hold = false
			if ux then
				local role = T.role[unit.uniqueID]
				if ((role and role.fort) or isFortified(unit)) and not holdReleased(true) then
					hold = not mustLeaveFort(unit, pr, ux, uy)
				end
			end
			-- Cumbersome con un nemico che sta per entrare in gittata: resta in postazione (spara lui per primo dal turno dopo) invece di
			-- muoversi e perdere il tiro. Si muove se e' in fuoco letale o se lo stallo dura troppo
			if not hold and ux and pr.cumbersome and not T.aggr and canAtk and #usableOffense(unit, pr, false) > 0 then
				local rec, rd = nearestOf(T.visible, ux, uy)
				if rec then
					local em = profile(rec.stats).mobility
					local _, frac = riskPenalty(unit, pr, ux, uy)
					local stall = turnCount - lastEngageTurn - 1
					if rd > pr.maxRange and rd <= pr.maxRange + em + 1 and frac < 1 and stall < 3 then
						hold = true
						dbg("postazione (Cumbersome): aspetto il nemico", unit.uniqueID, "a", rd, "gittata", pr.maxRange)
					end
				end
			end
			if not hold then
				local goal = ux and goalFor(unit, pr, ux, uy)
				if goal and goal.ally and not goal.ally.isDead then
					local an = goal.ally.baseStats and (goal.ally.baseStats.displayName or goal.ally.baseStats.name) or goal.ally.uniqueID
					-- richiesta di rifornimento a un alleato NON mio: "Need help" (CommWheel) sul tile di chi ha bisogno
					local ax, ay = loc(goal.ally)
						signal("supply:" .. tostring(goal.ally.uniqueID), "rifornimento da alleato: " .. tostring(an),
							{{kind = "help", x = ux, y = uy}, {kind = "ping", x = ax or ux, y = ay or uy}})
					dbg("rifornimento richiesto da alleato:", an)
					setStatus("Rifornimento da alleato: " .. tostring(an))
				end
				local wantsYield = goal and (goal.kind == "refill" or goal.kind == "support") or pr.supplier or pr.medic
				local nodes, pf = getNodes(unit)
				if pf and ux then
					-- tile realmente raggiungibili (non occupati, non gia' presi da un'altra mia unita')
					local reachable = 0
					for _, n in ipairs(nodes) do
						if not n.occupied and not claimed[n.x .. "," .. n.y] and (n.x ~= ux or n.y ~= uy) then reachable += 1 end
					end
					if reachable == 0 then
						noMove[unit.uniqueID] = turnSerial -- 0 tile: non riprova inutilmente
						-- senza tile liberi prova a salire su un trasporto vicino invece di restare bloccata
						if not T.moved[unit.uniqueID] then
							local okB, resB = pcall(boardStep, unit, pr, failed, canAtk, true)
							if not okB then dbg("errore imbarco", tostring(resB)) elseif resB then acted, did = true, true end
						end
						if not did and wantsYield then
							local okY, resY = pcall(yieldStep, unit, pr, goal, ux, uy, failed)
							if not okY then dbg("errore cedo il passo", tostring(resY)) elseif resY then noMove[unit.uniqueID] = nil acted, did = true, true end
						end
					elseif goal or #nodes > 0 then
						local field = goal and walkField(unit, pr, goal, ux, uy)
						local route = goal and not field and routeTo(unit, pr, goal, ux, uy)
						local plan = planMove(unit, pr, nodes, goal, canAtk, route, field)
						local stayChosen = false
						for _, cand in ipairs(plan) do
							if cand.stay then
								dbg("resta", unit.uniqueID, goal and goal.kind or "nessuna-meta")
								stayChosen = true
								break
							end -- il migliore e' restare qui: niente spostamento
							local key = unit.uniqueID .. ":mv:" .. cand.x .. "," .. cand.y
							if not failed[key] then
								dbg("muovo", unit.uniqueID, "->", cand.x, cand.y, goal and goal.kind or "-")
								local carrier = pr.transport and #passengersOf(unit) > 0
								local settle = carrier or (goal and goal.kind == "pickup")
								if sendMove(unit, pf, cand.x, cand.y, settle) then
									local h = visited[unit.uniqueID] or {}
									table.insert(h, cand.x .. "," .. cand.y)
									if #h > 6 then table.remove(h, 1) end
									visited[unit.uniqueID] = h
									T.moved[unit.uniqueID] = true
									acted, did = true, true
									break
								else
									if pr.heli and T.floated and T.floated[unit.uniqueID] and not T.moved[unit.uniqueID] and not heliNoMoveLearned then
										heliNoMoveLearned = true
										dbg("elicottero: il gioco non permette di muoversi dopo il decollo, d'ora in poi decolla e basta")
									end
									failed[key] = true
								end
							end
						end
						-- il rifornitore / medico resta fermo a 2-3 tile dalla meta: forse una mia unita' gli blocca il passaggio
						if stayChosen and not did and wantsYield and goal and (goal.kind == "refill" or goal.kind == "support") then
							local okY, resY = pcall(yieldStep, unit, pr, goal, ux, uy, failed)
							if not okY then dbg("errore cedo il passo", tostring(resY)) elseif resY then acted, did = true, true end
						end
					end
				end
			end
		end

		if not did then break end
		-- scaglionamento minimo fra un comando e il successivo (nessuna attesa di animazioni)
		stagger()
	end
	return acted
end

-- ultimo controllo prima di passare il turno: a unita' ferme e animazioni finite (posizioni e visibilita' aggiornate)
-- ogni unita' che puo' ancora sparare e ha un nemico a tiro spara. Ripara i colpi persi per lag / animazioni in ritardo.
local function attackSweep(failed)
	if not CFG.AUTO_ATTACK then return false end
	waitIdle(CFG.SETTLE_TIMEOUT)
	local fired = false
	for _, u in ipairs(myUnits()) do
		if not (alive and running) then return fired end
		local pr = profile(u.baseStats)
		if #pr.offense > 0 and not u.isDead and u.baseStats.class ~= "HelicopterLanded" then
			for _ = 1, 3 do
				if u.isDead or not safe(function() return u:canAttack() end) then break end
				posOverride[u.uniqueID] = nil
				local ux, uy = realLoc(u)
				if not ux then break end
				local atk = bestAttackFrom(u, pr, ux, uy, false)
				if not atk then break end
				local key = u.uniqueID .. ":atk:" .. tostring(atk.target.uniqueID) .. ":sweep"
				if (failed[key] or 0) >= 2 then break end
				dbg("attacco (controllo finale)", u.uniqueID, "->", atk.target.uniqueID)
				if doAttack(u, atk) then
					fired = true
					T.epoch += 1
				else
					failed[key] = (failed[key] or 0) + 1
					task.wait(0.3)
				end
				stagger()
			end
		end
	end
	return fired
end

-- ordine di gioco: trasporti e ricognitori, poi esche, tiratori, artiglieria, supporti.
-- Chi e' gia' adiacente a un punto catturabile gioca per primo (la cattura deve precedere ogni movimento).
local function unitPriority(unit)
	local pr = profile(unit.baseStats)
	local k = 20
	if CFG.AUTO_CAPTURE and pr.capturer and not T.moved[unit.uniqueID] and captureReady(unit, pr) then k = 1
	elseif T.hasCarrier and not T.moved[unit.uniqueID] and not pr.transport and not pr.heli
		and (unit.baseStats.class == "Infantry" or unit.baseStats.class == "Towed") and #pr.offense > 0 then
		k = 3 -- possibili passeggeri: salgono PRIMA che i trasporti partano (taxi)
	elseif pr.transport then k = 5
	elseif pr.spotter or (pr.isAir and #pr.offense == 0) then k = 10
	elseif isBait(unit) then k = 12
	elseif pr.radioWeapon then k = 30
	elseif #pr.offense == 0 and #pr.support > 0 then k = 40 end
	return k + pr.value / 1000
end

-- ULTIMA RETE: se l'intero esercito non ha fatto nulla, ogni unita' armata prova con la logica piu' semplice possibile
-- (spara se ha un bersaglio, altrimenti si avvicina al nemico / punto piu' vicino, o esplora). Niente percorsi, niente taxi.
local function fallbackPlay(unit)
	if unit.isDead or unit.isTransportedBy then return false end
	local pr = profile(unit.baseStats)
	if #pr.offense == 0 or pr.heli or unit.baseStats.class == "HelicopterLanded" then return false end
	local role = T.role[unit.uniqueID]
	if (role and role.kind == "hold") or isFortified(unit) then return false end
	posOverride[unit.uniqueID] = nil
	local ux, uy = realLoc(unit)
	if not ux then return false end
	waitReady(unit, 3)
	if safe(function() return unit:canAttack() end) and CFG.AUTO_ATTACK then
		local atk = bestAttackFrom(unit, pr, ux, uy, false)
		if atk and doAttack(unit, atk) then return true end
	end
	if not (CFG.AUTO_MOVE and safe(function() return unit:canMove() end)) or not Pathfinding then return false end
	local goal = nearestOf(T.visible, ux, uy) or nearestOf(T.ghosts, ux, uy)
	if not goal and (pr.capturer or #pr.offense > 0) then goal = nearestOf(T.captureGoals, ux, uy) end
	local nodes, pf = getNodes(unit)
	if not pf then return false end
	local best, bd
	for _, n in ipairs(nodes) do
		if not n.occupied and not n.transport and not claimed[n.x .. "," .. n.y] and (n.x ~= ux or n.y ~= uy) then
			local d
			if goal then d = dist(n.x, n.y, goal.x, goal.y)
			elseif T.homeX then d = -dist(n.x, n.y, T.homeX, T.homeY)  -- niente meta: si allontana dalla base per esplorare
			else d = 0 end
			if not bd or d < bd then best, bd = n, d end
		end
	end
	if not best then return false end
	local cur = goal and dist(ux, uy, goal.x, goal.y) or (T.homeX and -dist(ux, uy, T.homeX, T.homeY)) or 0
	if bd >= cur then return false end -- nessun tile migliore di dove sta
	dbg("rete di sicurezza: muovo", unit.uniqueID, "->", best.x, best.y)
	if sendMove(unit, pf, best.x, best.y, true) then
		T.moved[unit.uniqueID] = true
		T.epoch += 1
		return true
	end
	return false
end

local function playTurn()
	ensureIdentity()
	local failedKeys = {}
	local serial = turnSerial

	setStatus("Il mio turno...")
	-- a inizio turno aspetta al massimo BUSY_WAIT le animazioni del nemico (poi parte comunque)
	if CFG.BUSY_WAIT > 0 then
		local t0 = os.clock()
		while alive and running and anyBusy() and os.clock() - t0 < CFG.BUSY_WAIT do task.wait() end
	end
	if CFG.TURN_START_DELAY > 0 then task.wait(CFG.TURN_START_DELAY) end
	-- il server puo' dare le azioni di inizio turno con un attimo di ritardo: aspetta che almeno una unita' possa agire
	ackWait(function()
		for _, u in ipairs(myUnits()) do
			if safe(function() return u:canMove() or u:canAttack() end) then return true end
		end
		return false
	end, 1.5)
	beginTurn() -- cache del turno: minacce, memoria, riserve di cattura, soccorsi, difese, ruoli

	-- produzione prima di tutto: le unita' nuove giocano nelle passate successive
	if CFG.AUTO_BUILD then
		prodBegin()
		local before = #myUnits()
		-- TUTTI i produttori a turno: prima il primo (per uniqueID) spendeva tutto l'incasso e gli altri restavano fermi. Ora ogni
		-- giro ogni produttore compra UNA unita' (chi ne ha comprate meno va per primo, a parita' parte uno diverso ogni turno); un
		-- produttore che non compra piu' (azioni / soldi / niente da comprare) esce dal giro, finche' nessuno compra piu'
		local builders = {}
		for _, u in ipairs(T.units) do
			local pr = profile(u.baseStats)
			if #pr.builds > 0 then table.insert(builders, {u = u, pr = pr, n = 0, done = false}) end
		end
		for gi = 1, 8 do
			local active = {}
			for i, e in ipairs(builders) do
				if not e.done then e.rot = (i + turnCount) % math.max(#builders, 1) table.insert(active, e) end
			end
			if #active == 0 then break end
			table.sort(active, function(a, b)
				if a.n ~= b.n then return a.n < b.n end
				return a.rot < b.rot
			end)
			local boughtRound = false
			for _, e in ipairs(active) do
				if not (alive and running) then return end
				setStatus("Produzione...")
				local okP, bought = pcall(produceStep, e.u, e.pr, failedKeys, 1)
				if okP and bought then
					e.n += 1
					boughtRound = true
				else
					e.done = true
					if not okP then dbg("errore produzione", tostring(bought)) end
				end
			end
			if not boughtRound then break end
		end
		if #builders > 1 then
			local parts = {}
			for _, e in ipairs(builders) do parts[#parts + 1] = tostring(e.u.uniqueID) .. "=" .. e.n end
			dbg("produzione per produttore:", table.concat(parts, " "))
		end
		prodEnd()
		-- le unita' appena comprate compaiono (modello caricato) con un attimo di ritardo: aspetta che ci siano tutte
		if #prod.bought > 0 then
			ackWait(function() return #myUnits() >= before + #prod.bought end, 2.5)
		end
	end

	-- passate: dalla seconda in poi rivaluta solo le unita' che hanno agito o se qualcosa e' cambiato (epoch).
	-- Dopo le passate un controllo finale (attackSweep) spara dove i colpi si erano persi; se ha sparato si rigioca.
	-- Ritorna true se qualcuno ha agito, false se nessuno, nil se il turno e' finito / lo script e' stato fermato.
	local function runRounds()
		local anyActed = false
		for round = 1, 3 do
			local idleAt = {}   -- uniqueID -> epoch in cui non aveva niente da fare
			for pass = 1, 12 do
				if not (alive and running) or turnSerial ~= serial and not myTurn() then return nil end
				for k in pairs(noMove) do noMove[k] = nil end -- tile liberati / trasporti arrivati: rivaluta chi non aveva dove andare
				local actedAny = false
				local units = myUnits()
				T.units = units
				local prio = {}
				for _, u in ipairs(units) do prio[u] = unitPriority(u) end
				table.sort(units, function(a, b) return prio[a] < prio[b] end)
				for _, u in ipairs(units) do
					if not (alive and running) then return nil end
					if idleAt[u.uniqueID] ~= T.epoch then
						local canMove, canAtk = hasActions(u)
						local pr = profile(u.baseStats)
						local special = pr.heli or pr.transport or #pr.support > 0
						if canMove or canAtk or (special and CFG.AUTO_SUPPORT) then
							setStatus(("Unità %s (passata %d)"):format(tostring(u.baseStats.displayName or u.baseStats.name or u.uniqueID), pass))
							local okU, resU = pcall(playUnit, u, failedKeys)
							if not okU then
								warn("[AI] errore unità " .. tostring(u.uniqueID) .. ": " .. tostring(resU))
								setStatus("Errore unità: " .. tostring(resU))
								idleAt[u.uniqueID] = T.epoch
							elseif resU then
								actedAny = true
								anyActed = true
							else
								idleAt[u.uniqueID] = T.epoch   -- niente da fare: non rivalutarla finche' non cambia qualcosa
							end
						else
							idleAt[u.uniqueID] = T.epoch      -- 0 movimento e niente attacchi: saltata subito
						end
					end
				end
				if not actedAny then break end
			end
			if not (alive and running) then return nil end
			if not attackSweep(failedKeys) then break end
			anyActed = true
		end
		return anyActed
	end

	local acted = runRounds()
	if acted == nil then return end

	-- GUARDIA: se NESSUNA unita' ha fatto niente ma ce ne sono che potrebbero agire, non si regala il turno al nemico.
	-- 1) pausa e nuovo giro (il server puo' non aver ancora ridato le azioni di inizio turno), 2) modalita' aggressiva
	-- (rischio ridotto, avvicinamento piu' forte), 3) rete di sicurezza con la logica semplice.
	local attempt = 0
	while not acted and alive and running and attempt < 3 do
		local able = {}
		for _, u in ipairs(myUnits()) do
			local pr = profile(u.baseStats)
			local role = T.role[u.uniqueID]
			if (#pr.offense > 0 or pr.capturer) and not (role and role.kind == "hold") and not isFortified(u)
				and (safe(function() return u:canMove() end) or safe(function() return u:canAttack() end)) then
				able[#able + 1] = u
			end
		end
		if #able == 0 then break end
		attempt += 1
		dbg("nessuna unita' ha agito ma", #able, "potrebbero: riprovo, tentativo", attempt)
		setStatus(("Nessuna azione: riprovo (%d)"):format(attempt))
		task.wait(attempt == 1 and 1.0 or 0.3)
		for k in pairs(failedKeys) do failedKeys[k] = nil end
		T.epoch += 1
		if attempt >= 2 then T.aggr = true end
		acted = runRounds()
		if acted == nil then return end
		if not acted and attempt >= 3 then
			for _, u in ipairs(able) do
				if not (alive and running) then return end
				local okF, resF = pcall(fallbackPlay, u)
				if not okF then dbg("errore rete di sicurezza", tostring(resF)) elseif resF then acted = true end
				stagger()
			end
		end
	end
	T.aggr = false

	do
		local nm = 0
		for _ in pairs(T.moved) do nm += 1 end
		dbg("riepilogo turno:", #myUnits(), "unita'", nm, "mosse", T.nAttacks or 0, "attacchi", "nemici visibili", #T.visible)
	end
	if CFG.AUTO_SKIP and alive and running then
		setStatus("Turno finito: skip")
		dbg("EndTurn")
		-- niente attesa delle animazioni: il server non le richiede
		pcall(Event.invoke, "EndTurn")
	end
end

-- ===================== LOOP PRINCIPALE =====================
local function mainLoop()
	while alive do
		ensureIdentity()
		if running and Socket and Event and Entity then
			if myTurn() then
				-- una volta per turno (o ogni 6s se non riceviamo gli eventi di turno)
				local fresh = turnSerial ~= lastPlayedSerial
				if fresh or os.clock() - lastPlayedAt > 6 then
					lastPlayedSerial = turnSerial
					local ok, err = pcall(playTurn)
					if not ok then warn("[AI] errore:", err) end
					lastPlayedAt = os.clock()
				end
				setStatus("In attesa...")
			else
				local n = #myUnits()
				if n == 0 then
					setStatus("Nessuna mia unità trovata")
				else
					setStatus(("Non è il mio turno (turno: %s, io: %s, unità: %d)"):format(tostring(curTeam), tostring(myTeamId()), n))
				end
			end
		end
		task.wait(0.15)
	end
end

if #missing > 0 then setStatus("Moduli mancanti: " .. table.concat(missing, ",")) end
task.spawn(mainLoop)
print("[AI] Auto Tactics AI v5.26 caricato")
end

local okRun, errRun = xpcall(startLogic, debug.traceback)
if not okRun then
	warn("[AI] errore all'avvio:\n" .. tostring(errRun))
	setStatus("Errore: " .. tostring(errRun):match("^[^\n]+") )
end

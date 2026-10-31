# Translation review (2026-10-31)

A native Russian speaker found literal translations, such as «Работа» (a job) for the exercise work phase.
One reviewer per language rechecked every app string, the App Store listing and the screenshot captions for
meaning and idiom, using same-language fitness apps, CrossFit and coaching sites, and Apple's own localized
terms. Proposals were applied centrally (`Localizable.xcstrings`, `Scripts/store_listings.py`,
`Scripts/store_captions.py`) and checked for format specifiers, plural categories and store limits.

The shared "Done" key had three meanings that need different words or grammatical gender in several languages.
It is now three entries: `Done` (the button), `finish.title` (the big word after a workout) and
`round.finished` (a finished round in the round list).

## Spanish (es)

- Register: tú (informal imperative: Elige, Toca, Descansa), as used by Spanish fitness apps and CrossFit media such as Vitónica
- Glossary: work phase: Trabajo; rest phase: Descanso; recovery (descriptive): recuperación; round: ronda; time cap: tiempo límite; get ready: Prepárate; preset: preajuste; haptics: vibración; sound muted: Sonido silenciado; mute: silenciar; pause / resume / reset: Pausar / Reanudar / Reiniciar; set (strength): serie; workout: entrenamiento; countdown: cuenta atrás (Spain) / cuenta regresiva (Mexico); UI avoids both; mode names: EMOM, AMRAP, DESCANSO, INTERVALOS; start: Empezar; go again: Repetir; done: Listo; beep: pitido; cue: aviso
- Done split: button "OK", finish "¡Listo!", round "Hecha"
- Changed: 1 app strings, listing fields ['keywords'], captions ['emom', 'modes']
  - `Work elapsed`: "Trabajo transcurrido" → "Tiempo de trabajo" (VoiceOver label for the count-up clock during a set in Rest mode; 'Trabajo transcurrido' is a calque that reads like elapsed labour. 'Tiempo de trabajo' is the natural phrase and shorter.)
- Open concerns:
  - Kept 'Trabajo' for the work phase. Unlike Russian, Spanish fitness usage ('20 segundos de trabajo y 10 de descanso') uses trabajo in the exercise sense. Apple itself differs by region (es-ES 'Ejercicio', LatAm 'Esfuerzo'), so neither Apple term is neutral.
  - 'Ready' = 'Preparado' is masculine; acceptable as a status label, but 'Listo' was not used because it already translates 'Done'.
  - 'Done' = 'Listo' is shared by a button, the big completion word and a finished round in the round list. 'Hecha' would suit the round list better, but one key cannot carry both.
  - Keywords: replaced Spain-only 'entreno' with 'regresiva' so 'cuenta regresiva' (Mexico) matches together with 'cuenta atrás' (Spain). 97 characters.
  - Caption 'modes': 'Cada temporizador.' was a calque and 18 characters; 'Cuatro modos.' is accurate (4 modes) and fits.
  - 'Preajuste' is Apple's term; some Mexican apps say 'plantilla'. Kept 'preajuste' for consistency with Apple.
  - Captions/listing render must be regenerated with Scripts/store_screenshots.sh; not run here.
- Sources:
  - https://support.apple.com/es-es/guide/watch/apd66fcd5c5c/watchos (Apple Workout custom intervals (es-ES): 'Ejercicio' / 'Recuperación'; confirms recovery wording)
  - https://support.apple.com/es-lamr/guide/watch/apd66fcd5c5c/26/watchos/26 (Apple Workout (Latin America): 'Esfuerzo' / 'Recuperación'; shows es-ES and es-MX differ, so kept neutral 'Trabajo')
  - https://support.apple.com/es-es/guide/watch/apd3bf6d85a6/watchos (Apple uses 'vibraciones' and 'sonidos' for haptics/sound; supports 'Vibración')
  - https://www.vitonica.com/entrenamiento/no-entiendo-nada-este-diccionario-crossfit-te-permite-traducir-pizarra-entender-a-tu-entrenador (CrossFit glossary (Spain): AMRAP 'rondas', time cap = 'tiempo límite', Tabata 'intervalos de trabajo y descanso', tú register)
  - https://www.vitonica.com/entrenamiento/diccionario-de-terminos-crossfit-para-conocer-mas-esta-disciplina (AMRAP described as 'mayor cantidad de rondas posibles'; confirms 'ronda')
  - https://apps.apple.com/mx/app/tabata-timer-cronometro/id1134843005 (Mexican App Store Tabata timer: 'rondas', 'descanso', 'trabajo' phase words)
  - https://apps.apple.com/py/app/interval-timer-tabata-timer/id1579228573?l=es-MX (es-MX interval timer listing: 'trabajo, descanso, rondas', 'plantillas')
  - https://sites.google.com/aefcm.gob.mx/cfst/inicio/programación-2026 (Mexican CrossFit programming keeps EMOM/AMRAP/TC untranslated; confirms mode names stay in English)

## German (de)

- Register: du (informal, as German fitness apps, Apple's German fitness copy and the existing catalog use)
- Glossary: work phase: Belastung; rest phase: Erholung; rest mode (upper case): ERHOLUNG (not PAUSE: that is the pause button); round: Runde / Runden; time cap: Zeitlimit (header: Limit); get ready: Bereit machen; preset: Vorlage; haptics: Haptik; sound muted: Ton aus; pause/resume/reset: Pause / Weiter / Zurücksetzen; paused: Pausiert; set: Satz; intervals mode: INTERVALLE; save: Sichern; workout: Training (listing) / Workout (UI, existing); completed: Fertig (Done) / Abgeschlossen (phase)
- Done split: button "Fertig", finish "Fertig", round "Fertig"
- Changed: 4 app strings, listing fields ['description', 'keywords', 'subtitle'], captions ['emom', 'ipad', 'rest']
  - `Haptics`: "Vibration" → "Haptik" (Apple's German term (Töne & Haptik, Haptik); VoiceOver label should match the system name.)
  - `Turn off haptics`: "Vibration ausschalten" → "Haptik ausschalten" (Same term as Apple's watchOS settings; consistent with the Haptik label.)
  - `Turn on haptics`: "Vibration einschalten" → "Haptik einschalten" (Same term as Apple's watchOS settings; consistent with the Haptik label.)
  - `Every %@ for %@`: "Alle %1$@, %2$@" → "%2$@ zu je %1$@" ('Alle 1 Minute, 10 Runden' is ungrammatical for the singular spoken duration; '10 Runden zu je 1 Minute' is the idiomatic gym phrasing and reads well in VoiceOver.)
- Open concerns:
  - Kept 'Erholung' instead of the more colloquial 'Pause' for rest: the running screen shows the PAUSE button next to the REST label, so 'Pause' would collide.
  - Kept 'Belastung' for work: it is the German sports-science term (Belastung/Erholung); Apple uses 'Training', but that word also means the whole workout here.
  - Rest caption line 1 'Erholung zwischen' is 17 characters (over the ~16 guide) but fits the current screenshot; not changed.
  - '%2$@ zu je %1$@' reorders the arguments; positional specifiers keep each %@ once.
  - Description now says 'haptisches Signal'/'Haptik' instead of 'Vibration' to match the app's Haptik label.
- Sources:
  - https://support.apple.com/de-de/guide/watch/apd62807a9f3/watchos (Apple German terms: 'Töne & Haptik', 'Haptik', 'Stummmodus' -> chose Haptik over Vibration)
  - https://communities.apple.com/de/thread/256307574 (Apple Watch Training app custom workouts use 'Training' and 'Erholung' sections; confirms Erholung for recovery)
  - https://vybe.ch/apple-watch-ultra-so-erstellst-du-ein-individuelles-intervalltraining/ (German description of Apple interval workouts: Training + Erholung, Wiederholungen)
  - https://www.apotheken-umschau.de/gesund-bleiben/sport-und-bewegung/emom-rpm-amrap-was-bedeuten-fitness-abkuerzungen-1576721.html (German EMOM/AMRAP explanations: 'zu Beginn jeder Minute', 'So viele Runden wie möglich', 'festgelegte Zeit', Runden)
  - https://www.fitnessfirst.de/magazin/training/muskelaufbau/amrap (German gym-chain usage: Runden, Sätze, Pause, du register)
  - https://www.basic-fit.com/de-de/blog/tabata-oder-hiit-was-ist-der-unterschied (Tabata/HIIT wording: 20 Sekunden Belastung, 10 Sekunden Pause)
  - https://www.garmin.com/de-DE/blog/?p=5713 (Tabata/HIIT terms in German sports-brand copy)
  - https://apps.apple.com/de/app/intervall-timer/id1610398390 (German interval-timer App Store page: 'Vorlagen' for presets, 'Runden', 'Pausenphasen')

## French (fr)

- Register: vous (vouvoiement), as in Apple’s French UI and the existing catalog; imperatives such as « Saisissez », « Réglez »
- Glossary: work phase: Effort; rest phase: Repos; recovery (descriptive): récupération; round: tour (TOURS in upper case); time cap: temps limite; get ready: Préparez-vous; countdown: décompte / compte à rebours; set (series of reps): série; preset: préréglage; haptics: vibrations; sound muted: Son coupé; mute / unmute sound: Couper le son / Activer le son; pause / resume / reset: Pause / Reprendre / Réinitialiser; start: Démarrer; workout: séance; setup: réglages; interval: intervalle; EMOM / AMRAP / Tabata / HIIT: kept as-is (used untranslated by French boxes); mode names: EMOM, AMRAP, REPOS, INTERVALLES; cue: signal; beep: bip
- Done split: button "OK", finish "Fini", round "Terminé"
- Changed: 0 app strings, listing fields ['description', 'keywords', 'promotional_text'], captions ['emom', 'modes']
- Open concerns:
  - « Done » is one key for both a dismiss button (PresetsView, WorkoutSetupView, WatchFieldEditor) and a finished-round status / watch completion word. Apple French uses « OK » for a Done button but « Terminé » for a status. « Terminé » is kept as the best single value; split the key if the button should read « OK ».
  - « INTERVALLES » (11 letters) is visibly shrunk in the 4-segment mode picker on iPhone (see Marketing/AppStore/fr/iphone-6.9/01-modes.png). No shorter correct French word exists (« FRACTIONNÉ » is as long); keep the scaling and check it at large accessibility text sizes.
  - Apple’s own French Workout app uses « Travail » for the work interval. The app keeps « Effort », which French interval apps use and which cannot be read as the occupational sense.
  - French boxes often say « time cap » untranslated; the app keeps « temps limite » for general gym users.
  - Keywords drop « hiit » (already in the subtitle) and « haltères » (means dumbbells, not barbell); added « fractionné », « cross training », « chrono », « séance ». Keywords 100-char limit verified; « salle de sport » removed for space.
  - Listing now uses typographic apostrophes and a no-break space before colons, as the in-app catalog does. Promotional text is 159 chars (≤170).
- Sources:
  - https://support.apple.com/fr-afri/guide/watch/apd66fcd5c5c/26/watchos/26 (Apple FR Workout terms: intervalles de travail et de récupération, échauffement; confirms phase vocabulary. Apple uses « Travail », but « Effort » is kept as clearer and matches fitness apps.)
  - https://www.tomsguide.fr/apple-watch-comment-modifier-lintensite-du-retour-haptique/ (Apple FR settings path « Sons et vibrations »; consumer usage of « vibrations » for haptics)
  - https://www.nocsy.fr/blogs/infos/lexique-crossfit (French CrossFit glossary: rounds = tours, AMRAP, EMOM, WOD kept in English)
  - https://moodle.univ-angers.fr/pluginfile.php/2397355/mod_resource/content/0/M%C3%A9thodes%20de%20Cross%20Training.pdf (French academic description of AMRAP (maximum de tours), EMOM (au début de chaque minute), time cap usage)
  - https://conseilsport.decathlon.fr/quest-ce-que-le-wod-en-cross-training (Decathlon FR cross-training vocabulary (séries, WOD, cross training as search term))
  - https://apps.apple.com/ci/app/just-interval-exercice-timer/id6755115302 (French App Store interval timer listing: durées d’effort et de repos, tours)
  - https://apps.apple.com/ci/app/tabata-timer-minuteur/id6752310292 (French App Store Tabata timer wording: intervalles, séries, temps de repos, minuteur)

## Italian (it)

- Register: tu (informal, imperative: Imposta, Avvia, Riprendi) — standard in Italian fitness apps and Apple's Italian UI
- Glossary: work phase: Lavoro; rest phase: Recupero; round: round (invariable); rounds (count): %lld round; time cap: Tempo limite (header: limite); get ready: Preparati; preset: preset (invariable); haptics: Vibrazione; sound: Suono; mute sound: Disattiva suono; sound muted: Suono disattivato; cue: segnale; beep: bip; start: Avvia / AVVIA; pause: Pausa; paused: In pausa; resume: Riprendi; reset: Azzera; go again: Ripeti; set (of lifts): serie; workout: allenamento; mode EMOM: EMOM; mode AMRAP: AMRAP; mode Rest: RECUPERO; mode Intervals: INTERVALLI; interval: intervallo; complete: Completato; done: Fine
- Done split: button "Fine", finish "Fine", round "Fatto"
- Changed: 1 app strings, listing fields ['description', 'keywords'], captions none
  - `Remove a round`: "Togli un round" → "Rimuovi un round" (Matches 'Aggiungi round' and Apple's 'Rimuovi'; 'Togli' is colloquial for a VoiceOver/control label.)
- Open concerns:
  - Kept 'Lavoro' for the work phase: Italian HIIT/Tabata apps and coaching (Garmin IT: '20 secondi di lavoro') use 'lavoro/recupero'; in this context it is not read as 'job'. Apple's Workout app uses 'Esercizio', which a reviewer may prefer; it would also need the captions, listing and summaries changed together.
  - Kept 'Vibrazione' for Haptics: clearer to users than Apple's formal 'feedback aptico', and it fits the tight toggle UI.
  - Keywords: replaced 'intervalli' (already indexed via the subtitle) with 'allenamento' and swapped 'sollevamento' for 'powerlifting' to stay within 100 characters. 'crossfit' left out (trademark), as in the English keywords.
  - Existing Italian was already accurate; the catalog plural 'many' forms ('%lld di round', 'Fino a %lld di caratteri') are correct CLDR Italian for millions.
- Sources:
  - https://www.smartworld.it/guide/allenamenti-intervalli-personalizzati-apple-watch.html (Apple Watch Workout app Italian UI: 'Esercizio'/'Recupero', 'Ripetizioni', 'Riscaldamento' — confirms 'Recupero' for the rest phase)
  - https://www.garmin.com/it-IT/blog/allenamenti-hiit/ (Italian HIIT/Tabata/EMOM/AMRAP coaching wording: '20 secondi di lavoro', 'round', 'recupero attivo', 'quanti più round possibili')
  - https://apps.apple.com/it/app/timer-tabata-roundly/id6754986806 (Italian App Store timer listing: 'lavoro', 'round', tu register)
  - https://apps.apple.com/it/app/timer-a-intervalli/id1664899160 (Italian interval-timer app: 'intervallo di lavoro', 'tempo di preparazione', 'round')
  - https://apps.apple.com/it/app/interval-pro-tabata-timer/id6742316650 (Italian listing: 'tempi di esercizio e recupero, round e cicli')
  - https://support.apple.com/it-it/guide/watch/apdf448955b2/9.0/watchos/9.0 (Apple Italian timer controls: 'Avvia', 'Pausa', 'Fine', 'Ripeti', and 'feedback aptico' as Apple's formal haptics term)

## Brazilian Portuguese (pt-BR)

- Register: você (imperative 3rd-person forms: 'Digite', 'Comece', 'Salve'); infinitive for buttons ('Iniciar', 'Pausar', 'Zerar')
- Glossary: work phase: Esforço; rest phase: Descanso; round: rodada / RODADAS; time cap: tempo limite (header: 'limite'); get ready: Prepare-se; preset: predefinição; haptics: vibração; sound muted: Som silenciado; pause: Pausar / Pausado; resume: Retomar; reset: Zerar; start: Iniciar; start rest: Descansar; go again: Repetir; set: série; interval: intervalo; workout: treino; setup: ajustes (app) / configuração (listing); EMOM / AMRAP: EMOM / AMRAP (kept); Rest mode: DESCANSO; Intervals mode: INTERVALOS; cue: aviso; beep: bipe
- Done split: button "OK", finish "Fim", round "Feita"
- Changed: 3 app strings, listing fields ['description', 'keywords'], captions none
  - `Add round`: "Somar rodada" → "Adicionar rodada" (VoiceOver label for the count button; 'Adicionar' is Apple's standard verb, 'Somar' reads as arithmetic.)
  - `Remove a round`: "Tirar uma rodada" → "Remover rodada" ('Remover' is the standard pt-BR UI verb; 'Tirar' is colloquial. Same length.)
  - `Reset`: "Redefinir" → "Zerar" (Timer reset: Apple's pt-BR Clock app uses 'Zerar'; 'Redefinir' reads as resetting settings.)
- Open concerns:
  - 'Done' is one key for a dismiss button (Apple pt-BR uses 'OK'), the big uppercase finish word, and a finished round in the round list (feminine 'Concluída'). 'Concluído' is acceptable for all, but splitting the keys would allow 'OK' for the buttons and 'Concluída' for rounds. Check that 'CONCLUÍDO' at 96 pt fits narrow iPhone widths.
  - Box jargon often says 'rounds' and 'time cap' in English; mainstream pt-BR (press, BR app listings) uses 'rodadas' and 'tempo limite'. Kept 'rodada' and 'tempo limite' for clarity and consistency.
  - 'Trabalho' (common in Tabata apps) was rejected for the work phase because it has the occupational sense flagged in the Russian review; 'Esforço' is used in app, listing and captions.
  - Setup is 'ajustes' in the app and 'configuração/configurações' in the listing; both are natural, left as is.
  - Plural 'many' forms ('%lld de rodadas') apply only to exact millions in CLDR pt; they are grammatical and were kept.
- Sources:
  - https://support.apple.com/pt-br/guide/iphone/iph07c867f28/ios (Apple pt-BR uses 'sons e vibrações' for iPhone haptics: confirms 'Vibração'.)
  - https://support.apple.com/pt-br/guide/watch/apd7c75ef5a8/watchos (Apple Watch pt-BR manual: 'resposta tátil', 'feedback tátil', 'Ajuste o volume e tato'; 'vibração' kept as the plainer user word.)
  - https://apps.apple.com/br/app/timer-de-intervalos-tap-timer/id6743085630 (BR interval-timer listing names phases 'Preparação, esforço, descanso' and uses 'pré-contagem 3…2…1': confirms 'Esforço' and 'Descanso'.)
  - https://apps.apple.com/br/app/interval-timer-hiit-timer/id6742316650 (BR HIIT timer listing: 'tempos de treino e descanso', 'rodadas'.)
  - https://www.terra.com.br/vida-e-estilo/saude/hiit-amrap-e-emom-conheca-os-treinos-que-viralizaram-nas-academias,b33d9e4cff6d9d224f0f70efb15f290ebtylg2u6.html (Mainstream BR press: AMRAP = 'tantas rodadas quanto possível', HIIT 'esforço máximo' vs 'descanso'; supports 'rodadas' and 'esforço'.)
  - https://ncextreme.com.br/blog/posts/glossario-crossfit-termos-wod-amrap-rx-fd69ebb7208f/ (BR CrossFit glossary: 'tempo limite' (not 'time cap'), 'trabalho'/'descanso', 'rounds' in box jargon.)

## Russian (ru)

- Register: formal «вы» (imperatives such as «Введите», «Приготовьтесь»), as in Apple's Russian UI and Russian fitness-app listings
- Glossary: work phase: Нагрузка; rest phase: Отдых; recovery (descriptive): отдых; round: раунд; set (lifting): подход; time cap: лимит времени; get ready: Приготовьтесь; preset: шаблон; haptics: вибрация; sound muted: Звук выключен; pause: Пауза; resume: Продолжить; reset: Сбросить; start: Старт; go again: Ещё раз; done/complete: Готово / Завершено; EMOM: EMOM; AMRAP: AMRAP; Rest mode: ОТДЫХ; Intervals mode: ИНТЕРВАЛЫ; interval (EMOM field): Интервал
- Done split: button "Готово", finish "Финиш", round "Выполнен"
- Changed: 8 app strings, listing fields ['description', 'keywords'], captions ['emom', 'intervals', 'ipad']
  - `Work`: "Работа" → "Нагрузка" («Работа» reads as a job; «Нагрузка» is the effort phase in Russian interval timers and pairs with «Отдых».)
  - `Work starts in`: "Работа через" → "Нагрузка через" (Matches the new work-phase word.)
  - `Work elapsed`: "Время работы" → "Время подхода" (Shown only in Rest mode while the user lifts; the lifter's word for that effort is «подход».)
  - `Alternate work and recovery`: "Чередование работы и отдыха" → "Чередование нагрузки и отдыха" (Uses the exercise sense of work, not «работа».)
  - `Work with a set recovery time`: "Работа с фиксированным отдыхом" → "Подходы с заданным отдыхом" (Rest mode means lifting sets with a fixed rest; «работа» was the occupational sense.)
  - `%@ of %@ work and %@ rest`: "%1$@: работа %2$@, отдых %3$@" → "%1$@: нагрузка %2$@, отдых %3$@" (Matches the new work-phase word.)
  - `%@ in %@`: "%1$@, лимит %2$@" → "%1$@ за %2$@" (AMRAP result reads naturally as «7 раундов за 10:00»; «лимит» after a comma was stilted.)
  - `Ready`: "Готов к старту" → "Готово к старту" («Готов» assumes a male user; the neuter form is neutral.)
- Open concerns:
  - «Нагрузка» (8 letters) is 33% longer than «Работа» (6) in the big phase label; it fits the iPhone screenshot width, but check the watch running screen and narrow iPad split views. «Нагрузка через» is 27% longer. Apple's own term «Активность» was rejected: it is longer and collides with the Activity rings.
  - «ИНТЕРВАЛЫ» is already truncated to «ИНТЕРВА…» in the 4-segment mode picker (ru/iphone-6.9/01-modes.png). No shorter natural word exists; the picker should allow scaling (minimumScaleFactor) or a smaller font for this segment.
  - Key «Done» is shared by a dismiss button, the finished-round marker and the big completion word; «Готово» suits all three, but a separate key for the round-list state would allow «Выполнен».
  - «Ready» changed to «Готово к старту»; the same root as «Готово» (Done). It is rarely visible, but a reviewer may prefer «Ожидание старта».
  - Listing text mostly omits «ё» (тяжелыми, счет, отсчет) while the app uses it (Ещё, Сохранённые). Left unchanged; unify if wanted.
  - Screenshots in Marketing/AppStore/ru must be regenerated to show «НАГРУЗКА» and the new captions.
- Sources:
  - https://support.apple.com/ru-ru/guide/watch/apd66fcd5c5c/watchos (Apple's Russian custom-workout terms: «Активность»/«Восстановление» for work/recovery intervals, «Разминка», «Заминка»; confirms Apple avoids «Работа» for the effort phase.)
  - https://support.apple.com/ru-ru/guide/watch/apd8f2f88cb1/watchos (Apple Watch Russian guide titles for haptics («тактильные сигналы») and sound/volume settings.)
  - https://www.sovsport.ru/lifestyle/articles/943799-govorju-na-tarabarskom-rasshifrovyvaem-novojaz-fitnesa (Russian fitness glossary: AMRAP as «как можно больше раундов за определенное время», «раунд», «подход», Tabata «20 секунд работы – 10 секунд отдыха».)
  - https://apps.apple.com/ru/app/1189869756 (Russian App Store listing of a Tabata timer: «интенсивной тренировки», «отдыха», «интервальный таймер», formal «вы» register.)
  - https://www.rustore.ru/catalog/app/com.machy1979ii.intervaltimer (Russian interval-timer listing: «раунды», «подходы», «отдых», «восстановление», «разминка».)
  - https://www8.garmin.com/manuals/webhelp/GUID-2CF5620C-E585-4E0A-9CC3-9565533EEE4D/RU-RU/GUID-6EC17A6A-ECF6-4620-AE7D-9BCD0114ED1C.html (Garmin Russian manual for interval workouts: «Интервал», «Отдых», «Повтор», «Разминка».)
  - https://appleinsider.ru/tips-tricks/kak-sozdavat-trenirovki-na-apple-watch-i-zachem-eto-delat.html (Russian Apple press wording «интервалы активности и восстановления».)

## Japanese (ja)

- Register: UI labels: concise nouns/verb stems (スタート, 一時停止, 再開). Sentences, errors and VoiceOver hints: です/ます as in Apple Japanese UI. Captions: short plain-form copy.
- Glossary: work phase: 運動; rest phase: 休憩; round: ラウンド; rounds (setup field): ラウンド数; time cap: 制限時間; get ready: 準備; ready (idle): 待機中; preset: プリセット; haptics: 振動; sound: サウンド; mute / unmute sound: サウンドをオフ / サウンドをオン; pause: 一時停止; resume: 再開; reset: リセット; start: スタート; complete: 完了; elapsed: 経過; remaining: 残り; interval (EMOM field): 間隔; Intervals mode: インターバル; Rest mode: 休憩; workout: ワークアウト; set: セット; EMOM / AMRAP: EMOM / AMRAP (not translated)
- Done split: button "完了", finish "完了", round "完了"
- Changed: 3 app strings, listing fields ['keywords'], captions none
  - `%@ complete`: "合計時間 %@" → "%@ 完了" (「合計時間」は完了の意味を伝えない。終了後の表示なので「10:00 完了」が自然で短い。)
  - `As many rounds as possible`: "できるだけ多くのラウンドを" → "できるだけ多くのラウンド" (モードの説明文が助詞「を」で途切れて不自然。名詞止めにする。)
  - `AMRAP · %@ cap`: "AMRAP · 制限 %@" → "AMRAP · 制限時間 %@" (「制限 10:00」は意味が曖昧。設定欄「制限時間」と用語を統一。)
- Open concerns:
  - Work phase: kept 運動 (not ワーク). Apple's Workout app uses ワーク/回復, but Japanese Tabata/HIIT apps and general users use 運動/休憩, and 運動 is the exercise sense, not the job sense. The app, listing and intervals caption already agree on 運動/休憩.
  - Haptics: kept 振動. Apple system UI says 触覚 (サウンドと触覚), but 振動 is clearer for gym users on short toggle labels. Change every haptics string together if Apple-term consistency is preferred.
  - Time cap: kept 制限時間 everywhere. CrossFit boxes say タイムキャップ, but general users understand 制限時間 better, and it is shorter.
  - Keywords: removed インターバル because the subtitle already indexes it. Added レスト, バーベル and ワークアウト (70 chars). クロスフィット left out because it is a trademark.
  - 'AMRAP · 制限時間 %@' is 2 characters longer (about 15%). It fits the header in the current screenshot width.
  - 'Done' and 'Complete' share 完了. This is correct for both a button and a phase label.
  - Screenshots in Marketing/AppStore/ja must be regenerated to show the AMRAP header change.
- Sources:
  - https://support.apple.com/ja-jp/guide/watch/apd66fcd5c5c/watchos (Apple Watch custom workout terms: ワーク / 回復, ウォームアップ, 繰り返す. Checked 運動 against Apple's ワーク.)
  - https://apps.apple.com/jp/app/tabatatimer-%E3%82%BF%E3%83%90%E3%82%BF%E5%BC%8F%E3%83%88%E3%83%AC%E3%83%BC%E3%83%8B%E3%83%B3%E3%82%B0%E7%94%A8%E3%82%BF%E3%82%A4%E3%83%9E%E3%83%BC/id975935268 (Japanese Tabata timer listing: 20秒運動+10秒休む, 準備時間/運動時間/休憩時間/セット数. Confirms 運動/休憩/準備 as consumer terms.)
  - https://apps.apple.com/jp/app/id1474192896 (タバタ式タイマー listing: 運動時間と休憩時間, ラウンド.)
  - https://cf-amagasaki.jp/blog/2020/07/02/%E3%82%AF%E3%83%AD%E3%82%B9%E3%83%95%E3%82%A3%E3%83%83%E3%83%88%E3%81%AE%E6%99%82%E9%96%93%E7%B3%BB%E3%81%AE%E7%94%A8%E8%AA%9E (CrossFit box (クロスフィット尼崎): AMRAP/EMOM kept as acronyms, タイムキャップ, 余った時間は休憩, Rounds.)
  - https://support.apple.com/ja-jp/HT206382 (Apple Japanese sound/notification wording (サウンドと触覚, 消音モード); haptics term check.)

## Korean (ko)

- Register: Apple Korean UI style: noun phrases for labels and buttons (시작, 일시 정지, 재개, 재설정); 합니다체 for statements and -하세요 for instructions.
- Glossary: work phase: 운동; rest phase: 휴식; recovery (generic): 휴식; round: 라운드 (count: N라운드; field: 라운드 수); time cap: 제한 시간; get ready: 준비; ready (idle): 대기; set: 세트; interval (EMOM length / mode): 간격 (field) / 인터벌 (mode); preset: 프리셋; haptics: 진동; sound: 소리; sound muted: 소리 꺼짐; pause: 일시 정지; resume: 재개; reset: 재설정; start: 시작; complete/done: 완료; elapsed: 경과; remaining: 남은 시간; mode names: EMOM, AMRAP, 휴식, 인터벌; heavy sets: 고중량 세트; beep/cue: 신호음/신호
- Done split: button "완료", finish "완료", round "완료"
- Changed: 9 app strings, listing fields ['description', 'keywords', 'promotional_text'], captions ['modes', 'rest']
  - `%@ complete`: "총 시간: %@" → "%@ 완료" (Shown as '10:00 완료'; parallels the AMRAP result and reads naturally aloud. '총 시간:' label form did not match 'complete'.)
  - `Alternate work and recovery`: "운동과 휴식을 번갈아" → "운동과 휴식을 번갈아 반복" (Current text is a dangling adverbial fragment; complete the mode subtitle as a noun phrase.)
  - `Work with a set recovery time`: "정해진 휴식 시간으로 운동" → "세트 사이에 정해진 시간 휴식" (Current text means 'exercise with a rest time', which is literal and unclear; the mode is a timed rest between sets.)
  - `Enter a positive number of seconds for each interval.`: "각 인터벌의 초를 양수로 입력하세요." → "각 인터벌을 1초 이상으로 입력하세요." ('초를 양수로' is a math-literal calque; natural instruction.)
  - `Fitness Timer`: "피트니스 타이머" → "운동 타이머" (Shorter and more natural on a 190 pt watch title; '피트니스 타이머' risks truncation next to the clock.)
  - `PAUSE`: "일시정지" → "일시 정지" (Apple Korean spacing (일시 정지), consistent with the listing.)
  - `Pause`: "일시정지" → "일시 정지" (Apple Korean spacing, consistent with PAUSE and the listing.)
  - `Paused`: "일시정지됨" → "일시 정지됨" (Apple Korean spacing, consistent with Pause.)
  - `Saved`: "저장됨" → "저장 목록" (Section header over the preset list; '저장됨' reads as a 'saved!' status message.)
- Open concerns:
  - Haptics kept as 진동 (what Korean gym users say and what the listing uses). Apple's Korean UI uses 햅틱 (사운드 및 햅틱); switch Haptics, Turn on/off haptics and the listing together if strict Apple parity is wanted.
  - 'Alternate work and recovery' -> '운동과 휴식을 번갈아 반복' is 13 vs 11 characters (+18%); 'Work with a set recovery time' -> '세트 사이에 정해진 시간 휴식' 15 vs 13 (+15%). '일시 정지됨' adds one space. No change exceeds +30%.
  - Rest mode setup subtitle wording assumes the mode is 'lift, then a timed rest'; verify against the Rest flow (START REST after a work phase).
  - Keywords omit 'crossfit/크로스핏' (trademark risk in App Review); 'emom'/'amrap' are omitted because they are already indexed from the subtitle.
  - Korean web search returned few primary Korean CrossFit box pages; the namu.wiki definition came from a search excerpt (direct fetch was 403).
  - 'Fitness Timer' watch title changed to '운동 타이머'; this is the in-app watch title only, the store name stays FIT TMR.
- Sources:
  - https://support.apple.com/ko-kr/guide/watch/apd66fcd5c5c/watchos (Apple Korean custom-workout terms: work interval = 운동, recovery = 회복 인터벌, warmup = 준비 운동; confirms 운동 (not 작업/워크) for the work phase.)
  - https://support.apple.com/ko-kr/guide/watch/apd4edc9bc20/watchos (Apple Korean UI terms 햅틱, 사운드, 운동 완료하기 for the Workout app.)
  - https://namu.wiki/w/%ED%81%AC%EB%A1%9C%EC%8A%A4%ED%95%8F (Korean CrossFit glossary (via search excerpt): Time cap = 제한시간, BOX, For time; supports 제한 시간 for the AMRAP cap.)
  - https://brunch.co.kr/@eotaekong/11 (Korean CrossFit term guide (WOD = 오늘의 운동, 박스, 와드); wod keyword usage.)
  - https://apps.apple.com/kr/app/%EC%9A%B4%EB%8F%99-%EC%9D%B8%ED%84%B0%EB%B2%8C-%ED%83%80%EC%9D%B4%EB%A8%B8-%ED%81%AC%EB%A1%9C%EC%8A%A4%ED%95%8F-%ED%83%80%EB%B0%94%ED%83%80/id6443672034 (Korean interval-timer listing: 휴식, 프리셋, 사운드/진동, 라운드, 세트; also shows the machine-literal '작업' for Work that we avoid.)
  - https://mwm.ai/ko/apps/wod-timer-by-atlon/1522683306 (Korean WOD timer page: 라운드 수, 휴식 시간, AMRAP 라운드.)

## Simplified Chinese (zh-Hans)

- Register: Apple 简体中文 UI 语体：简洁中性，不用“您/你”称呼于界面短语；按钮用动宾短语（开始、存储、重置）；全角标点，中英文/数字之间留半角空格。
- Glossary: work phase: 训练; rest phase: 休息; recovery (descriptive): 恢复; round: 轮; rounds (field): 轮数; time cap: 限时; get ready: 准备; ready: 就绪; set: 组; preset: 预设; haptics: 触感; sound muted: 已静音; pause: 暂停; resume: 继续; reset: 重置; save: 存储; done/complete: 完成/已完成; elapsed: 已用时; EMOM interval: 间隔; Intervals mode / interval: 间歇; Rest mode: 休息; EMOM/AMRAP: 保留英文缩写
- Done split: button "完成", finish "完成", round "已完成"
- Changed: 8 app strings, listing fields ['description', 'keywords'], captions none
  - `%@ elapsed`: "已过 %@" → "已用时 %@" (“已过”读起来不完整；“已用时”与“训练已用时”及 Apple 体能训练的“已用时间”一致。)
  - `Work with a set recovery time`: "训练搭配固定休息时间" → "组间按设定时长休息" (原文直译“训练搭配固定休息时间”生硬；此为休息模式说明，指大重量组间的恢复。)
  - `Enter a positive number of seconds for each interval.`: "请为每个间歇输入正数秒数。" → "每个间歇的秒数须大于 0。" (“正数秒数”是直译，读起来别扭；改为自然的校验提示。)
  - `Enter at least one round.`: "请至少输入一轮。" → "轮数至少为 1。" (“请至少输入一轮”把“输入”和“轮”搭配错了；改为对轮数字段的提示。)
  - `Support`: "支持" → "技术支持" (单独的“支持”有“赞同”之义；Apple 简体中文链接统一用“技术支持”。)
  - `Haptics`: "振动" → "触感" (Apple 简体中文“声音与触感”/Apple Watch“触感反馈”的用语；与 iPhone 和 Apple Watch 共用。)
  - `Turn on haptics`: "打开振动" → "打开触感" (与“触感”术语一致。)
  - `Turn off haptics`: "关闭振动" → "关闭触感" (与“触感”术语一致。)
- Open concerns:
  - “Support”→“技术支持”比原值长 100%（2→4 字）；仅出现在帮助与隐私页的链接中，空间足够。
  - “Haptics”从“振动”改为“触感”：iPhone 支持文档仍用“振动”，但设置菜单“声音与触感”和 Apple Watch 用“触感”；若希望更直白可回退为“振动”，但需全应用与商店描述一致。
  - 未改截图字幕：现有字幕与“训练/休息”阶段词一致且自然；如更改触感用语，现有截图不受影响。
  - 关键词新增“撸铁”“组间休息”“健身计时器”“tabata”，未使用 CrossFit 商标词。
- Sources:
  - https://support.apple.com/zh-cn/guide/watch/apd66fcd5c5c/watchos (Apple 体能训练自定训练：“训练和恢复间歇”“热身”“整理放松”——确认工作阶段用“训练”、间歇用“间歇”)
  - https://support.apple.com/zh-cn/guide/watch/apd8b9e66aef/watchos (Apple Watch 用“触感反馈”指 haptics)
  - https://support.apple.com/zh-cn/guide/iphone/iph07c867f28/ios (iPhone 用“振动”“静音”；与 Settings“声音与触感”对照后选用“触感”)
  - https://sspai.com/post/76376 (国内 CrossFit 入门文章：AMRAP=“规定时间内完成尽可能多的轮数”，“轮数”“WOD”“CF 馆”)
  - https://apps.apple.com/cn/app/id1134843005 (中国区 Tabata 计时器 App：“轮次、休息、训练”“准备”“提示音”)

## Traditional Chinese (zh-Hant)

- Register: Apple zh-TW 介面語氣：簡潔、中性，以「你」稱呼使用者；按鈕與標籤不加句號，完整句子用全形標點；台灣健身用語（重訓、組間、深蹲架、回合）。
- Glossary: work phase: 訓練（Apple 自訂體能訓練的 Work 區段即為「訓練」）; rest phase: 休息; recovery: 恢復; round: 回合; set: 組; time cap: 限時; get ready: 準備; ready (idle): 就緒; preset: 預設組; default: 預設; haptics: 觸覺回饋; sound muted: 已靜音; pause / resume / reset: 暫停 / 繼續 / 重置; EMOM interval length: 間隔; Intervals mode: 間歇; Rest mode: 休息; workout: 訓練; complete: 完成 / 已完成; elapsed: 已過
- Done split: button "完成", finish "完成", round "已完成"
- Changed: 12 app strings, listing fields ['description', 'keywords'], captions none
  - `Presets`: "預設" → "預設組" (「預設」在台灣通常指 default（如「預設 60 秒」），易混淆；Apple zh-TW 以「預設組」稱 presets)
  - `Save Preset`: "儲存預設" → "儲存預設組" (preset 統一為「預設組」)
  - `Rename Preset`: "重新命名預設" → "重新命名預設組" (preset 統一為「預設組」)
  - `No presets yet.`: "尚無預設。" → "尚無預設組。" (preset 統一為「預設組」)
  - `A preset with this name already exists.`: "已有同名的預設。" → "已有同名的預設組。" (preset 統一為「預設組」)
  - `Loads this preset into the setup.`: "將此預設載入設定。" → "將此預設組載入設定。" (preset 統一為「預設組」)
  - `Haptics`: "震動" → "觸覺回饋" (Apple zh-TW 對 Haptics 的標準用語；此字串僅供旁白朗讀，無版面限制)
  - `Turn on haptics`: "開啟震動" → "開啟觸覺回饋" (與 Apple zh-TW「觸覺回饋」一致)
  - `Turn off haptics`: "關閉震動" → "關閉觸覺回饋" (與 Apple zh-TW「觸覺回饋」一致)
  - `Controls`: "控制" → "控制項" (「控制」單獨作名詞不自然；Apple zh-TW 用「控制項」)
  - `Enter a positive number of seconds for each interval.`: "請為每個間歇輸入正數秒數。" → "各段秒數都必須大於 0。" (「正數秒數」是直譯，生硬；改為自然的驗證訊息)
  - `Help and Privacy`: "協助與隱私" → "說明與隱私權" (與「隱私權政策」及 Apple zh-TW「說明」一致)
- Open concerns:
  - 「Haptics」系列由「震動」(2 字) 改為「觸覺回饋」(4 字)，長度超過 30%。Haptics 只是旁白標籤；Apple Watch 控制項清單的按鈕「開啟／關閉觸覺回饋」(6 字) 可換行，但請在 41mm 錶面確認。
  - 「預設組」比「預設」長 1 字（>30%）；出現在導覽標題與按鈕，空間充足。
  - 「控制項」比「控制」長 1 字（>30%）；Apple Watch 按鈕，有 SF Symbol 圖示，應可容納。
  - 倒數標籤「距離休息／距離訓練／距離結束／距離下一回合」略為省略（省掉「還有」），但搭配下方 3-2-1 可理解，未修改。
  - 「Ready」=「就緒」偏技術用語，但與「準備」(Get ready) 需區分，且 Apple zh-TW 也使用，未修改。
  - 關鍵字移除「塔巴塔」(台灣使用者多直接搜尋 tabata)、「間歇」與「訓練計時」(已在副標題中被索引)，加入 emom、amrap、重訓、健力、組間休息、運動計時器。未加入 CrossFit（商標）。
  - 說明中「舉重」在台灣多指奧林匹克舉重，改為「重訓者」以對應 people who lift。
- Sources:
  - https://support.apple.com/zh-tw/guide/watch/apd66fcd5c5c/watchos (Apple zh-TW 自訂體能訓練：Work=「訓練」、Recovery=「恢復」、熱身／緩和、重複的訓練和恢復間歇；確認保留「訓練」作為 work 階段)
  - https://support.apple.com/zh-tw/guide/watch/apd4edc9bc20/watchos (Apple zh-TW「提示聲與觸覺回饋」用語：haptics=觸覺回饋)
  - https://apps.apple.com/tw/app/hiit-tabata-%E9%96%93%E6%AD%87%E8%A8%88%E6%99%82%E5%99%A8/id6751461190 (台灣 App Store 間歇計時器：回合、休息時間、觸覺與聲音提示、「預設組合」)
  - https://apps.apple.com/tw/app/seconds-hiit-%E9%AB%98%E5%BC%B7%E5%BA%A6%E9%96%93%E6%AD%87%E8%A8%93%E7%B7%B4-%E9%81%8B%E5%8B%95%E8%A8%88%E6%99%82%E5%99%A8/id475816966 (Seconds 台灣頁面：組數、回合、間歇、觸覺回饋、「預設時長」（預設=default 的用法）)
  - https://today.line.me/tw/v3/article/RBVJgZ3 (Women's Health Taiwan 對 AMRAP／EMOM 的中文解說：保留英文縮寫並以回合、限時描述)

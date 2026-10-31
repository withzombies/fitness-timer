"""App Store listing copy for the languages added after English and Spanish.

Each entry uses the same terms as the app's String Catalog (mode names, presets, haptics), so the store page
and the app agree. `store_assets.py` writes one `Marketing/AppStore/listing-<language>.md` file per entry.
"""

from typing import Dict

_COMMON = {"name": "FIT TMR", "age_rating": "4+"}

LOCALIZED_LISTINGS: Dict[str, Dict[str, str]] = {
    "de": {
        **_COMMON,
        "language": "German (de-DE)",
        "subtitle": "EMOM & AMRAP Intervall-Timer",
        "promotional_text": "Große, klare Timer für EMOM, AMRAP, Erholung und Intervalle. In Sekunden eingestellt, "
                            "mit einem Tipp gestartet und quer durchs Studio lesbar.",
        "keywords": "tabata,hiit,wod,intervall,pause,hanteln,gewichtheben,kraftsport,fitnessstudio,stoppuhr,countdown",
        "description": """FIT TMR ist der Trainings-Timer für alle, die Gewichte heben. Kein Konto, kein Feed, kein Ballast. Nur die Timer, die du wirklich nutzt, mit Zahlen, die du quer durchs Studio lesen kannst.

EMOM: Wähle ein Intervall und die Anzahl der Runden. Standard: 60 Sekunden × 10.
AMRAP: Lege ein Zeitlimit fest und tippe auf einen großen Knopf, um jede Runde zu zählen. Kein Mitzählen im Kopf.
ERHOLUNG: Ein Countdown für die Pause zwischen schweren Sätzen. Standard: 90 Sekunden.
INTERVALLE: Belastung und Erholung im Wechsel, und der ganze Bildschirm wechselt die Farbe, damit du immer weißt, wo du bist.

Jedes Training beginnt mit einem 3-Sekunden-Countdown. Die Pieptöne bei 3, 2, 1 liegen innerhalb jedes Intervalls, so dauert dein Training genau so lange, wie du es eingestellt hast. Pausiere und setze sofort fort oder setze auf deine Einstellungen zurück.

Die Signale laufen über deiner Musik. Auf iPhone und Apple Watch spürst du jedes Signal zusätzlich als Vibration am Handgelenk oder in der Tasche. Ton und Vibration haben getrennte Schalter, du kannst also die Töne stummschalten und den Countdown trotzdem spüren. Der Bildschirm bleibt an, solange ein Training läuft.

Speichere Trainings, die du wiederholst, als benannte Vorlagen auf iPhone und iPad und starte sie mit einem Tipp. FIT TMR merkt sich auf jedem Gerät deine letzte Einstellung für jeden Timer sowie deine Ton- und Vibrationseinstellungen.

Funktioniert komplett offline auf iPhone, iPad und Apple Watch, in 11 Sprachen. Deine Einstellungen bleiben auf deinem Gerät. Keine Anmeldung, und es werden keine Daten erhoben.""",
        "category": "Health & Fitness (Gesundheit und Fitness)",
        "privacy": "Data Not Collected (Keine Daten erfasst)",
    },
    "fr": {
        **_COMMON,
        "language": "French (fr-FR)",
        "subtitle": "Minuteur EMOM, AMRAP et HIIT",
        "promotional_text": "Des minuteurs grands et clairs pour EMOM, AMRAP, repos et intervalles. Réglez en "
                            "quelques secondes, lancez d'un geste et lisez-les de loin.",
        "keywords": "tabata,hiit,wod,intervalle,repos,haltères,musculation,salle de sport,chronomètre,compte à rebours",
        "description": """FIT TMR est le minuteur d'entraînement pour celles et ceux qui soulèvent des charges. Pas de compte, pas de fil d'actualité, rien de superflu. Juste les minuteurs que vous utilisez vraiment, avec des chiffres lisibles d'un bout à l'autre de la salle.

EMOM : choisissez un intervalle et un nombre de tours. Par défaut, 60 secondes × 10.
AMRAP : fixez une durée limite et touchez un grand bouton pour compter chaque tour. Plus besoin de compter de tête.
REPOS : un compte à rebours de récupération entre les séries lourdes. Par défaut, 90 secondes.
INTERVALLES : des phases d'effort et de repos qui se répètent, et tout l'écran change de couleur pour que vous sachiez toujours où vous en êtes.

Chaque séance commence par un décompte de préparation de 3 secondes. Les bips à 3, 2, 1 tombent à l'intérieur de chaque intervalle : votre séance dure exactement le temps réglé. Mettez en pause et reprenez instantanément, ou réinitialisez pour revenir à vos réglages.

Les signaux se superposent à votre musique. Sur iPhone et Apple Watch, chaque signal s'accompagne aussi d'une vibration au poignet ou dans la poche. Le son et les vibrations ont des interrupteurs séparés : coupez les bips et sentez quand même le décompte. L'écran reste allumé pendant une séance.

Enregistrez les séances que vous répétez comme préréglages nommés sur iPhone et iPad, puis lancez-les d'un seul geste. FIT TMR retient, sur chaque appareil, votre dernier réglage de chaque minuteur et vos choix de son et de vibrations.

Fonctionne entièrement hors ligne sur iPhone, iPad et Apple Watch, en 11 langues. Vos réglages restent sur votre appareil. Aucune inscription, et aucune donnée n'est collectée.""",
        "category": "Health & Fitness (Forme et santé)",
        "privacy": "Data Not Collected (Aucune donnée collectée)",
    },
    "it": {
        **_COMMON,
        "language": "Italian (it)",
        "subtitle": "Timer EMOM, AMRAP e intervalli",
        "promotional_text": "Timer grandi e chiari per EMOM, AMRAP, recupero e intervalli. Si imposta in pochi "
                            "secondi, parte con un tocco e si legge da tutta la palestra.",
        "keywords": "tabata,hiit,wod,intervalli,recupero,pesi,sollevamento,palestra,cronometro,conto alla rovescia",
        "description": """FIT TMR è il timer di allenamento per chi solleva pesi. Niente account, niente feed, niente distrazioni. Solo i timer che usi davvero, con numeri così grandi da leggerli da un capo all'altro della palestra.

EMOM: scegli un intervallo e un numero di round. Predefinito: 60 secondi × 10.
AMRAP: imposta un tempo limite e tocca un grande pulsante per contare ogni round. Niente più conti a mente.
RECUPERO: un conto alla rovescia per il recupero tra le serie pesanti. Predefinito: 90 secondi.
INTERVALLI: fasi di lavoro e di recupero che si ripetono, e tutto lo schermo cambia colore così sai sempre a che punto sei.

Ogni allenamento inizia con un conto alla rovescia di 3 secondi. I bip a 3, 2, 1 cadono dentro ogni intervallo, quindi l'allenamento dura esattamente quanto hai impostato. Metti in pausa e riprendi all'istante, oppure azzera per tornare alle tue impostazioni.

Gli avvisi suonano sopra la tua musica. Su iPhone e Apple Watch ogni avviso arriva anche come vibrazione al polso o in tasca. Suono e vibrazione hanno interruttori separati: puoi silenziare i bip e continuare a sentire il conto. Lo schermo resta acceso finché l'allenamento è in corso.

Salva gli allenamenti che ripeti come preset con nome su iPhone e iPad e avviali con un tocco. FIT TMR ricorda, su ogni dispositivo, l'ultima impostazione di ogni timer e le tue scelte di suono e vibrazione.

Funziona completamente offline su iPhone, iPad e Apple Watch, in 11 lingue. Le impostazioni restano sul tuo dispositivo. Nessuna registrazione e nessun dato raccolto.""",
        "category": "Health & Fitness (Salute e benessere)",
        "privacy": "Data Not Collected (Nessun dato raccolto)",
    },
    "pt-BR": {
        **_COMMON,
        "language": "Portuguese, Brazil (pt-BR)",
        "subtitle": "Timer EMOM, AMRAP e intervalos",
        "promotional_text": "Timers grandes e claros para EMOM, AMRAP, descanso e intervalos. Configure em segundos, "
                            "comece com um toque e leia de longe na academia.",
        "keywords": "tabata,hiit,wod,intervalo,descanso,musculação,levantamento,academia,cronômetro,contagem,treino",
        "description": """FIT TMR é o timer de treino para quem levanta peso. Sem conta, sem feed, sem distrações. Só os timers que você realmente usa, com números grandes o bastante para ler do outro lado da academia.

EMOM: escolha um intervalo e um número de rodadas. Padrão: 60 segundos × 10.
AMRAP: defina um tempo limite e toque em um botão enorme para contar cada rodada. Nada de contar de cabeça.
DESCANSO: uma contagem regressiva de recuperação entre séries pesadas. Padrão: 90 segundos.
INTERVALOS: fases de esforço e descanso que se repetem, e a tela inteira muda de cor para você saber sempre onde está.

Todo treino começa com uma contagem de preparação de 3 segundos. Os bipes em 3, 2, 1 caem dentro de cada intervalo, então o treino dura exatamente o que você configurou. Pause e retome na hora, ou reinicie para voltar às suas configurações.

Os avisos tocam por cima da sua música. No iPhone e no Apple Watch, cada aviso também vem como vibração no pulso ou no bolso. Som e vibração têm botões separados: silencie os bipes e continue sentindo a contagem. A tela fica ligada enquanto o treino estiver rodando.

Salve os treinos que você repete como predefinições com nome no iPhone e no iPad e comece qualquer um com um toque. O FIT TMR lembra, em cada aparelho, a última configuração de cada timer e suas escolhas de som e vibração.

Funciona totalmente offline no iPhone, iPad e Apple Watch, em 11 idiomas. Suas configurações ficam no seu aparelho. Sem cadastro e sem coleta de dados.""",
        "category": "Health & Fitness (Saúde e fitness)",
        "privacy": "Data Not Collected (Nenhum dado coletado)",
    },
    "ru": {
        **_COMMON,
        "language": "Russian (ru)",
        "subtitle": "Таймер EMOM, AMRAP и HIIT",
        "promotional_text": "Крупные и понятные таймеры для EMOM, AMRAP, отдыха и интервалов. Настройка за секунды, "
                            "старт одним касанием, видно с другого конца зала.",
        "keywords": "табата,hiit,wod,интервалы,отдых,штанга,тяжелая атлетика,спортзал,секундомер,обратный отсчет",
        "description": """FIT TMR — таймер для тех, кто тренируется с весами. Без аккаунтов, лент и лишнего. Только нужные таймеры и цифры, которые видно с другого конца зала.

EMOM: выберите интервал и число раундов. По умолчанию 60 секунд × 10.
AMRAP: задайте лимит времени и считайте раунды нажатием на большую кнопку. Не нужно держать счет в голове.
ОТДЫХ: обратный отсчет восстановления между тяжелыми подходами. По умолчанию 90 секунд.
ИНТЕРВАЛЫ: чередование работы и отдыха, а весь экран меняет цвет, чтобы вы всегда видели текущую фазу.

Каждая тренировка начинается с 3-секундной подготовки. Сигналы на 3, 2, 1 звучат внутри каждого интервала, поэтому тренировка длится ровно столько, сколько вы задали. Пауза и продолжение — мгновенно, а сброс возвращает ваши настройки.

Сигналы звучат поверх вашей музыки. На iPhone и Apple Watch каждый сигнал также сопровождается вибрацией на запястье или в кармане. У звука и вибрации отдельные переключатели: можно выключить звук и по-прежнему чувствовать отсчет. Экран не гаснет, пока идет тренировка.

Сохраняйте повторяющиеся тренировки как именованные шаблоны на iPhone и iPad и запускайте их одним касанием. FIT TMR запоминает на каждом устройстве последние настройки каждого таймера, а также звук и вибрацию.

Работает полностью офлайн на iPhone, iPad и Apple Watch, на 11 языках. Настройки остаются на вашем устройстве. Регистрация не нужна, данные не собираются.""",
        "category": "Health & Fitness (Здоровье и фитнес)",
        "privacy": "Data Not Collected (Данные не собираются)",
    },
    "ja": {
        **_COMMON,
        "language": "Japanese (ja)",
        "subtitle": "EMOM・AMRAP・インターバルタイマー",
        "promotional_text": "EMOM、AMRAP、休憩、インターバルに使える、大きく見やすいタイマー。数秒で設定、ワンタップで開始、"
                            "ジムの離れた場所からでも読めます。",
        "keywords": "タバタ,hiit,wod,インターバル,休憩,筋トレ,ウエイト,パワーリフティング,ジム,ストップウォッチ,カウントダウン",
        "description": """FIT TMRは、ウエイトトレーニングをする人のためのワークアウトタイマーです。アカウントもフィードも余計なものもありません。本当に使うタイマーだけを、ジムの反対側からでも読める大きな数字で表示します。

EMOM：インターバルとラウンド数を選びます。初期設定は60秒 × 10。
AMRAP：制限時間を決め、大きなボタンをタップして各ラウンドを数えます。頭の中で数える必要はありません。
休憩：重いセットの間の回復用カウントダウン。初期設定は90秒。
インターバル：運動と休憩を繰り返します。画面全体の色が変わるので、今どのフェーズかがすぐにわかります。

どのワークアウトも3秒の準備カウントから始まります。3、2、1のビープ音は各インターバルの中で鳴るため、ワークアウトは設定した時間ちょうどで終わります。一時停止と再開はすぐにでき、リセットすると設定に戻ります。

合図は音楽に重ねて鳴ります。iPhoneとApple Watchでは、合図ごとに手首やポケットに振動でも伝えます。サウンドと振動は別々にオンオフできるので、ビープ音を消してもカウントを感じられます。ワークアウト中は画面がスリープしません。

繰り返すワークアウトは、iPhoneとiPadで名前付きのプリセットとして保存し、ワンタップで開始できます。FIT TMRは、各タイマーの最後の設定とサウンド・振動の設定をデバイスごとに記憶します。

iPhone、iPad、Apple Watchで完全オフラインで動作し、11言語に対応。設定はデバイス内に保存されます。登録は不要で、データは一切収集しません。""",
        "category": "Health & Fitness (ヘルスケア/フィットネス)",
        "privacy": "Data Not Collected (データの収集なし)",
    },
    "ko": {
        **_COMMON,
        "language": "Korean (ko)",
        "subtitle": "EMOM·AMRAP·인터벌 타이머",
        "promotional_text": "EMOM, AMRAP, 휴식, 인터벌을 위한 크고 선명한 타이머. 몇 초 만에 설정하고 한 번 탭으로 시작하며 "
                            "체육관 멀리서도 읽을 수 있습니다.",
        "keywords": "타바타,hiit,wod,인터벌,휴식,웨이트,역도,파워리프팅,헬스장,스톱워치,카운트다운,운동",
        "description": """FIT TMR은 무게를 드는 사람을 위한 운동 타이머입니다. 계정도, 피드도, 군더더기도 없습니다. 정말 쓰는 타이머만, 체육관 반대편에서도 보이는 큰 숫자로 보여 줍니다.

EMOM: 인터벌과 라운드 수를 고릅니다. 기본값은 60초 × 10입니다.
AMRAP: 제한 시간을 정하고 큰 버튼을 탭해 라운드를 셉니다. 머릿속으로 셀 필요가 없습니다.
휴식: 무거운 세트 사이의 회복 카운트다운입니다. 기본값은 90초입니다.
인터벌: 운동과 휴식이 반복되며, 화면 전체의 색이 바뀌어 지금 어느 단계인지 늘 알 수 있습니다.

모든 운동은 3초 준비 카운트로 시작합니다. 3, 2, 1 신호음은 각 인터벌 안에서 울리므로 운동은 설정한 시간만큼 정확히 진행됩니다. 일시 정지와 재개는 즉시 되고, 재설정하면 설정값으로 돌아갑니다.

신호는 음악 위에 겹쳐 울립니다. iPhone과 Apple Watch에서는 신호마다 손목이나 주머니에 진동도 전해집니다. 소리와 진동은 따로 켜고 끌 수 있어 신호음을 꺼도 카운트를 느낄 수 있습니다. 운동 중에는 화면이 꺼지지 않습니다.

자주 하는 운동은 iPhone과 iPad에서 이름을 붙인 프리셋으로 저장하고 한 번 탭으로 시작하세요. FIT TMR은 기기마다 각 타이머의 마지막 설정과 소리 및 진동 설정을 기억합니다.

iPhone, iPad, Apple Watch에서 완전히 오프라인으로 작동하며 11개 언어를 지원합니다. 설정은 기기에만 저장됩니다. 가입이 필요 없고 어떤 데이터도 수집하지 않습니다.""",
        "category": "Health & Fitness (건강 및 피트니스)",
        "privacy": "Data Not Collected (데이터를 수집하지 않음)",
    },
    "zh-Hans": {
        **_COMMON,
        "language": "Chinese, Simplified (zh-Hans)",
        "subtitle": "EMOM、AMRAP 和间歇训练计时器",
        "promotional_text": "为 EMOM、AMRAP、休息和间歇训练打造的大字清晰计时器。几秒完成设置，一点即开始，"
                            "在健身房远处也能看清。",
        "keywords": "塔巴塔,hiit,wod,间歇,休息,力量训练,举重,健身房,秒表,倒计时,训练计时",
        "description": """FIT TMR 是为举铁人群打造的训练计时器。没有账户，没有信息流，没有多余功能。只有你真正会用的计时器，数字大到在健身房另一头也能看清。

EMOM：选择间歇时长和轮数。默认 60 秒 × 10。
AMRAP：设定时间上限，点按一个大按钮记录每一轮。不用再在心里数。
休息：重组之间的恢复倒计时。默认 90 秒。
间歇：训练和休息交替进行，整个屏幕会变色，让你随时知道当前阶段。

每次训练都从 3 秒准备倒数开始。3、2、1 提示音在每个间歇之内响起，因此训练时长与设定完全一致。可以随时暂停和继续，也可以重置回到你的设置。

提示音会叠加在你的音乐之上。在 iPhone 和 Apple Watch 上，每个提示还会通过手腕或口袋里的振动传达。声音和振动有各自的开关：关掉提示音也能感受到倒数。训练进行时屏幕保持常亮。

在 iPhone 和 iPad 上把常做的训练保存为命名预设，一点即可开始。FIT TMR 会在每台设备上记住每个计时器的上次设置以及声音和振动选择。

在 iPhone、iPad 和 Apple Watch 上完全离线运行，支持 11 种语言。设置只保存在你的设备上。无需注册，不收集任何数据。""",
        "category": "Health & Fitness (健康健美)",
        "privacy": "Data Not Collected (未收集数据)",
    },
    "zh-Hant": {
        **_COMMON,
        "language": "Chinese, Traditional (zh-Hant)",
        "subtitle": "EMOM、AMRAP 與間歇訓練計時器",
        "promotional_text": "為 EMOM、AMRAP、休息與間歇訓練打造的大字清晰計時器。幾秒完成設定，一點即開始，"
                            "在健身房遠處也看得清楚。",
        "keywords": "塔巴塔,hiit,wod,間歇,休息,重量訓練,舉重,健身房,碼錶,倒數計時,訓練計時",
        "description": """FIT TMR 是為舉重訓練者打造的訓練計時器。沒有帳號，沒有動態，沒有多餘功能。只有你真正會用的計時器，數字大到在健身房另一頭也看得清楚。

EMOM：選擇間歇長度和回合數。預設 60 秒 × 10。
AMRAP：設定時間上限，點一下大按鈕記錄每一回合。不必在心裡默數。
休息：大重量組數之間的恢復倒數。預設 90 秒。
間歇：訓練與休息交替進行，整個螢幕會變色，讓你隨時知道目前階段。

每次訓練都從 3 秒準備倒數開始。3、2、1 提示音在每個間歇之內響起，所以訓練時間與設定完全相同。可以立即暫停和繼續，也可以重置回到你的設定。

提示音會疊在你的音樂上。在 iPhone 和 Apple Watch 上，每個提示也會以手腕或口袋裡的震動傳達。聲音和震動有各自的開關：關掉提示音也能感受到倒數。訓練進行時螢幕保持開啟。

在 iPhone 和 iPad 上把常做的訓練存成具名預設，一點即可開始。FIT TMR 會在每部裝置上記住每個計時器的上次設定，以及聲音和震動選擇。

在 iPhone、iPad 和 Apple Watch 上完全離線運作，支援 11 種語言。設定只會留在你的裝置上。無需註冊，也不收集任何資料。""",
        "category": "Health & Fitness (健康與健身)",
        "privacy": "Data Not Collected (未收集資料)",
    },
}

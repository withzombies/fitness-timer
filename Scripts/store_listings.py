"""App Store listing copy for every App Store language, English first.

Each entry uses the same terms as the app's String Catalog (mode names, phases, presets, haptics), so the store
page and the app agree. Spanish is neutral Spanish for the Spain and Mexico App Store localizations; the support
and privacy URLs stay the English pages. `store_assets.py` writes one listing file per entry:
`Marketing/AppStore/listing.md` for English and `listing-<language>.md` for the others.
"""

from typing import Dict

_COMMON = {"age_rating": "4+"}

LISTINGS: Dict[str, Dict[str, str]] = {
    "en": {
        **_COMMON,
        "subtitle": "EMOM, AMRAP & Interval Timer",
        "promotional_text": "Big, clear timers for EMOM, AMRAP, rest and intervals. "
                            "Set it in seconds, start in one tap, and read it from across the gym.",
        "keywords": "tabata,hiit,wod,rest,barbell,lifting,weightlifting,powerlifting,gym,stopwatch,countdown,workout",
        "description": """FIT TMR is the workout timer for people who lift. No accounts, no feeds, no clutter. Just the timers you actually use, with numbers big enough to read from across the gym.

EMOM: Pick an interval and a number of rounds. Defaults to 60 seconds × 10.
AMRAP: Set a time cap and tap one giant button to count each round. No keeping score in your head.
REST: A recovery countdown between heavy sets. Defaults to 90 seconds.
INTERVALS: Work and rest phases that repeat, with the whole screen changing color so you always know where you are.

Every workout starts with a 3-second get-ready count. Beeps on 3, 2, 1 land inside each interval, so your workout is exactly as long as you set it. Pause and resume instantly, or reset back to your settings.

Cues play over your music. On iPhone and Apple Watch, each cue also taps your wrist or pocket with a haptic. Sound and haptics have separate switches, so you can mute the beeps and still feel the count. Your screen stays awake while a workout is running.

Save the workouts you repeat as named presets on iPhone and iPad, then start one in a single tap. FIT TMR remembers your last setup for each timer and your sound and haptic choices, on each device.

Works fully offline on iPhone, iPad and Apple Watch, in 11 languages. Settings stay on your device. Nothing to sign up for, and no data collected.""",
        "category": "Health & Fitness",
        "privacy": "Data Not Collected",
    },
    "es": {
        **_COMMON,
        "language": 'Spanish (es-ES, es-MX)',
        "subtitle": 'Temporizador EMOM y AMRAP',
        "promotional_text": 'Temporizadores grandes y claros para EMOM, AMRAP, descanso e intervalos. Configúralo en '
                            'segundos, empieza con un toque y léelo desde lejos.',
        "keywords": 'tabata,hiit,wod,intervalos,descanso,pesas,halterofilia,gimnasio,cronómetro,cuenta '
                    'atrás,regresiva',
        "description": """FIT TMR es el temporizador de entrenamiento para quienes levantan pesas. Sin cuentas, sin feeds, sin distracciones. Solo los temporizadores que de verdad usas, con números tan grandes que se leen desde el otro lado del gimnasio.

EMOM: elige un intervalo y un número de rondas. Por defecto, 60 segundos × 10.
AMRAP: fija un tiempo límite y toca un botón gigante para contar cada ronda. Sin llevar la cuenta de memoria.
DESCANSO: una cuenta atrás de recuperación entre series pesadas. Por defecto, 90 segundos.
INTERVALOS: fases de trabajo y descanso que se repiten, y toda la pantalla cambia de color para que siempre sepas dónde estás.

Cada entrenamiento empieza con una cuenta de preparación de 3 segundos. Los pitidos en 3, 2, 1 suenan dentro de cada intervalo, así que tu entrenamiento dura exactamente lo que configuraste. Pausa y reanuda al instante, o reinicia para volver a tu configuración.

Los avisos suenan por encima de tu música. En iPhone y Apple Watch, cada aviso también te da un toque de vibración en la muñeca o en el bolsillo. El sonido y la vibración tienen interruptores separados, así que puedes silenciar los pitidos y seguir sintiendo la cuenta. La pantalla no se apaga mientras haya un entrenamiento en marcha.

Guarda los entrenamientos que repites como preajustes con nombre en iPhone y iPad, y empieza uno con un solo toque. FIT TMR recuerda tu última configuración de cada temporizador y tus preferencias de sonido y vibración, en cada dispositivo.

Funciona sin conexión en iPhone, iPad y Apple Watch, en 11 idiomas. Tus ajustes se quedan en tu dispositivo. No hace falta registrarse y no se recopila ningún dato.""",
        "category": 'Health & Fitness (Salud y forma física)',
        "privacy": 'Data Not Collected (No se recopilan datos)',
    },
    "de": {
        **_COMMON,
        "language": 'German (de-DE)',
        "subtitle": 'EMOM, AMRAP & Intervall-Timer',
        "promotional_text": 'Große, klare Timer für EMOM, AMRAP, Erholung und Intervalle. In Sekunden eingestellt, '
                            'mit einem Tipp gestartet und quer durchs Studio lesbar.',
        "keywords": 'tabata,hiit,wod,satzpause,stoppuhr,countdown,krafttraining,kraftsport,gewichtheben,fitnessstudio',
        "description": """FIT TMR ist der Trainings-Timer für alle, die Gewichte heben. Kein Konto, kein Feed, kein Ballast. Nur die Timer, die du wirklich nutzt, mit Zahlen, die du quer durchs Studio lesen kannst.

EMOM: Wähle ein Intervall und die Anzahl der Runden. Standard: 60 Sekunden × 10.
AMRAP: Lege ein Zeitlimit fest und zähle jede Runde mit einem Tipp auf den großen Button. Kein Mitzählen im Kopf.
ERHOLUNG: Ein Countdown für die Pause zwischen schweren Sätzen. Standard: 90 Sekunden.
INTERVALLE: Belastung und Erholung im Wechsel, und der ganze Bildschirm wechselt die Farbe, damit du immer weißt, wo du bist.

Jedes Training beginnt mit 3 Sekunden Vorlauf zum Bereitmachen. Die Pieptöne bei 3, 2, 1 liegen innerhalb jedes Intervalls, so dauert dein Training genau so lange, wie du es eingestellt hast. Pausieren und Fortsetzen geht sofort, oder du setzt alles auf deine Einstellungen zurück.

Die Signale sind auch bei laufender Musik zu hören. Auf iPhone und Apple Watch spürst du jedes Signal zusätzlich als haptisches Signal am Handgelenk oder in der Tasche. Ton und Haptik haben getrennte Schalter, du kannst also die Töne stummschalten und den Countdown trotzdem spüren. Der Bildschirm bleibt an, solange ein Training läuft.

Speichere Trainings, die du wiederholst, als benannte Vorlagen auf iPhone und iPad und starte sie mit einem Tipp. FIT TMR merkt sich auf jedem Gerät deine letzte Einstellung für jeden Timer sowie deine Einstellungen für Ton und Haptik.

Funktioniert komplett offline auf iPhone, iPad und Apple Watch, in 11 Sprachen. Deine Einstellungen bleiben auf deinem Gerät. Keine Anmeldung, und es werden keine Daten erhoben.""",
        "category": 'Health & Fitness (Gesundheit und Fitness)',
        "privacy": 'Data Not Collected (Keine Daten erfasst)',
    },
    "fr": {
        **_COMMON,
        "language": 'French (fr-FR)',
        "subtitle": 'Minuteur EMOM, AMRAP et HIIT',
        "promotional_text": 'Des minuteurs grands et clairs pour EMOM, AMRAP, repos et intervalles. Réglez en '
                            'quelques secondes, lancez d’une touche et lisez l’écran de loin dans la salle.',
        "keywords": 'tabata,wod,fractionné,intervalles,repos,musculation,cross training,chrono,compte à '
                    'rebours,séance',
        "description": """FIT TMR est le minuteur d’entraînement pour les adeptes de la musculation et du cross-training. Pas de compte, pas de fil d’actualité, rien de superflu. Juste les minuteurs que vous utilisez vraiment, avec des chiffres lisibles d’un bout à l’autre de la salle.

EMOM : choisissez un intervalle et un nombre de tours. Par défaut, 60 secondes × 10.
AMRAP : fixez un temps limite et touchez un grand bouton pour compter chaque tour. Plus besoin de compter de tête.
REPOS : un compte à rebours de récupération entre les séries lourdes. Par défaut, 90 secondes.
INTERVALLES : des phases d’effort et de repos qui se répètent, et tout l’écran change de couleur pour que vous sachiez toujours où vous en êtes.

Chaque séance commence par un décompte de préparation de 3 secondes. Les bips à 3, 2, 1 tombent à l’intérieur de chaque intervalle : votre séance dure exactement le temps réglé. Mettez en pause et reprenez instantanément, ou réinitialisez pour revenir à vos réglages.

Les signaux se superposent à votre musique. Sur iPhone et Apple Watch, chaque signal s’accompagne aussi d’une vibration au poignet ou dans la poche. Le son et les vibrations se règlent séparément : coupez les bips et sentez quand même le décompte. L’écran reste allumé pendant une séance.

Enregistrez les séances que vous répétez comme préréglages nommés sur iPhone et iPad, puis lancez-les d’une seule touche. FIT TMR retient, sur chaque appareil, votre dernier réglage de chaque minuteur et vos choix de son et de vibrations.

Fonctionne entièrement hors ligne sur iPhone, iPad et Apple Watch, en 11 langues. Vos réglages restent sur votre appareil. Aucune inscription, et aucune donnée n’est collectée.""",
        "category": 'Health & Fitness (Forme et santé)',
        "privacy": 'Data Not Collected (Aucune donnée collectée)',
    },
    "it": {
        **_COMMON,
        "language": 'Italian (it)',
        "subtitle": 'Timer EMOM, AMRAP e intervalli',
        "promotional_text": 'Timer grandi e chiari per EMOM, AMRAP, recupero e intervalli. Si imposta in pochi '
                            'secondi, parte con un tocco e si legge da tutta la palestra.',
        "keywords": 'tabata,hiit,wod,recupero,allenamento,pesi,palestra,cronometro,conto alla rovescia,powerlifting',
        "description": """FIT TMR è il timer di allenamento per chi solleva pesi. Niente account, niente feed, niente distrazioni. Solo i timer che usi davvero, con numeri così grandi da leggerli da un capo all'altro della palestra.

EMOM: scegli un intervallo e un numero di round. Predefinito: 60 secondi × 10.
AMRAP: imposta un tempo limite e tocca un grande pulsante per contare ogni round. Niente più conti a mente.
RECUPERO: un conto alla rovescia per il recupero tra le serie pesanti. Predefinito: 90 secondi.
INTERVALLI: fasi di lavoro e di recupero che si ripetono, e tutto lo schermo cambia colore così sai sempre a che punto sei.

Ogni allenamento inizia con 3 secondi di preparazione. I bip a 3, 2, 1 cadono dentro ogni intervallo, quindi l'allenamento dura esattamente quanto hai impostato. Metti in pausa e riprendi all'istante, oppure azzera per tornare alle tue impostazioni.

I segnali suonano sopra la tua musica. Su iPhone e Apple Watch ogni segnale arriva anche come vibrazione al polso o in tasca. Suono e vibrazione hanno interruttori separati: puoi disattivare i bip e continuare a sentire il conto con la vibrazione. Lo schermo resta acceso finché l'allenamento è in corso.

Salva gli allenamenti che ripeti come preset con nome su iPhone e iPad e avviali con un tocco. FIT TMR ricorda, su ogni dispositivo, l'ultima impostazione di ogni timer e le tue scelte di suono e vibrazione.

Funziona completamente offline su iPhone, iPad e Apple Watch, in 11 lingue. Le impostazioni restano sul tuo dispositivo. Nessuna registrazione e nessun dato raccolto.""",
        "category": 'Health & Fitness (Salute e benessere)',
        "privacy": 'Data Not Collected (Nessun dato raccolto)',
    },
    "pt-BR": {
        **_COMMON,
        "language": 'Portuguese, Brazil (pt-BR)',
        "subtitle": 'Timer EMOM, AMRAP e intervalos',
        "promotional_text": 'Timers grandes e claros para EMOM, AMRAP, descanso e intervalos. Configure em segundos, '
                            'comece com um toque e leia de longe na academia.',
        "keywords": 'tabata,hiit,wod,intervalo,descanso,musculação,levantamento,academia,cronômetro,temporizador,trei'
                    'no',
        "description": """FIT TMR é o timer de treino para quem levanta peso. Sem conta, sem feed, sem distrações. Só os timers que você realmente usa, com números grandes o bastante para ler do outro lado da academia.

EMOM: escolha um intervalo e um número de rodadas. Padrão: 60 segundos × 10.
AMRAP: defina um tempo limite e toque em um botão enorme para contar cada rodada. Nada de contar de cabeça.
DESCANSO: uma contagem regressiva de recuperação entre séries pesadas. Padrão: 90 segundos.
INTERVALOS: fases de esforço e descanso que se repetem, e a tela inteira muda de cor para você saber sempre onde está.

Todo treino começa com uma contagem de preparação de 3 segundos. Os bipes em 3, 2, 1 caem dentro de cada intervalo, então o treino dura exatamente o que você configurou. Pause e retome na hora, ou zere o timer para voltar às suas configurações.

Os avisos tocam por cima da sua música. No iPhone e no Apple Watch, cada aviso também vem como vibração no pulso ou no bolso. Som e vibração têm botões separados: silencie os bipes e continue sentindo a contagem. A tela fica ligada enquanto o treino estiver rodando.

Salve os treinos que você repete como predefinições com nome no iPhone e no iPad e comece qualquer um com um toque. O FIT TMR lembra, em cada aparelho, a última configuração de cada timer e suas escolhas de som e vibração.

Funciona totalmente offline no iPhone, iPad e Apple Watch, em 11 idiomas. Suas configurações ficam no seu aparelho. Sem cadastro e sem coleta de dados.""",
        "category": 'Health & Fitness (Saúde e fitness)',
        "privacy": 'Data Not Collected (Nenhum dado coletado)',
    },
    "ru": {
        **_COMMON,
        "language": 'Russian (ru)',
        "subtitle": 'Таймер EMOM, AMRAP и HIIT',
        "promotional_text": 'Крупные и понятные таймеры для EMOM, AMRAP, отдыха и интервалов. Настройка за секунды, '
                            'старт одним касанием, видно с другого конца зала.',
        "keywords": 'табата,кроссфит,hiit,wod,интервальный,штанга,пауэрлифтинг,тяжелая атлетика,спортзал,секундомер',
        "description": """FIT TMR — таймер для тех, кто тренируется с весами. Без аккаунтов, лент и лишнего. Только нужные таймеры и цифры, которые видно с другого конца зала.

EMOM: выберите интервал и число раундов. По умолчанию 60 секунд × 10.
AMRAP: задайте лимит времени и считайте раунды нажатием на большую кнопку. Не нужно держать счет в голове.
ОТДЫХ: обратный отсчет восстановления между тяжелыми подходами. По умолчанию 90 секунд.
ИНТЕРВАЛЫ: чередование нагрузки и отдыха, а весь экран меняет цвет, чтобы вы всегда видели текущую фазу.

Каждая тренировка начинается с 3-секундной подготовки. Сигналы на 3, 2, 1 звучат внутри каждого интервала, поэтому тренировка длится ровно столько, сколько вы задали. Пауза и продолжение — мгновенно, а сброс возвращает ваши настройки.

Сигналы звучат поверх вашей музыки. На iPhone и Apple Watch каждый сигнал также сопровождается вибрацией на запястье или в кармане. У звука и вибрации отдельные переключатели: можно выключить звук и по-прежнему чувствовать отсчет. Экран не гаснет, пока идет тренировка.

Сохраняйте повторяющиеся тренировки как шаблоны с названиями на iPhone и iPad и запускайте их одним касанием. FIT TMR запоминает на каждом устройстве последние настройки каждого таймера, а также звук и вибрацию.

Работает полностью офлайн на iPhone, iPad и Apple Watch, на 11 языках. Настройки остаются на вашем устройстве. Регистрация не нужна, данные не собираются.""",
        "category": 'Health & Fitness (Здоровье и фитнес)',
        "privacy": 'Data Not Collected (Данные не собираются)',
    },
    "ja": {
        **_COMMON,
        "language": 'Japanese (ja)',
        "subtitle": 'EMOM・AMRAP・インターバルタイマー',
        "promotional_text": 'EMOM、AMRAP、休憩、インターバルに使える、大きく見やすいタイマー。数秒で設定、ワンタップで開始、ジムの離れた場所からでも読めます。',
        "keywords": 'タバタ,hiit,wod,休憩,レスト,筋トレ,ウエイト,バーベル,パワーリフティング,ジム,ストップウォッチ,カウントダウン,ワークアウト',
        "description": """FIT TMRは、ウエイトトレーニングをする人のためのワークアウトタイマーです。アカウントもフィードも余計なものもありません。本当に使うタイマーだけを、ジムの反対側からでも読める大きな数字で表示します。

EMOM：インターバルとラウンド数を選びます。初期設定は60秒 × 10。
AMRAP：制限時間を決め、大きなボタンをタップして各ラウンドを数えます。頭の中で数える必要はありません。
休憩：重いセットの間の回復用カウントダウン。初期設定は90秒。
インターバル：運動と休憩を繰り返します。画面全体の色が変わるので、今どのフェーズかがすぐにわかります。

どのワークアウトも3秒の準備カウントから始まります。3、2、1のビープ音は各インターバルの中で鳴るため、ワークアウトは設定した時間ちょうどで終わります。一時停止と再開はすぐにでき、リセットすると設定に戻ります。

合図は音楽に重ねて鳴ります。iPhoneとApple Watchでは、合図ごとに手首やポケットに振動でも伝えます。サウンドと振動は別々にオンオフできるので、ビープ音を消してもカウントを感じられます。ワークアウト中は画面がスリープしません。

繰り返すワークアウトは、iPhoneとiPadで名前付きのプリセットとして保存し、ワンタップで開始できます。FIT TMRは、各タイマーの最後の設定とサウンド・振動の設定をデバイスごとに記憶します。

iPhone、iPad、Apple Watchで完全オフラインで動作し、11言語に対応。設定はデバイス内に保存されます。登録は不要で、データは一切収集しません。""",
        "category": 'Health & Fitness (ヘルスケア/フィットネス)',
        "privacy": 'Data Not Collected (データの収集なし)',
    },
    "ko": {
        **_COMMON,
        "language": 'Korean (ko)',
        "subtitle": 'EMOM·AMRAP·인터벌 타이머',
        "promotional_text": 'EMOM, AMRAP, 휴식, 인터벌을 위한 크고 선명한 타이머. 몇 초 만에 설정하고 탭 한 번으로 시작하세요. 체육관 반대편에서도 한눈에 보입니다.',
        "keywords": '타바타,hiit,wod,휴식타이머,운동타이머,헬스,헬스장,웨이트,역도,파워리프팅,스톱워치,카운트다운,홈트',
        "description": """FIT TMR은 웨이트 트레이닝을 하는 사람을 위한 운동 타이머입니다. 계정도, 피드도, 군더더기도 없습니다. 실제로 쓰는 타이머만, 체육관 반대편에서도 보이는 큰 숫자로 보여 줍니다.

EMOM: 인터벌과 라운드 수를 고릅니다. 기본값은 60초 × 10입니다.
AMRAP: 제한 시간을 정하고 큰 버튼을 탭해 라운드를 셉니다. 머릿속으로 셀 필요가 없습니다.
휴식: 고중량 세트 사이의 휴식 카운트다운입니다. 기본값은 90초입니다.
인터벌: 운동과 휴식이 반복되며, 화면 전체의 색이 바뀌어 지금 어느 단계인지 늘 알 수 있습니다.

모든 운동은 3초 준비 카운트로 시작합니다. 3, 2, 1 신호음은 각 인터벌 안에서 울리므로 운동은 설정한 시간만큼 정확히 진행됩니다. 바로 일시 정지하고 재개할 수 있으며, 재설정하면 처음 설정으로 돌아갑니다.

음악을 들으면서도 신호음이 들립니다. iPhone과 Apple Watch에서는 신호마다 손목이나 주머니에 진동도 전해집니다. 소리와 진동은 따로 켜고 끌 수 있어 신호음을 꺼도 카운트를 느낄 수 있습니다. 운동 중에는 화면이 꺼지지 않습니다.

자주 하는 운동은 iPhone과 iPad에서 이름을 붙인 프리셋으로 저장하고 탭 한 번으로 시작하세요. FIT TMR은 기기마다 각 타이머의 마지막 설정과 소리 및 진동 설정을 기억합니다.

iPhone, iPad, Apple Watch에서 완전히 오프라인으로 작동하며 11개 언어를 지원합니다. 설정은 기기에만 저장됩니다. 가입이 필요 없고 어떤 데이터도 수집하지 않습니다.""",
        "category": 'Health & Fitness (건강 및 피트니스)',
        "privacy": 'Data Not Collected (데이터를 수집하지 않음)',
    },
    "zh-Hans": {
        **_COMMON,
        "language": 'Chinese, Simplified (zh-Hans)',
        "subtitle": 'EMOM、AMRAP 和间歇训练计时器',
        "promotional_text": '为 EMOM、AMRAP、休息和间歇训练打造的大字清晰计时器。几秒完成设置，一点即开始，在健身房远处也能看清。',
        "keywords": 'tabata,塔巴塔,hiit,wod,间歇,组间休息,力量训练,举重,撸铁,健身房,秒表,倒计时,健身计时器',
        "description": """FIT TMR 是为举铁人群打造的训练计时器。没有账户，没有信息流，没有多余功能。只有你真正会用的计时器，数字大到在健身房另一头也能看清。

EMOM：选择间歇时长和轮数。默认 60 秒 × 10。
AMRAP：设定时间上限，点按一个大按钮记录每一轮。不用再在心里数。
休息：大重量组间的恢复倒计时。默认 90 秒。
间歇：训练和休息交替进行，整个屏幕会变色，让你随时知道当前阶段。

每次训练都从 3 秒准备倒数开始。3、2、1 提示音在每个间歇之内响起，因此训练时长与设定完全一致。可以随时暂停和继续，也可以重置回到你的设置。

提示音会叠加在你的音乐之上。在 iPhone 和 Apple Watch 上，每个提示还会以触感在手腕或口袋里提醒你。声音和触感有各自的开关：关掉提示音也能感受到倒数。训练进行时屏幕保持常亮。

在 iPhone 和 iPad 上把常做的训练保存为命名预设，一点即可开始。FIT TMR 会在每台设备上记住每个计时器的上次设置以及声音和触感选择。

在 iPhone、iPad 和 Apple Watch 上完全离线运行，支持 11 种语言。设置只保存在你的设备上。无需注册，不收集任何数据。""",
        "category": 'Health & Fitness (健康健美)',
        "privacy": 'Data Not Collected (未收集数据)',
    },
    "zh-Hant": {
        **_COMMON,
        "language": 'Chinese, Traditional (zh-Hant)',
        "subtitle": 'EMOM、AMRAP 與間歇訓練計時器',
        "promotional_text": '為 EMOM、AMRAP、休息與間歇訓練打造的大字清晰計時器。幾秒完成設定，一點即開始，在健身房遠處也看得清楚。',
        "keywords": 'tabata,hiit,wod,emom,amrap,重訓,重量訓練,健力,舉重,組間休息,健身,健身房,體能訓練,循環訓練,碼錶,倒數計時,運動計時器,休息計時',
        "description": """FIT TMR 是為重訓者打造的訓練計時器。沒有帳號，沒有動態，沒有多餘功能。只有你真正會用的計時器，數字大到在健身房另一頭也看得清楚。

EMOM：選擇間隔長度和回合數。預設 60 秒 × 10。
AMRAP：設定限時，點一下大按鈕記錄每一回合。不必在心裡默數。
休息：大重量組間的恢復倒數。預設 90 秒。
間歇：訓練與休息交替進行，整個螢幕會變色，讓你隨時知道目前階段。

每次訓練都從 3 秒準備倒數開始。3、2、1 提示音在每個間歇之內響起，所以訓練時間與設定完全相同。可以立即暫停和繼續，也可以重置回到你的設定。

提示音會疊在你的音樂上。在 iPhone 和 Apple Watch 上，每個提示也會以觸覺回饋輕敲你的手腕或在口袋裡震動。聲音和觸覺回饋有各自的開關：關掉提示音也能感受到倒數。訓練進行時螢幕保持開啟。

在 iPhone 和 iPad 上把常做的訓練存成具名的預設組，一點即可開始。FIT TMR 會在每部裝置上記住每個計時器的上次設定，以及聲音和觸覺回饋選擇。

在 iPhone、iPad 和 Apple Watch 上完全離線運作，支援 11 種語言。設定只會留在你的裝置上。無需註冊，也不收集任何資料。""",
        "category": 'Health & Fitness (健康與健身)',
        "privacy": 'Data Not Collected (未收集資料)',
    },
}

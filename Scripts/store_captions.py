"""Headlines and lines of the App Store screenshots in every app language.

Each headline is a list of lines, and each line a list of (text, color) spans; a color of None uses the frame's
ink. Translations use the app's own terms from the String Catalog (Work and Rest phases, mode names) and the
register of each language's listing. Keep headline lines short: the composer shrinks a line that is too wide.
"""

from dataclasses import dataclass
from typing import Dict, Optional, Sequence, Tuple

Line = Sequence[Tuple[str, Optional[str]]]


@dataclass(frozen=True)
class Caption:
    headline: Sequence[Line]
    sub: str
    footer: Optional[str] = None


def _two(first: str, second: str, color: Optional[str] = None) -> Sequence[Line]:
    return [[(first, None)], [(second, color)]]


def _phases(work: str, rest: str, repeat: str) -> Sequence[Line]:
    return [[(work, "orange"), (rest, "blue")], [(repeat, None)]]


CAPTIONS: Dict[str, Dict[str, Caption]] = {
    "en": {
        "modes": Caption(_two("Every timer.", "Zero fuss."),
                         "EMOM, AMRAP, Rest and Intervals. Set it, start it, lift."),
        "emom": Caption(_two("Read it from", "across the gym.", "orange"),
                        "Huge numbers and a beep on 3, 2, 1. Every minute, on the minute."),
        "amrap": Caption(_two("Tap to count", "every round.", "orange"),
                         "One giant button. No keeping score in your head."),
        "intervals": Caption(_phases("Work. ", "Rest.", "Repeat."), "The whole screen changes color with each phase."),
        "rest": Caption(_two("Rest between", "heavy sets.", "blue"), "Cues play over your music. Mute them anytime."),
        "watch": Caption(_two("On your", "wrist, too."), "EMOM, AMRAP, Rest and Intervals on Apple Watch.",
                         "Works offline. No account."),
        "ipad": Caption(_two("Big screen. ", "Bigger numbers.", "orange"),
                        "Prop it up at the rack and see every round at a glance."),
    },
    "es": {
        "modes": Caption(_two("Cada temporizador.", "Cero líos."),
                         "EMOM, AMRAP, Descanso e Intervalos. Configúralo, empieza y levanta."),
        "emom": Caption(_two("Números que", "se ven de lejos.", "orange"),
                        "Números enormes y un pitido en 3, 2, 1. Cada minuto, puntual."),
        "amrap": Caption(_two("Toca para contar", "cada ronda.", "orange"),
                         "Un botón gigante. Sin llevar la cuenta de memoria."),
        "intervals": Caption(_phases("Trabajo. ", "Descanso.", "Repite."),
                             "Toda la pantalla cambia de color en cada fase."),
        "rest": Caption(_two("Descansa entre", "series pesadas.", "blue"),
                        "Los avisos suenan sobre tu música. Siléncialos cuando quieras."),
        "watch": Caption(_two("También en", "tu muñeca."), "EMOM, AMRAP, Descanso e Intervalos en el Apple Watch.",
                         "Funciona sin conexión. Sin cuenta."),
        "ipad": Caption(_two("Pantalla grande. ", "Números enormes.", "orange"),
                        "Apóyalo junto al rack y ve cada ronda de un vistazo."),
    },
    "de": {
        "modes": Caption(_two("Jeder Timer.", "Kein Stress."),
                         "EMOM, AMRAP, Erholung und Intervalle. Einstellen, starten, heben."),
        "emom": Caption(_two("Lesbar quer", "durchs Studio.", "orange"),
                        "Riesige Zahlen und ein Piepton bei 3, 2, 1. Jede Minute, auf die Minute."),
        "amrap": Caption(_two("Ein Tipp zählt", "jede Runde.", "orange"),
                         "Ein riesiger Knopf. Kein Mitzählen im Kopf."),
        "intervals": Caption(_phases("Belastung. ", "Erholung.", "Wiederholen."),
                             "Der ganze Bildschirm wechselt mit jeder Phase die Farbe."),
        "rest": Caption(_two("Erholung zwischen", "schweren Sätzen.", "blue"),
                        "Signale laufen über deiner Musik. Jederzeit stummschaltbar."),
        "watch": Caption(_two("Auch an deinem", "Handgelenk."),
                         "EMOM, AMRAP, Erholung und Intervalle auf der Apple Watch.",
                         "Funktioniert offline. Kein Konto."),
        "ipad": Caption(_two("Großer Bildschirm. ", "Größere Zahlen.", "orange"),
                        "Stell es ans Rack und sieh jede Runde auf einen Blick."),
    },
    "fr": {
        "modes": Caption(_two("Tous les minuteurs.", "Zéro prise de tête."),
                         "EMOM, AMRAP, Repos et Intervalles. Réglez, lancez, soulevez."),
        "emom": Caption(_two("Visible de", "toute la salle.", "orange"),
                        "Des chiffres énormes et un bip à 3, 2, 1. Chaque minute, pile à l'heure."),
        "amrap": Caption(_two("Comptez chaque", "tour d'un geste.", "orange"),
                         "Un bouton géant. Plus besoin de compter de tête."),
        "intervals": Caption(_phases("Effort. ", "Repos.", "On recommence."),
                             "Tout l'écran change de couleur à chaque phase."),
        "rest": Caption(_two("Récupérez entre", "les séries lourdes.", "blue"),
                        "Les signaux passent par-dessus votre musique. Coupez-les à tout moment."),
        "watch": Caption(_two("Aussi à", "votre poignet."), "EMOM, AMRAP, Repos et Intervalles sur Apple Watch.",
                         "Fonctionne hors ligne. Sans compte."),
        "ipad": Caption(_two("Grand écran. ", "Chiffres géants.", "orange"),
                        "Posez-le près du rack et voyez chaque tour d'un coup d'œil."),
    },
    "it": {
        "modes": Caption(_two("Ogni timer.", "Niente fronzoli."),
                         "EMOM, AMRAP, Recupero e Intervalli. Imposta, avvia, solleva."),
        "emom": Caption(_two("Si legge", "da lontano.", "orange"),
                        "Numeri enormi e un bip a 3, 2, 1. Ogni minuto, puntuale."),
        "amrap": Caption(_two("Tocca e conta", "ogni round.", "orange"),
                         "Un pulsante gigante. Niente conti a mente."),
        "intervals": Caption(_phases("Lavoro. ", "Recupero.", "Ripeti."),
                             "Tutto lo schermo cambia colore a ogni fase."),
        "rest": Caption(_two("Recupero tra", "serie pesanti.", "blue"),
                        "I segnali suonano sopra la tua musica. Disattivali quando vuoi."),
        "watch": Caption(_two("Anche al", "tuo polso."), "EMOM, AMRAP, Recupero e Intervalli su Apple Watch.",
                         "Funziona offline. Nessun account."),
        "ipad": Caption(_two("Schermo grande. ", "Numeri enormi.", "orange"),
                        "Appoggialo vicino al rack e vedi ogni round a colpo d'occhio."),
    },
    "pt-BR": {
        "modes": Caption(_two("Todo timer.", "Zero complicação."),
                         "EMOM, AMRAP, Descanso e Intervalos. Ajuste, comece e treine."),
        "emom": Caption(_two("Dá para ler", "de longe.", "orange"),
                        "Números enormes e um bipe em 3, 2, 1. Todo minuto, no minuto certo."),
        "amrap": Caption(_two("Toque e conte", "cada rodada.", "orange"),
                         "Um botão gigante. Nada de contar de cabeça."),
        "intervals": Caption(_phases("Esforço. ", "Descanso.", "Repita."),
                             "A tela inteira muda de cor a cada fase."),
        "rest": Caption(_two("Descanse entre", "séries pesadas.", "blue"),
                        "Os avisos tocam junto com a sua música. Silencie quando quiser."),
        "watch": Caption(_two("No seu pulso", "também."), "EMOM, AMRAP, Descanso e Intervalos no Apple Watch.",
                         "Funciona offline. Sem conta."),
        "ipad": Caption(_two("Tela grande. ", "Números maiores.", "orange"),
                        "Apoie perto do rack e veja cada rodada num relance."),
    },
    "ru": {
        "modes": Caption(_two("Все таймеры.", "Ничего лишнего."),
                         "EMOM, AMRAP, Отдых и Интервалы. Настройте, запустите, тренируйтесь."),
        "emom": Caption(_two("Видно через", "весь зал.", "orange"),
                        "Огромные цифры и сигнал на 3, 2, 1. Каждую минуту, точно в срок."),
        "amrap": Caption(_two("Касание —", "плюс раунд.", "orange"),
                         "Одна огромная кнопка. Не нужно считать в уме."),
        "intervals": Caption(_phases("Работа. ", "Отдых.", "Повтор."), "Весь экран меняет цвет в каждой фазе."),
        "rest": Caption(_two("Отдых между", "подходами.", "blue"),
                        "Сигналы звучат поверх музыки. Выключите их в любой момент."),
        "watch": Caption(_two("И на вашем", "запястье."), "EMOM, AMRAP, Отдых и Интервалы на Apple Watch.",
                         "Работает офлайн. Без аккаунта."),
        "ipad": Caption(_two("Большой экран. ", "Крупные цифры.", "orange"),
                        "Поставьте у стойки и следите за каждым раундом одним взглядом."),
    },
    "ja": {
        "modes": Caption(_two("どのタイマーも", "迷わず使える。"),
                         "EMOM、AMRAP、休憩、インターバル。設定して、スタートして、挙げるだけ。"),
        "emom": Caption(_two("ジムの端からでも", "読める。", "orange"),
                        "大きな数字と3、2、1のビープ音。毎分ぴったりに。"),
        "amrap": Caption(_two("タップで", "ラウンドを数える。", "orange"),
                         "大きなボタンがひとつ。頭の中で数える必要はありません。"),
        "intervals": Caption(_phases("運動。", "休憩。", "くり返す。"), "フェーズごとに画面全体の色が変わります。"),
        "rest": Caption(_two("重いセットの", "合間に休憩。", "blue"),
                        "合図は音楽に重ねて鳴ります。いつでもミュートできます。"),
        "watch": Caption(_two("手首でも", "使える。"), "EMOM、AMRAP、休憩、インターバルをApple Watchで。",
                         "オフラインで動作。アカウント不要。"),
        "ipad": Caption(_two("大きな画面。", "もっと大きな数字。", "orange"),
                        "ラックのそばに立てかけて、すべてのラウンドをひと目で。"),
    },
    "ko": {
        "modes": Caption(_two("모든 타이머를", "간편하게."),
                         "EMOM, AMRAP, 휴식, 인터벌. 설정하고 시작하고 들어 올리세요."),
        "emom": Caption(_two("체육관 끝에서도", "잘 보입니다.", "orange"),
                        "큰 숫자와 3, 2, 1 신호음. 매분 정확하게."),
        "amrap": Caption(_two("탭해서", "라운드를 세세요.", "orange"),
                         "커다란 버튼 하나. 머릿속으로 셀 필요가 없습니다."),
        "intervals": Caption(_phases("운동. ", "휴식.", "반복."), "단계마다 화면 전체의 색이 바뀝니다."),
        "rest": Caption(_two("무거운 세트", "사이에 휴식.", "blue"),
                        "신호음은 음악 위로 재생됩니다. 언제든 음소거할 수 있습니다."),
        "watch": Caption(_two("손목에서도", "그대로."), "Apple Watch에서도 EMOM, AMRAP, 휴식, 인터벌.",
                         "오프라인으로 작동. 계정 불필요."),
        "ipad": Caption(_two("큰 화면. ", "더 큰 숫자.", "orange"),
                        "랙 옆에 세워 두고 모든 라운드를 한눈에 확인하세요."),
    },
    "zh-Hans": {
        "modes": Caption(_two("所有计时器，", "简单好用。"), "EMOM、AMRAP、休息和间歇。设好就开练。"),
        "emom": Caption(_two("隔着整个健身房", "也看得清。", "orange"), "超大数字，3、2、1 提示音。每分钟准时开始。"),
        "amrap": Caption(_two("轻点一下，", "记录每一轮。", "orange"), "一个超大按钮。不用再在心里默数。"),
        "intervals": Caption(_phases("训练。", "休息。", "重复。"), "每个阶段，整个屏幕都会变色。"),
        "rest": Caption(_two("大重量组间", "好好休息。", "blue"), "提示音叠加在音乐之上播放，随时可以静音。"),
        "watch": Caption(_two("戴在手腕上", "也能用。"), "在 Apple Watch 上使用 EMOM、AMRAP、休息和间歇。",
                         "离线可用。无需账户。"),
        "ipad": Caption(_two("大屏幕，", "更大的数字。", "orange"), "立在深蹲架旁，每一轮一目了然。"),
    },
    "zh-Hant": {
        "modes": Caption(_two("所有計時器，", "簡單好用。"), "EMOM、AMRAP、休息與間歇。設定好就開練。"),
        "emom": Caption(_two("隔著整間健身房", "也看得清楚。", "orange"), "超大數字，3、2、1 提示音。每分鐘準時開始。"),
        "amrap": Caption(_two("輕點一下，", "記錄每個回合。", "orange"), "一個超大按鈕。不必在心裡默數。"),
        "intervals": Caption(_phases("訓練。", "休息。", "重複。"), "每個階段，整個螢幕都會變色。"),
        "rest": Caption(_two("大重量組間", "好好休息。", "blue"), "提示音會疊加在音樂上播放，隨時可以靜音。"),
        "watch": Caption(_two("戴在手腕上", "也能用。"), "在 Apple Watch 上使用 EMOM、AMRAP、休息與間歇。",
                         "可離線使用。無需帳號。"),
        "ipad": Caption(_two("大螢幕，", "更大的數字。", "orange"), "立在深蹲架旁，每個回合一目了然。"),
    },
}

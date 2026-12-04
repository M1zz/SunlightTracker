#!/usr/bin/env python3
"""스토어 스크린샷 원본 캡처 — 시뮬레이터에 예시 기록을 실행 인자로 넣고 언어마다 찍는다.

사용법: python3 scripts/capture_screenshots.py <iphone|ipad|watch> <시뮬레이터 UDID> [로케일 ...]   (없으면 전부)
결과:   docs/screenshots/raw/<로케일>/NN-….png   ·  docs/screenshots/raw/<로케일>-ipad/NN-….png
        docs/screenshots/raw/creative/<로케일>/01-today.png · 02-records.png  (아이폰일 때 함께)

앞서 할 일: Debug 빌드를 그 시뮬레이터에 설치한다 (스크린샷 인자는 Debug 에서만 듣는다).
기록은 앱 저장소에 쓰지 않고 실행 인자(NSArgumentDomain)로만 넣는다 — 앱을 그냥 열면 원래 상태다.
"""
import json, subprocess, sys, time, uuid, pathlib, datetime as dt

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW = ROOT / "docs" / "screenshots" / "raw"
BUNDLE = "com.leeo.sunflower"
LOCALES = "ko en en-GB zh-Hans zh-Hant ja ru es de fr it pt-BR th vi cs da el fi id nb nl pl sv tr ar".split()
REF = dt.datetime(2001, 1, 1, tzinfo=dt.timezone.utc)   # JSONEncoder 기본 날짜 = 2001 기준 초

# 오늘 고른 날의 한마디 — 언어마다
NOTE = {
    "ko": "점심 먹고 공원 산책", "en": "Lunchtime walk in the park", "en-GB": "Lunchtime stroll in the park",
    "zh-Hans": "午饭后去公园散步", "zh-Hant": "午餐後去公園散步", "ja": "お昼に公園を散歩",
    "ru": "Прогулка в парке после обеда", "es": "Paseo por el parque al mediodía", "de": "Mittagsrunde im Park",
    "fr": "Balade au parc à midi", "it": "Passeggiata al parco a pranzo", "pt-BR": "Caminhada no parque no almoço",
    "th": "เดินเล่นในสวนตอนพักเที่ยง", "vi": "Đi dạo công viên buổi trưa", "cs": "Polední procházka parkem",
    "da": "Frokostgåtur i parken", "el": "Μεσημεριανή βόλτα στο πάρκο", "fi": "Lounaskävely puistossa",
    "id": "Jalan siang di taman", "nb": "Lunsjtur i parken", "nl": "Lunchwandeling in het park",
    "pl": "Spacer w parku w porze lunchu", "sv": "Lunchpromenad i parken", "tr": "Öğle arası parkta yürüyüş",
    "ar": "نزهة في الحديقة وقت الغداء",
}

# 지난 2주: (며칠 전, 분, 기분, 최고 조도)
DAYS = [(13, 22, "🙂", 38000), (12, 35, "😄", 61000), (11, 18, "😐", 21000), (10, 41, "😄", 72000),
        (9, 30, "🙂", 45000), (8, 26, "🙂", 40000), (7, 33, "😄", 58000), (6, 34, "🙂", 52000),
        (5, 22, "😐", 31000), (4, 38, "😄", 66000), (3, 31, "🙂", 50000), (2, 31, "😄", 51000),
        (1, 34, "🙂", 54000), (0, 24, "😄", 52000)]
GOAL = 30
ENERGY = 82.0


def ts(d): return (d - REF).total_seconds()


def records(lang):
    now = dt.datetime.now(dt.timezone.utc).astimezone()
    out = []
    for ago, minutes, mood, peak in DAYS:
        day = (now - dt.timedelta(days=ago)).replace(hour=12, minute=10, second=0, microsecond=0)
        if ago == 0:
            day = min(day, now - dt.timedelta(minutes=minutes + 5))
        n = 2 if minutes > 28 else 1
        sessions, start = [], day
        for i in range(n):
            m = minutes // n + (minutes % n if i == 0 else 0)
            end = start + dt.timedelta(minutes=m)
            sessions.append({"id": str(uuid.uuid4()).upper(), "startTime": ts(start), "endTime": ts(end),
                             "averageLux": peak * 0.7, "peakLux": peak, "luxSamples": [peak * 0.6, peak * 0.8, peak],
                             "autoDetected": True, "batteryEarned": m * 100 / GOAL})
            start = end + dt.timedelta(hours=4)
        rec = {"id": str(uuid.uuid4()).upper(), "date": ts(day), "totalMinutes": minutes, "goalMinutes": GOAL,
               "sessions": sessions, "luxReadings": [], "peakLux": peak, "averageLux": peak * 0.7, "mood": mood}
        if ago == 0:
            rec["note"] = NOTE[lang]
        out.append(rec)
    return out


def hexdata(obj):
    return "<" + json.dumps(obj, ensure_ascii=False, separators=(",", ":")).encode().hex() + ">"


def sh(*a, check=True):
    return subprocess.run(a, capture_output=True, text=True, check=check)


def wait(sec):
    time.sleep(sec)


def launch(udid, lang, extra):
    sh("xcrun", "simctl", "terminate", udid, BUNDLE, check=False)
    health = {"currentEnergy": ENERGY, "lastUpdateTime": ts(dt.datetime.now(dt.timezone.utc)), "decayRatePerHour": 2.5}
    args = ["-AppleLanguages", f"({lang})", "-AppleLocale", lang.replace("-", "_"),
            "-ScreenshotIdle", "YES",
            "-sunlight_records_v2", hexdata(records(lang)), "-sunflower_health", hexdata(health),
            "-leeo.celebration.done", "(welcome)",
            # 할인 배너 · 만족도 묻기는 찍지 않는다
            "-leeo.sale.snoozedUntil", "<date>2099-01-01T00:00:00Z</date>", "-LeeoSaleOff", "YES"] + extra
    sh("xcrun", "simctl", "launch", udid, BUNDLE, *args)
    wait(6)


def system_language(udid, lang):
    """아이패드 상태줄은 날짜와 앱 이름을 시스템 언어로 쓴다 — 언어를 바꾸고 다시 켠다."""
    sh("xcrun", "simctl", "spawn", udid, "defaults", "write", "-g", "AppleLanguages", "-array", lang)
    sh("xcrun", "simctl", "spawn", udid, "defaults", "write", "-g", "AppleLocale", "-string", lang.replace("-", "_"))
    sh("xcrun", "simctl", "shutdown", udid, check=False)
    sh("xcrun", "simctl", "boot", udid)
    sh("xcrun", "simctl", "bootstatus", udid, "-b")
    status_bar(udid)
    wait(5)


def status_bar(udid):
    sh("xcrun", "simctl", "status_bar", udid, "override", "--time", "9:41", "--batteryState", "charged",
       "--batteryLevel", "100", "--cellularBars", "4", "--wifiBars", "3", check=False)


def erase_grip(path):
    """iPadOS 창 모드의 아래 모서리 크기 손잡이를 바탕색으로 덮는다 (아랍어는 왼쪽 아래)."""
    from PIL import Image, ImageDraw
    im = Image.open(path).convert("RGB")
    w, h = im.size
    d = ImageDraw.Draw(im)
    d.rectangle((w - 150, h - 150, w, h), fill=im.getpixel((w - 170, h - 20)))
    d.rectangle((0, h - 150, 150, h), fill=im.getpixel((170, h - 20)))
    im.save(path)


def shot(udid, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = pathlib.Path("/tmp") / f"sunflower-shot-{udid}.png"   # simctl 은 한글 경로에 못 쓸 때가 있다
    sh("xcrun", "simctl", "io", udid, "screenshot", str(tmp))
    tmp.replace(path)
    print("  ", path.relative_to(ROOT))


IPHONE = [("01-today.png", ["-ScreenshotTab", "0"]), ("02-calendar.png", ["-ScreenshotTab", "1"]),
          ("03-stats.png", ["-ScreenshotTab", "1", "-ScreenshotRecordMode", "stats"]),
          ("04-goal.png", ["-ScreenshotTab", "3"])]
IPAD = IPHONE[:3]
# 워치: 결과는 docs/screenshots/watch/<로케일>/ (스토어 칸 Apple Watch 46mm, 416x496)
WATCH_BUNDLE = BUNDLE + ".watchkitapp"
WATCH = [("01-battery.png", "1"), ("02-goal.png", "2")]


def watch(udid, lang):
    for fname, demo in WATCH:
        sh("xcrun", "simctl", "terminate", udid, WATCH_BUNDLE, check=False)
        sh("xcrun", "simctl", "launch", udid, WATCH_BUNDLE, "-AppleLanguages", f"({lang})",
           "-AppleLocale", lang.replace("-", "_"), "-ScreenshotDemo", demo)
        wait(5)
        shot(udid, ROOT / "docs" / "screenshots" / "watch" / lang / fname)

if __name__ == "__main__":
    kind, udid, *langs = sys.argv[1:]
    status_bar(udid)
    for lang in langs or LOCALES:
        print(lang, flush=True)
        if kind == "watch":
            watch(udid, lang)
            continue
        if kind == "ipad":
            system_language(udid, lang)
        for fname, extra in (IPHONE if kind == "iphone" else IPAD):
            launch(udid, lang, extra)
            folder = RAW / (lang if kind == "iphone" else f"{lang}-ipad")
            shot(udid, folder / fname)
            if kind == "ipad":
                erase_grip(folder / fname)
        sh("xcrun", "simctl", "terminate", udid, BUNDLE, check=False)

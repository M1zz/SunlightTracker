"""스토어 그림 문구 — 언어마다 따로 쓴다(직역 금지). 마케팅 스크린샷 · 헤더 · 검색 결과가 함께 쓴다.

MARKETING[로케일] = [(헤드라인, 보조 한 줄) × 4]   01-today · 02-calendar · 03-stats · 04-goal 순서. 아이패드는 앞 3장.
HEADER[로케일]    = (눈썹글, 헤드라인)                한 가지 약속: 밖에 나간 만큼 햇빛 배터리가 찬다
SEARCH[로케일]    = (눈썹글=그 나라 검색어, 헤드라인, 보조 한 줄)   스크린샷 1장과 같은 이야기
"""

MARKETING = {
    "ko": [
        ("오늘 햇빛 배터리<br>몇 %인가요?", "밖에 있던 시간만큼 차오르고, 조금씩 줄어요"),
        ("하루 햇빛과 기분을<br>한눈에", "날짜마다 햇빛 시간, 기분, 한마디를 남겨요"),
        ("이번 주 햇빛,<br>얼마나 받았을까", "일별 햇빛 시간과 목표 달성을 그래프로"),
        ("목표를 채우면<br>배터리 100%", "하루 목표는 10분부터 120분까지 내 마음대로"),
    ],
    "en": [
        ("How charged is your<br>sun battery today?", "Time outside fills it up, then it slowly runs down"),
        ("Your sunlight and mood,<br>day by day", "Sun minutes, mood and a quick note for every day"),
        ("How much sun<br>did you get this week?", "Daily sun time and goal progress in one chart"),
        ("Hit your goal,<br>reach 100%", "Pick a daily goal from 10 to 120 minutes"),
    ],
    "en-GB": [
        ("How charged is your<br>sun battery today?", "Time outdoors tops it up, then it gently runs down"),
        ("Your daylight and mood,<br>day by day", "Sun minutes, mood and a quick note for every day"),
        ("How much sun<br>did you get this week?", "Daily sun time and goal progress at a glance"),
        ("Reach your goal,<br>hit 100%", "Choose a daily goal from 10 to 120 minutes"),
    ],
    "zh-Hans": [
        ("今天的阳光电量<br>还剩多少？", "在户外待多久就充多少，之后慢慢减少"),
        ("每天的阳光与心情<br>一目了然", "按日期记录日照时长、心情和一句话"),
        ("这周晒了<br>多少太阳？", "每日日照时长与目标达成，图表一看便知"),
        ("完成目标，<br>电量充到100%", "每日目标 10 到 120 分钟随心设定"),
    ],
    "zh-Hant": [
        ("今天的陽光電量<br>還剩多少？", "在戶外待多久就充多少，之後慢慢減少"),
        ("每天的陽光與心情<br>一目瞭然", "依日期記下日照時間、心情和一句話"),
        ("這週曬了<br>多少太陽？", "每日日照時間與目標達成，用圖表一看就懂"),
        ("達成目標，<br>電量充到100%", "每日目標 10 到 120 分鐘自由設定"),
    ],
    "ja": [
        ("今日の日光バッテリーは<br>何%？", "外にいた時間だけたまり、少しずつ減っていく"),
        ("毎日の日差しと気分を<br>ひと目で", "日付ごとに日光浴の時間、気分、ひとことを残せます"),
        ("今週は<br>どれだけ浴びた？", "毎日の日光浴時間と目標達成をグラフで"),
        ("目標を達成して<br>100%に", "1日の目標は10分から120分まで自由に"),
    ],
    "ru": [
        ("Сколько у вас<br>солнечного заряда?", "Растёт, пока вы на улице, и понемногу тает"),
        ("Солнце и настроение<br>каждого дня", "Минуты на солнце, настроение и короткая заметка за день"),
        ("Сколько солнца<br>было на этой неделе?", "Время на солнце и цели на графике"),
        ("Выполните цель —<br>заряд 100%", "Цель на день: от 10 до 120 минут"),
    ],
    "es": [
        ("¿Cuánta batería de sol<br>llevas hoy?", "Se carga al aire libre y baja poco a poco"),
        ("Tu sol y tu ánimo,<br>día a día", "Minutos de sol, estado de ánimo y una nota para cada día"),
        ("¿Cuánto sol tomaste<br>esta semana?", "Tu sol diario y tus metas, en un gráfico"),
        ("Cumple tu meta<br>y llega al 100%", "Elige tu meta diaria de 10 a 120 minutos"),
    ],
    "de": [
        ("Wie voll ist<br>dein Sonnenakku?", "Draußen lädt er sich auf, dann leert er sich langsam"),
        ("Sonne und Stimmung<br>auf einen Blick", "Sonnenminuten, Stimmung und eine kurze Notiz für jeden Tag"),
        ("Wie viel Sonne hattest<br>du diese Woche?", "Sonnenzeit und Ziele im Diagramm"),
        ("Tagesziel erreicht,<br>Akku bei 100&nbsp;%", "Wähle dein Ziel zwischen 10 und 120 Minuten"),
    ],
    "fr": [
        ("Votre batterie de soleil<br>est à combien&nbsp;?", "Elle se recharge dehors et baisse doucement"),
        ("Ton soleil et ton humeur,<br>jour après jour", "Minutes de soleil, humeur et petite note pour chaque jour"),
        ("Combien de soleil<br>cette semaine&nbsp;?", "Ton soleil et tes objectifs en graphique"),
        ("Objectif atteint,<br>batterie à 100&nbsp;%", "Un objectif quotidien de 10 à 120 minutes"),
    ],
    "it": [
        ("Quanto è carica la tua<br>batteria di sole?", "Si ricarica all’aperto e cala piano piano"),
        ("Sole e umore,<br>giorno per giorno", "Minuti di sole, umore e una nota per ogni giornata"),
        ("Quanto sole hai preso<br>questa settimana?", "Sole giornaliero e obiettivi in un grafico"),
        ("Raggiungi l’obiettivo,<br>arriva al 100%", "Scegli un obiettivo da 10 a 120 minuti"),
    ],
    "pt-BR": [
        ("Como está sua<br>bateria de sol hoje?", "Carrega ao ar livre e baixa aos poucos"),
        ("Seu sol e seu humor<br>dia a dia", "Minutos de sol, humor e uma anotação para cada dia"),
        ("Quanto sol você tomou<br>nesta semana?", "Tempo de sol diário e metas cumpridas em gráfico"),
        ("Bata a meta<br>e chegue a 100%", "Escolha sua meta diária de 10 a 120 minutos"),
    ],
    "th": [
        ("วันนี้แบตแดดของคุณ<br>เหลือกี่เปอร์เซ็นต์?", "ยิ่งอยู่ข้างนอกนานยิ่งเพิ่ม แล้วค่อยๆ ลดลง"),
        ("แดดและอารมณ์แต่ละวัน<br>ดูได้ในหน้าเดียว", "บันทึกเวลารับแดด อารมณ์ และข้อความสั้นๆ ได้ทุกวัน"),
        ("สัปดาห์นี้<br>รับแดดไปเท่าไร", "ดูเวลารับแดดรายวันและเป้าหมายที่ทำได้เป็นกราฟ"),
        ("ทำเป้าหมายให้ครบ<br>แบตเต็ม 100%", "ตั้งเป้าหมายรายวันได้ตั้งแต่ 10 ถึง 120 นาที"),
    ],
    "vi": [
        ("Pin ánh nắng hôm nay<br>còn bao nhiêu?", "Đầy dần khi bạn ở ngoài trời, rồi vơi dần"),
        ("Nắng và tâm trạng<br>mỗi ngày", "Ghi số phút đón nắng, tâm trạng và một dòng ghi chú"),
        ("Tuần này bạn<br>đón nắng bao lâu?", "Giờ đón nắng và mục tiêu trên biểu đồ"),
        ("Hoàn thành mục tiêu,<br>pin đầy 100%", "Chọn mục tiêu mỗi ngày từ 10 đến 120 phút"),
    ],
    "cs": [
        ("Kolik máš dnes<br>sluneční baterie?", "Venku se nabíjí a s časem pomalu ubývá"),
        ("Slunce a nálada<br>den po dni", "Minuty na slunci, nálada a krátká poznámka ke každému dni"),
        ("Kolik slunce<br>tento týden?", "Denní čas na slunci a splněné cíle v grafu"),
        ("Splň cíl<br>a nabij ji na 100&nbsp;%", "Denní cíl si nastav od 10 do 120 minut"),
    ],
    "da": [
        ("Hvor meget sol har du<br>på batteriet i dag?", "Det lades op udenfor og falder langsomt igen"),
        ("Sol og humør<br>dag for dag", "Solminutter, humør og en lille note for hver dag"),
        ("Hvor meget sol fik du<br>i denne uge?", "Daglig soltid og nåede mål i et diagram"),
        ("Nå dit mål,<br>kom op på 100&nbsp;%", "Vælg et dagsmål fra 10 til 120 minutter"),
    ],
    "el": [
        ("Πόσο γεμάτη είναι<br>η ηλιακή σου μπαταρία;", "Γεμίζει όσο είσαι έξω και αδειάζει σιγά σιγά"),
        ("Ήλιος και διάθεση,<br>μέρα με τη μέρα", "Λεπτά στον ήλιο, διάθεση και μια σύντομη σημείωση κάθε μέρα"),
        ("Πόσο ήλιο πήρες<br>αυτή την εβδομάδα;", "Χρόνος στον ήλιο και στόχοι σε γράφημα"),
        ("Πέτυχε τον στόχο,<br>φτάσε στο 100%", "Όρισε ημερήσιο στόχο από 10 έως 120 λεπτά"),
    ],
    "fi": [
        ("Paljonko aurinkoakussa<br>on virtaa tänään?", "Se latautuu ulkona ja hiipuu hiljalleen"),
        ("Aurinko ja mieliala<br>päivä päivältä", "Aurinkominuutit, mieliala ja lyhyt muistiinpano joka päivälle"),
        ("Paljonko aurinkoa<br>tällä viikolla?", "Aurinkoaika ja tavoitteet kaaviona"),
        ("Saavuta tavoite,<br>lataa 100&nbsp;%:iin", "Valitse päivätavoite 10–120 minuutin väliltä"),
    ],
    "id": [
        ("Baterai matahari kamu<br>berapa persen?", "Terisi saat kamu di luar, lalu pelan-pelan berkurang"),
        ("Sinar dan mood<br>setiap hari", "Catat menit berjemur, suasana hati, dan catatan singkat"),
        ("Berapa lama berjemur<br>minggu ini?", "Waktu berjemur dan target dalam grafik"),
        ("Capai target,<br>baterai penuh 100%", "Pilih target harian dari 10 sampai 120 menit"),
    ],
    "nb": [
        ("Hvor mye sol har du<br>på batteriet i dag?", "Det lades ute og synker sakte igjen"),
        ("Sol og humør<br>dag for dag", "Solminutter, humør og et lite notat for hver dag"),
        ("Hvor mye sol fikk du<br>denne uka?", "Daglig soltid og nådde mål i et diagram"),
        ("Nå målet ditt,<br>kom opp i 100&nbsp;%", "Velg et dagsmål fra 10 til 120 minutter"),
    ],
    "nl": [
        ("Hoe vol is je<br>zonnebatterij vandaag?", "Hij laadt buiten op en loopt langzaam leeg"),
        ("Zon en stemming<br>per dag", "Zonminuten, stemming en een korte notitie voor elke dag"),
        ("Hoeveel zon had je<br>deze week?", "Zontijd en doelen in een grafiek"),
        ("Haal je doel,<br>kom op 100%", "Kies een dagdoel van 10 tot 120 minuten"),
    ],
    "pl": [
        ("Ile masz dziś<br>słonecznej baterii?", "Ładuje się na dworze i powoli spada"),
        ("Słońce i nastrój<br>dzień po dniu", "Minuty na słońcu, nastrój i krótka notatka do każdego dnia"),
        ("Ile słońca<br>w tym tygodniu?", "Czas na słońcu i cele na wykresie"),
        ("Zrealizuj cel<br>i naładuj do 100%", "Wybierz dzienny cel od 10 do 120 minut"),
    ],
    "sv": [
        ("Hur mycket sol har du<br>på batteriet i dag?", "Det laddas ute och sjunker sakta igen"),
        ("Sol och humör<br>dag för dag", "Solminuter, humör och en kort anteckning för varje dag"),
        ("Hur mycket sol fick du<br>den här veckan?", "Daglig soltid och uppnådda mål i ett diagram"),
        ("Nå ditt mål,<br>kom upp i 100&nbsp;%", "Välj ett dagsmål från 10 till 120 minuter"),
    ],
    "tr": [
        ("Bugün güneş şarjın<br>yüzde kaç?", "Dışarıdayken dolar, saatler geçtikçe azalır"),
        ("Her günün güneşi<br>ve ruh hâli", "Her gün için güneş dakikaları, ruh hâli ve kısa bir not"),
        ("Bu hafta ne kadar<br>güneş aldın?", "Güneş süresi ve hedefler grafikte"),
        ("Hedefini tamamla,<br>şarjın %100 olsun", "Günlük hedefini 10 ile 120 dakika arasında seç"),
    ],
    "ar": [
        ("هل شحنت بطارية<br>الشمس اليوم؟", "تمتلئ بوقتك في الخارج وتنخفض شيئًا فشيئًا"),
        ("شمس يومك ومزاجك<br>في مكان واحد", "لكل يوم وقته تحت الشمس ومزاجه وملاحظة قصيرة"),
        ("كم أخذت من الشمس<br>هذا الأسبوع؟", "وقتك اليومي تحت الشمس وأهدافك في رسم واحد"),
        ("حقّق هدفك<br>لتصل إلى 100%", "اختر هدفك اليومي من 10 إلى 120 دقيقة"),
    ],
}

HEADER = {
    "ko": ("하루 한 줌의 햇빛", "밖에 나간 만큼<br>햇빛 배터리가 차요"),
    "en": ("A little sunshine every day", "Step outside,<br>charge your sun battery"),
    "en-GB": ("A bit of sunshine every day", "Pop outside,<br>charge your sun battery"),
    "zh-Hans": ("每天一把阳光", "出门晒太阳，<br>给阳光电池充电"),
    "zh-Hant": ("每天一點點陽光", "出門曬太陽，<br>幫陽光電池充電"),
    "ja": ("毎日ひとにぎりの日差し", "外に出るほど<br>日光バッテリーがたまる"),
    "ru": ("Немного солнца каждый день", "Выходите на улицу —<br>заряжайтесь солнцем"),
    "es": ("Un poco de sol cada día", "Sal afuera y carga<br>tu batería de sol"),
    "de": ("Jeden Tag ein bisschen Sonne", "Geh raus und lade<br>deinen Sonnenakku"),
    "fr": ("Un peu de soleil chaque jour", "Sortez et rechargez<br>votre batterie de soleil"),
    "it": ("Un po’ di sole ogni giorno", "Esci e ricarica<br>la tua batteria di sole"),
    "pt-BR": ("Um pouco de sol todo dia", "Saia e carregue<br>sua bateria de sol"),
    "th": ("รับแดดวันละนิด", "ออกไปข้างนอก<br>ชาร์จแบตแดดของคุณ"),
    "vi": ("Mỗi ngày một chút nắng", "Ra ngoài trời,<br>sạc pin ánh nắng"),
    "cs": ("Každý den kousek slunce", "Vyjdi ven a nabij<br>svou sluneční baterii"),
    "da": ("Lidt sol hver dag", "Gå ud og lad<br>dit solbatteri op"),
    "el": ("Λίγος ήλιος κάθε μέρα", "Βγες έξω και φόρτισε<br>την ηλιακή σου μπαταρία"),
    "fi": ("Vähän aurinkoa joka päivä", "Lähde ulos ja lataa<br>aurinkoakkusi"),
    "id": ("Sedikit sinar matahari tiap hari", "Keluar rumah dan isi<br>baterai mataharimu"),
    "nb": ("Litt sol hver dag", "Gå ut og lad<br>solbatteriet ditt"),
    "nl": ("Elke dag een beetje zon", "Ga naar buiten en laad<br>je zonnebatterij op"),
    "pl": ("Trochę słońca każdego dnia", "Wyjdź na zewnątrz<br>i naładuj baterię słońcem"),
    "sv": ("Lite sol varje dag", "Gå ut och ladda<br>ditt solbatteri"),
    "tr": ("Her gün biraz güneş", "Dışarı çık,<br>güneş şarjını doldur"),
    "ar": ("قليل من الشمس كل يوم", "اخرج إلى الشمس<br>واملأ بطاريتك"),
}

SEARCH = {
    "ko": ("햇빛 산책 기록", "오늘 받은 햇빛,<br>배터리로 한눈에", "밖에 있던 시간만큼 알아서 차올라요"),
    "en": ("Sunlight tracker", "Your daily sunlight<br>as a battery", "Time outdoors fills it up on its own"),
    "en-GB": ("Daylight tracker", "Today’s daylight<br>as a battery", "Time outdoors tops it up on its own"),
    "zh-Hans": ("晒太阳打卡", "每天晒的太阳，<br>变成一块电池", "在户外待多久，就自动充多少"),
    "zh-Hant": ("曬太陽紀錄", "每天曬的太陽，<br>變成一顆電池", "在戶外待多久，就自動充多少"),
    "ja": ("日光浴 記録", "今日浴びた日差しを<br>バッテリーで", "外にいた時間だけ自動でたまります"),
    "ru": ("Трекер солнца", "Солнце за день<br>в виде заряда", "Время на улице заряжает его само"),
    "es": ("Registro de sol", "Tu sol de cada día,<br>en una batería", "El tiempo al aire libre la carga solo"),
    "de": ("Sonnenlicht-Tracker", "Deine Sonne<br>als Akku", "Zeit draußen lädt ihn ganz von selbst"),
    "fr": ("Suivi soleil", "Votre soleil du jour<br>en une batterie", "Le temps passé dehors la recharge tout seul"),
    "it": ("Tracker luce solare", "Il sole di ogni giorno<br>in una batteria", "Il tempo all’aperto la ricarica da solo"),
    "pt-BR": ("Registro de sol", "Seu sol de cada dia<br>em uma bateria", "O tempo ao ar livre carrega sozinho"),
    "th": ("บันทึกการรับแดด", "แดดที่ได้รับแต่ละวัน<br>แสดงเป็นแบตเตอรี่", "อยู่ข้างนอกนานเท่าไร แบตก็เพิ่มเอง"),
    "vi": ("Theo dõi ánh nắng", "Nắng mỗi ngày<br>thành một cục pin", "Ở ngoài trời bao lâu, pin tự đầy bấy nhiêu"),
    "cs": ("Sledování slunce", "Denní slunce<br>jako baterie", "Čas venku ji nabíjí sám"),
    "da": ("Sollys tracker", "Dagens sollys<br>som ét batteri", "Tid udenfor lader det op helt af sig selv"),
    "el": ("Καταγραφή ηλιοφάνειας", "Ο ήλιος της μέρας<br>σε μία μπαταρία", "Ο χρόνος έξω τη φορτίζει μόνος του"),
    "fi": ("Auringonvalon seuranta", "Päivän aurinko<br>yhtenä akkuna", "Ulkona vietetty aika lataa sen itsestään"),
    "id": ("Pencatat berjemur", "Sinar mataharimu<br>jadi baterai", "Waktu di luar mengisinya otomatis"),
    "nb": ("Sollys-sporing", "Dagens sollys<br>som ett batteri", "Tid ute lader det helt av seg selv"),
    "nl": ("Zonlicht tracker", "Je zonlicht<br>als batterij", "Tijd buiten laadt hem vanzelf op"),
    "pl": ("Licznik słońca", "Dzienne słońce<br>jako bateria", "Czas na dworze ładuje ją sam"),
    "sv": ("Solljus tracker", "Dagens solljus<br>som ett batteri", "Tid ute laddar det helt av sig självt"),
    "tr": ("Güneş takibi", "Her günün güneşi<br>tek bir pilde", "Dışarıda geçen süre onu kendiliğinden doldurur"),
    "ar": ("التعرض للشمس", "شمس يومك<br>في بطارية واحدة", "وقتك في الخارج يشحنها تلقائيًا"),
}

# 글꼴: 같은 한자라도 언어마다 글리프가 다르다. html lang 과 함께 쓴다.
FONTS = {
    "ja": '"Hiragino Sans", "Hiragino Kaku Gothic ProN"',
    "zh-Hans": '"PingFang SC"',
    "zh-Hant": '"PingFang TC"',
    "th": '"Sukhumvit Set", "Thonburi"',
    "ko": '"Apple SD Gothic Neo"',
    "ar": '"SF Arabic", "Geeza Pro"',
}

# 오른쪽에서 왼쪽으로 쓰는 언어. 그림도 거울처럼 놓는다(글은 오른쪽, 기기는 왼쪽).
RTL = {"ar"}


def text_dir(lang):
    return "rtl" if lang in RTL else "ltr"



def font_stack(lang):
    return f'-apple-system, "SF Pro Display", {FONTS.get(lang, "")}{", " if lang in FONTS else ""}"Helvetica Neue", sans-serif'

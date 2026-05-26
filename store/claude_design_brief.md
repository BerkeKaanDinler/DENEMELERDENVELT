# VELT — Claude Design Asset Brief (In-App)

**Bu doküman:** Claude Design'a verilecek tek dosya. Sadece **uygulama içi** görsel/asset eksiklikleri. App Store screenshots, landing page, sosyal medya vs. **en sona bırakıldı** — uygulama içi tamamlanınca ayrı brief yapılacak.

**Tarih:** 2026-05-23
**App:** VELT — premium fitness tracker (Flutter, iOS + Android)
**Build:** v1.0 RC1 — Sprint 0-3 + P0/P1/P2 polish complete

---

## 1 · App ne yapıyor (1-paragraf)

VELT, ciddi sporcular için tasarlanmış premium bir antrenman + beslenme + ilerleme takip uygulaması. 90 egzersizli kütüphane, 10 hazır program, AI Coach (Pro), kişisel rekor takibi, kas grupları için anatomi heatmap, level + achievement system. Hedef kullanıcı: 22-40 yaş, haftada 3-6 gün ağırlık çalışan, "Hevy / Strong'dan daha premium" arayan kullanıcılar. Pro: $9.99/ay or $59.99/yıl.

---

## 2 · Brand identity

### 2.1 Renk paleti

**Iron Dark (varsayılan, signature):**
- Ink / Surface: `#0F0F0F`
- Surface elevated: `#1A1A1A`
- Surface high: `#242424`
- Divider: `#2A2A2A`
- Text primary: `#FFFFFF`
- Text secondary: `#A0A0A0`
- Text tertiary: `#6B6B6B`
- **Accent (signature)**: `#D97706` (amber/gold)
- Accent soft: `#92400E`
- Success: `#22C55E`
- Warning: `#F59E0B`
- Error: `#EF4444`

**Warm Paper (ikinci tema, editorial light):**
- Surface: `#F2EAD9` (cream)
- Surface elevated: `#FBF6ED`
- Text primary: `#1C1309`
- Accent: `#C55F18` (deeper amber)

**Pro themes (premium gated):**
- Slate Mono: navy + slate gray
- Rose Gold: noir + rose pink #F472B6
- Emerald: dark forest + emerald #10B981

### 2.2 Tipografi

- **Font ailesi**: Inter (300 / 600 / 800 / 900 weights)
- **Display hero**: Inter Black, -2 letter spacing, 48-64px
- **Sayılar**: Tabular Figures her zaman (volume, kg, kcal — herşey)
- **Tone**: Confident, no-bullshit, second-person ("You crushed a PR")
- **Asla**: Generic motivational quotes, üç ünlem işareti, emoji-spam

### 2.3 Görsel ton

- **Editorial, masculine but not aggressive** — Whoop, Strava, Calm'in kesişimi
- **"Iron aesthetic"** — gym ekipmanı, plakalar, barlar
- **Minimal line art** > photographs (özellikle empty states)
- **No cartoon faces, no fitness instagram tropes** (no women in sports bras smiling)
- **Monochrome accent (gold/amber)** > rainbow

---

## 3 · Tech spec (tüm asset'ler için)

- **Format**: SVG tercih (tema renk değişimine adaptable). Fallback: PNG @1x, @2x, @3x.
- **Onboarding illustrations**: SVG, 320×320 max kanvas, theme-aware (accent rengi parametrik)
- **Empty state illustrations**: SVG monochrome, 160×160 canvas
- **Achievement badges**: SVG, 96×96 (small) + 256×256 (modal), gold metallic feel
- **Level insignia**: SVG, 256×256
- **Anatomy diagram**: SVG, 400×800, named paths per muscle group
- **Background pattern / hero**: SVG ya da PNG @3x, theme-aware

Her SVG'de **paths named** (örnek: `<path id="chest" ... />`) — Flutter bunları tek tek manipüle edebilsin.

---

## 4 · Şu anki ekran-ekran analizi (screenshots'tan)

### 4.1 Home (Warm Paper tema)
**Var olan:** "MAYKKK is ready." big text + Today's plan pill + 3 stat box + Start Workout CTA + Readiness card (score 75, weekly volume, streak, sessions/wk) + Quick access tiles (Exercises/Programs/Progress) + Last workout + Smart suggestion "Train chest today" + Repeat a session strip.

**Eksiklik:**
- Üstte hero görseli yok — tüm sayfa text. Premium app'lerde Home'un üstünde her zaman bir signature visual var (Strava'da harita, Calm'de doğa, Whoop'ta vücut grafiği).
- Arka plan tamamen düz — premium hissi için **subtle texture / pattern** (kağıt grenli warm paper, ince çizgi grid iron dark) lazım.
- Quick access tile'larındaki ikonlar generic Material (library_books, fitness_center, trending_up) — VELT-spesifik değil.
- Readiness score "75" tek başına bağlamsız bir rakam. Yanında küçük bir abstract "energy" görseli olmalı.

### 4.2 Train
**Var olan:** Workout Hub / Train + 3 quick tiles (Empty workout / Build routine / Exercise library — A/B/L harf ikonları) + Your routines + Recommended program + All programs list.

**Eksiklik:**
- Program kartlarının hepsi aynı tasarımda (P harfli badge + Open). Push Pull Legs, 5×5, Wendler — hepsinin **karakteristik bir illüstrasyonu** olmalı (PPL → 3-yıldız split; 5×5 → 5 bar; nSuns → güneş).
- "B" "L" "+" harfli quick tile'lar şu an üniversite kantininde kaldı kalitesi. Custom icon set lazım.

### 4.3 Exercise Library
**Var olan:** Search + 4×3 muscle grid (Chest 9, Back 9, vb.) + Equipment + Difficulty chips.

**Eksiklik:**
- Muscle tile'larındaki ikonlar generic Material (shield, swap_vert, run, fitness_center) — anatomik değil. Her kas grubunun **küçük silhouette/abstract icon**'u olmalı (chest → göğüs silüeti çizgisi, back → sırt çizgisi, biceps → kıvrılmış kol).
- Equipment chip'leri için de **mini equipment icon set** (barbell / dumbbell / cable / machine / bodyweight / kettlebell / band).
- Exercise listesinde her satır sadece "isim + Compound · Intermediate" text. Her egzersizin yanında **mini line-art demo icon** olmalı.

### 4.4 Active Workout
**Var olan:** Big timer pill + Finish + workout name + 3 stat (sets / volume / completion) + exercise chip strip + exercise card with name/muscle/equipment pills + SET/LAST/WEIGHT/REPS columns + set rows + Add Set / Warmup buttons.

**Eksiklik:**
- Çalışırken motivasyon görseli yok. PR celebration var (gold confetti — iyi) ama her set'i tamamlarken micro-reward eksik.
- Exercise card'ın başında o egzersizin **küçük demo line-art icon**'u olabilir (yukarıdaki library icon'larla aynı set).
- Rest timer bittiğinde gösterilecek küçük "ready" pulse animation görseli.

### 4.5 Nutrition
**Var olan:** Calorie ring + macros + water tracker (8 glass slot) + quick log carousel + AI Nutritionist PRO card + meal log + weekly bar chart.

**Eksiklik:**
- Quick log item'ları sadece text (Eggs 70 kcal 6P). Her food kategori'sinin **mini icon**'u olmalı (protein / carb / fat / fruit / veg / drink / snack).
- Water glass'lar şu an basit dikdörtgen. Gerçek glass silüeti SVG (boş + dolu varyant).
- AI Nutritionist Pro card için **AI brain + apple/leaf** kompozit illustration.

### 4.6 Progress
**Var olan:** Period segment (Week/Month/Year — Pro gated) + 3 KPI + Training volume empty + PR list empty (notebook illustration ✓) + Muscle balance (anatomy silhouette ✓) + Lift goals empty + Bodyweight.

**Eksiklik:**
- **Anatomy silhouette** burada gözüküyor ama "tıp ders kitabı" kalitesinde değil — şu an CustomPainter ile basit poligon. **Gerçek anatomical illustration ile değiştirmek = en yüksek wow factor.**
- Bodyweight card empty state için **scale / body silhouette icon**.
- PR list dolu hali için her PR satırının yanında küçük **trophy variant icon** (bronze/silver/gold).

### 4.7 Profile
**Var olan:** PROFILE / You / FREE pill + Hero card (L initial, Lifter, intermediate · Build Muscle, theme dots, 3 stats) + Lifetime (0 kg volume + sets + time) + Achievements (2/30, ufak ikon tile'lar) + VELT PRO card + Account section + Workout settings + Notifications + Data & About + Danger zone.

**Eksiklik:**
- **Lifter avatar** — şu an "L" harfi. Default avatar set: VELT brand mark kullanıcının level rengine göre renklenmiş (7 varyant — Rookie → Mythic).
- **Achievement tile'ları** generic Material ikon — local_fire_department, emoji_events. **Custom badge illustration** her badge için olmalı (30 adet).
- **Level system** (Rookie → Trainee → Lifter → Athlete → Beast → Legend → Mythic) — her level için **unique medal/insignia** illustration.
- Pro card için arkada **subtle gold pattern** (geometric, premium card vibe).

### 4.8 Empty states (şu an CustomPainter — designer kalitesine yükseltilecek)
- Workout History: notebook ✓
- Nutrition empty log: apple ✓
- Progress no PRs: notebook ✓
- Progress no goals: scroll ✓
- Train no routines: scroll ✓
- Achievements locked: kilit + parıltı (yeni)

Hepsi fonksiyonel ama amateur. Designer kalitesi ile değiştirilince premium feel katlanır.

### 4.9 Background / Surface texture (yeni — kritik)
Kullanıcının dediği gibi "düz arka plan basic duruyor". Her tema için:
- **Iron Dark**: çok ince noise/grain + ince diagonal grid (opacity %3-5)
- **Warm Paper**: kağıt grenli texture, ince fiber detail (opacity %8)
- **Slate / Rose / Emerald (Pro)**: kendi tonlarında subtle pattern

---

## 5 · Claude Design'a hazırlatılacak asset listesi (ÖNCELIK SIRALI)

### 🔥 TIER 1 — Uygulama içi MUST (öncelik 1)

#### 5.1 **Anatomy diagram** (Front + Back, full body silhouette) — EN ÖNEMLİ
- Premium quality medical-textbook style
- 11 muscle group regions clearly defined (Chest / Shoulders / Biceps / Forearms / Core / Quads / Traps / Back / Rear Delts / Triceps / Glutes / Hamstrings / Calves)
- Her region **separate named path** — app intensity'e göre renklendirsin
- Format: SVG, 400×800 (vertical), genderless silhouette (think Apple Health body diagram)
- **Brief**: "Med-school anatomy chart aesthetic, not bodybuilder pose."
- Kullanım: Progress > Muscle balance

#### 5.2 **5 empty state illustrations — designer upgrade** (CustomPainter replace)
1. **Dumbbell** (Home / day-one) — modern line art, subtle sparkles
2. **Chart** (Progress no data) — ascending line with PR star at peak
3. **Apple** (Nutrition empty) — clean fruit + leaf, no cartoon eyes
4. **Notebook** (History empty / PRs) — closed logbook, leather-bound feel
5. **Scroll** (Routines / Goals empty) — workout-plan parchment

Hepsi aynı stil dilinde — monochrome line art, accent gold için ufak vurgu.

#### 5.3 **Onboarding illustration set** (8 adet, 320×320 SVG)
1. **Welcome** — VELT wordmark + abstract iron silhouette
2. **Goal selection** — 3 mini icons (build muscle / lose fat / get strong)
3. **Experience** — bar/plates loaded at different weights (beginner→advanced)
4. **Frequency** — abstract calendar with 3-6 marked days
5. **Bodyweight** — minimalist scale icon
6. **Unit (kg/lb)** — split plate with both unit numbers
7. **Notifications** — bell with sound waves, calm tone
8. **Paywall hero** — premium feature collage (AI brain + chart + medal)

#### 5.4 **Muscle group icon set** (11 adet, 64×64 SVG)
Library + Active Workout exercise card'larında kullanılacak. Her major muscle group için **mini anatomik silhouette icon**:
- Chest / Back / Shoulders / Biceps / Triceps / Forearms / Core / Quads / Hamstrings / Glutes / Calves
- Style: monochrome line art, accent renk override edilebilir

#### 5.5 **Equipment icon set** (8 adet, 64×64 SVG)
Library equipment chip'leri + exercise card'lar için:
- Barbell / Dumbbell / Cable / Machine / Bodyweight / Kettlebell / Band / Bench

#### 5.6 **Background texture set** (3 adet)
- `bg_iron_grain.png` (Iron Dark için — 1080×1920 tileable noise + grid)
- `bg_warm_paper.png` (Warm Paper için — paper fiber texture)
- `bg_premium_gold.svg` (Pro card / paywall arkası için — subtle gold geometric pattern)

---

### 🟡 TIER 2 — Engagement multipliers (öncelik 2)

#### 5.7 **Achievement badge set** (30 adet, 256×256 SVG)
5 kategori × 6 badge:
- **Consistency** (6): Streak 3/7/14/30/100/365 günlük — flame → bigger flame → torch → eternal flame
- **Volume** (5): 5k / 25k / 100k / 500k / 1M kg — plate stack growing
- **PR Hunter** (4): First PR / 5 PR / 25 PR / 100 PR — trophy progression
- **Variety** (4): 5 / 20 / 50 / 90 distinct exercises — book opening
- **Milestone** (11): 100 sets / 1000 sets / 10h / 100h / 500h / early bird / night owl / weekend warrior / vs.
- **Style**: Gold metallic feel, subtle gradient, would look good as iOS sticker pack
- **Each badge has 2 states**: locked (grey monochrome) + unlocked (gold)

#### 5.8 **Level insignia set** (7 adet, 256×256 SVG)
Rookie → Trainee → Lifter → Athlete → Beast → Legend → Mythic
- Progression vibe: each level visibly more elaborate
- Color: Rookie = slate, Mythic = legendary gold-and-purple
- Used in Achievements screen + Profile hero card + Avatar default

#### 5.9 **Founding Member medal** (1 adet, 512×512 SVG)
- Premium "founding member" badge for users who completed first workout
- Apple-Watch-complication aesthetic
- Used in: Founding welcome screen + Achievements section permanent badge

#### 5.10 **Program identity icons** (10 adet, 128×128 SVG)
Her hazır program için karakteristik mini illüstrasyon:
- PPL (Push Pull Legs) — 3-segment split icon
- 5×5 — 5 bar stack
- nSuns — stylized sun
- 531 Wendler — 3 ascending bars
- Upper/Lower — split silhouette
- Full Body — full silhouette
- Bro Split — calendar 5-day
- PHUL / PHAT / GZCLP — kendine has

---

### 🟢 TIER 3 — App Store + Marketing (EN SON — uygulama içi bittikten sonra)

Bu tier şimdilik **planlama amaçlı listede** — uygulama içi tamamlanınca ayrı brief açılacak:
- App Store screenshot template set (10 ekran × 3 device size)
- Hero key visual (landing + sosyal kapak)
- Landing page hero
- Social media set (IG post / story / reels / Twitter header)
- PR share card template
- Notification icon (Android monochrome)
- Watch complication (Apple Watch)

---

## 6 · Asset adlandırma + dosya organizasyonu

```
velt-assets/
├── illustrations/
│   ├── onboarding/
│   │   ├── 01_welcome.svg
│   │   ├── 02_goal.svg
│   │   └── ...
│   ├── empty_states/
│   │   ├── dumbbell.svg
│   │   ├── chart.svg
│   │   ├── apple.svg
│   │   ├── notebook.svg
│   │   └── scroll.svg
│   └── backgrounds/
│       ├── bg_iron_grain.png
│       ├── bg_warm_paper.png
│       └── bg_premium_gold.svg
├── anatomy/
│   ├── body_front.svg (named paths per muscle group)
│   └── body_back.svg
├── icons/
│   ├── muscles/
│   │   ├── chest.svg
│   │   ├── back.svg
│   │   └── ...
│   ├── equipment/
│   │   ├── barbell.svg
│   │   ├── dumbbell.svg
│   │   └── ...
│   └── programs/
│       ├── ppl.svg
│       ├── 5x5.svg
│       └── ...
├── badges/
│   ├── consistency/
│   │   ├── streak_3_locked.svg
│   │   ├── streak_3_unlocked.svg
│   │   └── ...
│   ├── volume/
│   ├── pr/
│   ├── variety/
│   └── milestone/
├── levels/
│   ├── 01_rookie.svg
│   └── ...
└── README.md (delivery notes + version)
```

Her SVG'de **paths named** — Flutter bunları tek tek manipüle edebilsin.

---

## 7 · Tek satırlık "designer brief" (Claude Design'a yapıştırılacak)

> Design in-app visual assets for a premium fitness tracking app. App: VELT — a workout tracker for serious lifters. Aesthetic: editorial, masculine but not aggressive, monochrome with gold (#D97706) accent on dark (#0F0F0F) or warm-paper cream (#F2EAD9). Style references: Whoop's data-rich elegance, Strava's modern editorial, Calm's clean illustrations. Avoid: stock fitness photos, women-in-sports-bras imagery, cartoon faces, generic gym tropes, rainbow accents, motivational instagram aesthetic. Format: SVG preferred, paths named for theming. Use Inter font in any text. Marketing/App Store assets will be requested in a separate brief later.

---

## 8 · Gönderme stratejisi

**Mesaj 1 — Brand kit + first asset:**
> "Section 2 (Brand identity) + Section 7 (one-line brief). İlk önce **5.1 Anatomy diagram** (front + back) üret. Approve ettikten sonra devam edelim."

**Mesaj 2 — Empty states + backgrounds:**
> "5.2 Empty state set (5 adet) + 5.6 Background texture (3 adet)."

**Mesaj 3 — Onboarding:**
> "5.3 Onboarding illustration set (8 adet)."

**Mesaj 4 — Icon sets:**
> "5.4 Muscle group icons (11) + 5.5 Equipment icons (8)."

**Mesaj 5 — Tier 2 batch:**
> "5.7 Achievement badges (30) + 5.8 Level insignia (7) + 5.9 Founding medal + 5.10 Program icons (10)."

Her batch'te orjinal Section'ı + sample screenshot'u yapıştır.

---

## 9 · Asset hazır olunca bende ne lazım

Asset'leri `assets/` altına indirdiğinde söyle, ben:
1. `pubspec.yaml`'a asset path'leri ekleyeyim
2. `flutter_svg` paket entegrasyonunu yapayım (zaten var)
3. CustomPainter'lı widget'ları SVG yükleyen versiyona değiştireyim:
   - `lib/widgets/empty_art.dart` → SVG-based
   - `lib/widgets/anatomy_silhouette.dart` → SVG-based, named paths color override
4. `lib/services/achievement_service.dart`'ı badge SVG path okuyacak şekilde güncelleyeyim
5. Library / Active Workout / Onboarding / Profile / Progress ekranlarında yeni asset'leri yerleştireyim
6. Background texture'ları tema sistemine entegre edeyim (her tema kendi bg'sini kullansın)

---

## 10 · App Store / Marketing (sonra)

Uygulama içi asset'ler bitince ayrı brief açılacak:
- App Store screenshot template + 10 ekran capture
- Landing page hero
- Sosyal medya kit
- PR share card
- Notification icon
- Watch complication

Şimdilik bu tier'a girmiyoruz.

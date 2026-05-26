# VELT — Premium Polish Audit (Full App)

**Goal:** Identify every concrete change required to push VELT from
"feature-complete" to "feels like a $60/yr premium app".

**Method:** Per-screen walkthrough + cross-cutting concerns + prioritized
task list with effort/impact ratings.

**Date:** 2026-05-21
**Codebase:** 29k LOC across 23 Dart files

---

## 1. Cross-cutting issues (apply to multiple screens)

These are the highest-leverage fixes — touching one foundation file
changes the whole app.

### 🔥 1.1 Hero number scale is too small
**Where:** Stat blocks across Home, Profile, Active Workout header, Workout
Summary, Progress KPIs.

**Problem:** Premium fitness apps (Fitbod, Whoop, Strava) use 48–64px for
hero stats. VELT uses 17–32px — feels like a dashboard, not a "trophy
moment".

**Fix:**
- Profile hero card: workout count goes from 20px → 38px
- Workout Summary: volume number 24px → 56px with animate-from-zero
- Home "Today's Plan" hero: name 34px → 40px
- Active workout finish summary: same — big numbers feel like reward

### 🔥 1.2 Spacing rhythm inconsistent
**Where:** Almost everywhere — random `SizedBox(height: 8)`, `12`, `14`, `18`.

**Problem:** No vertical rhythm. Premium apps use a strict 4pt grid
(typically 8/16/24/32/48 only). We have 11+ different values.

**Fix:** Audit & snap to 8pt steps. Create `AppSpacing` constants and
forbid raw values via lint.

### 🟡 1.3 Border / divider opacities inconsistent
**Problem:** Some borders use `c.divider`, others `c.divider.withValues(alpha: .5)`,
some `width: 1`, others `width: 0.5`. Inconsistency reads as "sloppy".

**Fix:** One divider color, one width (0.5 hairline on light bg, 1px on dark).

### 🟡 1.4 Pill button heights vary
**Where:** 26, 28, 30, 34, 38px pill heights observed.

**Fix:** Standardize to two — small (24) and medium (32). Codify in shared widgets.

### 🟡 1.5 Letter spacing inconsistent
**Where:** Display titles sometimes have `-0.4`, sometimes `-0.8`, sometimes `0`.

**Fix:** Set per type scale once in `AppTypography`:
- display: -0.6
- title: -0.2
- body: 0
- caption: +1.4 (uppercase only)

### 🔥 1.6 No entrance animations on screen content
**Problem:** Every screen mounts instantly. Hero numbers don't count up.
Cards don't fade/slide in. Premium apps have constant subtle motion.

**Fix:**
- Tab switch: 120ms crossfade
- Hero stats: animate from 0 to value with `Tween<double>` over 600ms
- List items: stagger fade-in with 30ms delay each (max 8 items)
- Page push: use Cupertino slide on iOS

### 🟡 1.7 Brand voice drifts
**Where:** Onboarding says "Athlete" (formal). Home empty state says "Day one — let's go." (casual). Legal pages use "We" (corporate).

**Fix:** Adopt one voice across the app — confident, no-bullshit, second-person ("You crushed a PR. Keep going."). Audit every string.

### 🟡 1.8 Zero imagery
**Problem:** Every screen is type + flat color. No illustrations on empty
states, no exercise demo thumbnails, no muscle diagrams. Hevy/Strong have
exercise icons; Fitbod has full animations.

**Fix:**
- Phase 1: SVG line illustrations for 5 empty states (Home, Progress, Nutrition, History, Routines)
- Phase 2: Static muscle silhouettes (anatomy chart with target muscle highlighted) for exercise detail
- Phase 3: Looping 5-sec WebM clips for 30 most-used exercises (Pro)

### 🟡 1.9 Amber accent overuse
**Where:** Every CTA, every active state, every pill, every header eyebrow.

**Problem:** Premium apps use accent restraint — one or two amber moments
per screen, rest in muted tones.

**Fix:** Replace 40% of `c.accentIron` usages with `c.textSecondary` or
`c.successLime`/`c.warningAmber` where semantically appropriate.

### 🟢 1.10 Bottom nav icons feel rigid
**Where:** `_NavIconPainter` in `lib/app.dart`.

**Problem:** Custom-painted icons don't have the smoothness of Material
Symbols Rounded.

**Fix:** Switch to Material Symbols (already available via `Icons`
package). Keep custom only for the brand mark.

### 🟢 1.11 No subtle UI sounds
**Problem:** All feedback is visual + haptic. Premium iOS apps often have
subtle UI sounds (set-complete chime, PR fanfare).

**Fix:** Optional. 3 sound effects: set complete tick, PR fanfare, rest
timer urgent. User toggle in Profile → Notifications.

---

## 2. Per-screen analysis

### 2.1 Onboarding (1552 LOC, 8 steps)

**Strengths:** ATT + notification permission well-integrated; mini-paywall placed at step 5 is conversion-correct.

**Issues:**
- 🟡 **Too many steps for casual users** — 8 steps before first interaction. Hevy onboards in 3.
- 🟡 **Visually similar steps** — every step is "text + buttons". No illustrations per topic.
- 🔥 **No skip / "do this later"** for non-critical steps (frequency, target weight, height).
- 🟡 **Progress indicator** unclear at a glance — what step am I on, how many left.
- 🟢 **Step transitions** are instant; should slide.

**Fixes:**
1. Show a thin progress dot row at top (●●●○○○○○) with current step amber
2. Add "Skip for now" subtle link on optional steps
3. Add 1 SVG illustration per step (8 total — goal icons, body shape, etc.)
4. Slide right→left transitions between steps (300ms)
5. After step 5 (paywall), only 3 quick taps left (notifications + ATT + finish)

---

### 2.2 Home (1834 LOC)

**Strengths:** Quick access tiles, repeat session strip, readiness card.

**Issues:**
- 🔥 **"Today's Plan" hero generic on first launch** — says "Empty Workout is ready" which is unhelpful. Should say the recommended program name or "Tap a goal-based suggestion below".
- 🟡 **Streak number too small** — currently 11px. Should be the 2nd biggest number on screen after volume.
- 🟡 **Stats numbers static** — Readiness 78 doesn't pulse / animate on entry.
- 🟢 **Quick access tiles** feel disconnected from the hero rhythm.
- 🟢 **Repeat session strip** cards are too narrow (170px); user can only see 2 at once.

**Fixes:**
1. Hero card: detect if user has no routines → show "Pick your starting point" with goal-based suggestions (PPL / 5x5 / Upper-Lower) as 3 tappable mini cards
2. Streak: bump to 24px w900 bold, add a flame icon next to it
3. Animate readiness ring (0 → value over 700ms) on first paint
4. Tilt repeat cards: 200px wide, show 2.5 in viewport
5. Add "Last 7 days" mini-bar visualization (already exists as `last7Days` data — surface it)

---

### 2.3 Train (2352 LOC)

**Strengths:** Today/Routines/Library segment, hero card, prebuilt programs.

**Issues:**
- 🔥 **Today + Routines overlap** — Today shows queued workout, Routines also shows user routines. User can't tell what's different.
- 🔥 **Hero card duplicates Home** — Home shows "Today's Plan", Train shows "Empty Workout is queued". Two screens, same content.
- 🟡 **"Recommended" + "All programs" two sections** — semantically same. Merge into one with the recommended one ribboned.
- 🟡 **Program cards text-heavy** — name + level + days/week + dot-list of muscles. Could be 1 line + tag pills.
- 🟢 **Build routine button** small; should be primary CTA on this tab.

**Fixes:**
1. Drop the "Today" segment entirely — Home owns "today", Train owns "what to do over time"
2. New Train tab structure:
   - "My routines" (with + create CTA)
   - "Recommended for you" (single card based on profile)
   - "All programs" (filterable grid)
   - "Exercise library" (entry)
3. Program card redesign: hero image + name + 3 tags (level, days, goal) + Start button

---

### 2.4 Exercise Library (989 LOC)

**Strengths:** Muscle grid, search, equipment filter, detail sheet with cues.

**Issues:**
- 🟡 **No exercise images/icons** — every row looks identical except for the muscle abbreviation badge.
- 🟡 **No difficulty filter chip** — beginners can't filter to beginner exercises.
- 🟡 **Detail sheet lacks visual demo** — text-only instructions. Premium apps show looping clip.
- 🟢 **"Other muscles" section unclear** — when user filters Chest, the "Other muscles" section appears below but unclear why.

**Fixes:**
1. Add a static silhouette muscle diagram in the detail sheet header (SVG, target muscle highlighted)
2. Add difficulty chip row (All / Beginner / Intermediate / Advanced)
3. Hide "Other muscles" when a specific muscle is filtered
4. Phase 2: 5-sec looping clips for top 30 exercises (Pro feature)

---

### 2.5 Active Workout (4334 LOC — largest file)

**Strengths:** Pro header, exercise chip strip, big set rows, plate calculator, RPE, supersets, swap.

**Issues:**
- 🟡 **Exercise card header cramped** — 4 small icons (notes / plate / info / swap / link / X). On smaller phones overlaps name.
- 🟡 **No exercise demo on info sheet** — only text cues.
- 🔥 **PR celebration confetti can feel cheap** — confetti is a common spam effect. Premium might be: gold radial pulse + subtle haptic + "NEW PR" badge slide-in.
- 🟡 **Rest timer banner static** — could have a thin progress arc around the whole banner.
- 🟢 **Notes field hint** — "Add notes (form cues, tempo, RPE...)" but no expand button to make it larger.
- 🟢 **Add Set button** could be split into smaller chip (just `+`) + warmup, currently full row.

**Fixes:**
1. Collapse 4 icons into a "..." overflow menu on exercise card header; keep only notes + plate calc visible
2. Replace confetti with a custom `_PRBadgeAnimation` widget (radial pulse, gold gradient sweep, text slide-in, 800ms)
3. Rest timer: add `CustomPaint` arc around the banner counting down
4. Notes field: tap to expand into a bottom sheet with formatting

---

### 2.6 Workout Summary

**Strengths:** PR celebration overlay, stats display.

**Issues:**
- 🔥 **Volume number doesn't animate** — sits there at final value. Should count up from 0 in 800ms.
- 🟡 **Share card design unclear** — generated but image quality / branding undefined.
- 🟡 **No "how that compares to your average"** — surfacing relative performance would make every workout feel like progress.

**Fixes:**
1. Animate volume + duration + sets numbers on entry (Tween)
2. Add a line: "+18% volume vs. last week" with up arrow
3. Share card: 1080x1920 PNG with VELT wordmark + workout summary + PR badges + watermark

---

### 2.7 Workout History (1494 LOC)

**Strengths:** List view with VeltRowCard, detail screen with Repeat CTA.

**Issues:**
- 🟡 **No month group sticky headers** — scrolling 100 workouts hard to scan.
- 🟡 **No mini-sparkline per row** — each row is just text. Adding a 60×20px volume bar would make trends visible.
- 🟢 **Filter / search missing** — can't find "all bench workouts".

**Fixes:**
1. Sticky `_HistoryMonthHeader` (e.g. "MAY 2026") with workout count
2. Mini sparkline: last 4 workouts volume as tiny bars on each row
3. Search bar + muscle/program filter (Phase 2)

---

### 2.8 Exercise Detail / PR Detail (1969 LOC)

**Strengths:** 1RM estimate, sparkline chart.

**Issues:**
- 🟡 **Chart is plain line** — could be filled area + dots on PRs + tooltip on tap.
- 🟢 **Form cues not shown here** — only in library detail sheet. Should mirror them.

**Fixes:**
1. Filled area chart with PR markers
2. Embed form cues from `exercise_library` in this screen too

---

### 2.9 Routine Editor (1007 LOC)

**Strengths:** Functional.

**Issues:**
- 🔥 **Looks like a list editor, not a "build your routine" experience.**
- 🟡 **No drag handles visible** — reorder is hidden behind long-press.
- 🟢 **No template starter** — empty routine starts blank; could offer "Start from template".

**Fixes:**
1. Add a "What's this routine for?" header with goal tag + day suggestion
2. Visible drag handle (≡ icon) on each exercise
3. "Add from template" button → quick picks (Push / Pull / Legs starter)

---

### 2.10 Nutrition (2514 LOC)

**Strengths:** Calorie ring, water tracker, quick-log, AI Nutritionist card.

**Issues:**
- 🔥 **No meal grouping** — entries are a flat list. Premium apps group by Breakfast / Lunch / Dinner / Snack.
- 🟡 **Water tracker static** — no fluid animation on tap.
- 🟡 **Calorie ring not animated on entry**.
- 🟢 **Quick log items lack visual** — no food emoji or icon.
- 🟢 **No barcode scan placeholder** (Pro feature stub).

**Fixes:**
1. Add `mealType` enum to FoodEntry (breakfast/lunch/dinner/snack, auto-detect by hour or manual)
2. Group "Today's log" by meal type, with sub-totals
3. Water tap: animate a wave fill into a glass shape
4. Animate calorie ring 0 → current on entry
5. Add emoji per food in quick log (🥚 Eggs, 🍗 Chicken breast, 🥣 Oats)
6. Phase 2: "Scan barcode" button → opens camera placeholder for Pro

---

### 2.11 Progress (1774 LOC)

**Strengths:** Volume chart, delta banner, muscle breakdown card, bodyweight, AI Insights pro card.

**Issues:**
- 🟡 **Muscle balance card is bar list** — premium apps use silhouette diagram with muscle groups colored by intensity.
- 🟡 **Personal records list** — could be more celebratory with golden borders.
- 🟢 **Bodyweight chart empty most of the time** — needs better hook to log.
- 🟢 **No goal tracking** — "you set a bench PR goal of 100kg — current 87.5kg" would be motivating.

**Fixes:**
1. Build `_AnatomyMuscleCard` — SVG silhouette + intensity overlay
2. PR cards: gold border + small "+5kg in 30d" delta
3. Goal tracking: set a target lift weight in Profile, show progress to it in Progress

---

### 2.12 Profile / Settings (2969 LOC)

**Strengths:** Hero card, lifetime stats, achievements link, VELT PRO upsell, account, preferences, goals, data, about, danger zone.

**Issues:**
- 🔥 **7 sections is too many** — Account / Appearance / Workout Settings / Goals / Data / About / Danger.
- 🟡 **"Theme" surface** in Preferences → Theme. Should be one-tap from the hero card with a small palette swatch.
- 🟢 **Sign in row collapses with account info** — works, but could be a Profile Detail screen.

**Fixes:**
1. Restructure to 5 sections: **Account · Workout · Notifications · Data · About**
2. Move Theme/Unit/Rest timer under "Workout"
3. Move Privacy/Terms/Disclaimer/Version under "About"
4. Move Export under "Data" (already done)
5. Sign-in remains under "Account"
6. Hero card: theme swatch (5 dots) at top-right of card — tap = open theme sheet

---

### 2.13 Achievements (408 LOC)

**Strengths:** Level card, monthly challenge, 30 badges in 5 categories.

**Issues:**
- 🟡 **"Recently unlocked" section missing** — when user just earned a badge, no special place to see it.
- 🟢 **Locked badges look the same as in-progress** — both grey. In-progress should have a different visual cue.

**Fixes:**
1. Add "Recently unlocked" strip at top (last 5 unlocks within 30 days)
2. In-progress badges: amber accent on the progress bar; locked = grey

---

### 2.14 Auth / Sign in (447 LOC)

**Strengths:** Apple, Google, email magic-link.

**Issues:**
- 🟢 **Hero "Never lose a workout." OK but lacks visual**
- 🟢 **No password input** — only magic link. Could add password as alternative (Supabase supports it).

**Fixes:**
1. Hero illustration: a phone with cloud icon (SVG)
2. Add password tab next to magic-link

---

### 2.15 Paywall (639 LOC)

**Strengths:** Plan cards, BEST VALUE ribbon, feature list, restore button.

**Issues:**
- 🟡 **Feature cards static** — could have entrance animations stagger.
- 🟡 **No "trusted by 12,000 lifters" social proof** (add once we have users).
- 🟢 **Skeleton works but flicker on fast networks**.

**Fixes:**
1. Stagger feature cards fade-in (50ms delay each)
2. Phase 2: Social proof avatar row + count when we have users

---

### 2.16 About / Legal (232 + 352 LOC)

**Strengths:** Comprehensive content.

**Issues:**
- 🟡 **Wall of text** — sections not visually separated, hard to scan.
- 🟢 **No "Last updated" date prominent** (only in eyebrow).

**Fixes:**
1. Add small section icons (privacy = lock, terms = scroll, medical = stethoscope)
2. Larger "Effective" date as standalone row

---

### 2.17 Plate Calculator (389 LOC)

**Strengths:** Visual bar with plates, color-coded, ±5/10 chips.

**Issues:**
- 🟢 **Plates appear all at once** — could animate sliding onto the bar.

**Fixes:** Slide-in animation (200ms stagger) when weight changes.

---

### 2.18 Rest Timer Banner (321 LOC)

**Strengths:** Ticker-driven countdown, urgent state ≤30s.

**Issues:**
- 🟢 **Could add CustomPaint progress arc** around the banner.

**Fix:** Already implemented? Verify visual. If not, add ring.

---

### 2.19 Set Row (1163 LOC)

**Strengths:** Big numbers, quick chips, badges, tap-to-copy prev.

**Issues:**
- 🟢 **"tap to copy" hint 8.5px** — borderline accessibility. Should be 10px min.
- 🟢 **Drag handle invisible** — must long-press to reorder.

**Fixes:**
1. Bump "tap to copy" to 10px
2. Show a faint `≡` icon at far right when set is the only one in edit mode (visual affordance for reorder)

---

## 3. New ideas (additions, not fixes)

These would add genuine premium feel — not in the original roadmap.

### ✨ 3.1 Onboarding-to-first-PR celebration chain
A scripted experience: user completes onboarding → starts first workout → completes first set → first PR is automatic since they have no history → full-screen celebration with their name + "Welcome to VELT. This is rep one of a million." → unlocks a special "Founding Member" badge.

### ✨ 3.2 Streak resurrection
When user breaks a 7+ day streak, app proactively offers: "We saved your record streak as a milestone. Start fresh — your previous PRs are intact." Reduces churn.

### ✨ 3.3 Smart "Suggested next workout"
Based on muscle recovery (days since training each muscle), suggest "Today: hit chest — it's been 5 days." Premium retention feature.

### ✨ 3.4 Apple Watch live workout (Pro)
Standalone Watch app for set entry + rest timer + heart rate. App Store category boost.

### ✨ 3.5 Photo progress journal
Optional weekly body photo upload, swipe between weeks, opt-in only, end-to-end encrypted. Premium privacy story.

### ✨ 3.6 PR sharing storyboards
Auto-generate Instagram Story-sized animated PR cards (1080×1920, 5-sec MP4) when user hits a PR. One-tap share. Drives organic growth.

### ✨ 3.7 Plate weight game
For new lifters: a tiny inline game ("can you match 80kg?") that teaches plate math. Engagement + retention.

### ✨ 3.8 Workout journaling sentiment
Optional 1-tap mood selector at workout finish (😤 strong / 🙂 ok / 😩 tough). Track mood vs. volume over time as a Pro insight.

---

## 4. Prioritized task list

Format: **[P-tier]** title — `~hours` (impact reasoning)

### 🔥 P0 — Premium feel critical (do first, this week)

1. **Hero number scale-up across the app** — `~3h` (single biggest visual upgrade)
2. **Animate values on entry** (volume, streak, calorie ring, readiness) — `~4h` (motion = premium)
3. **Spacing rhythm audit & snap to 8pt grid** — `~3h` (foundation)
4. **Brand voice pass** — `~2h` (rewrite every string to one consistent voice)
5. **Tab switch crossfade + page push slide on iOS** — `~2h`
6. **Train tab restructure** (drop Today segment, merge programs) — `~3h`
7. **Home empty-routine flow** (goal picker mini-cards) — `~2h`
8. **PR celebration redesign** (replace confetti) — `~3h`

### 🟡 P1 — Strong polish (next two weeks)

9. **Onboarding: progress dots + skip + slide transitions** — `~3h`
10. **Profile section consolidation** (7 → 5) — `~1h`
11. **Achievements: Recently unlocked + in-progress visual distinction** — `~2h`
12. **Nutrition: meal grouping (B/L/D/S)** — `~3h`
13. **Nutrition: water wave animation + calorie ring entry animation** — `~2h`
14. **Workout History: month sticky headers + mini sparklines** — `~3h`
15. **Library: difficulty chip filter** — `~1h`
16. **Workout Summary: animated stats + "+X% vs last week"** — `~2h`
17. **Plate calculator: plate slide-in animation** — `~1h`
18. **Active workout: collapse exercise card header icons into overflow** — `~2h`
19. **Exercise detail: filled area chart + PR markers** — `~3h`
20. **Theme swatch in Profile hero card** — `~1h`

### 🟢 P2 — Nice to have (when there's room)

21. **SVG illustrations on 5 empty states** — `~5h` (find/commission illustrations)
22. **Smart "Suggested next workout"** — `~4h`
23. **Streak resurrection flow** — `~2h`
24. **Goal tracking** (bench PR target) — `~3h`
25. **Mood sentiment at workout finish** — `~2h`
26. **History search + filter** — `~3h`
27. **Auth password option** — `~1h`
28. **About page: section icons + larger date** — `~1h`
29. **Material Symbols on bottom nav** — `~1h`
30. **Anatomy silhouette for muscle balance** — `~6h` (SVG work)

### ✨ Phase 2 — Big-ticket new features

31. **PR sharing storyboards (1080×1920 animated MP4)** — `~8h`
32. **Photo progress journal (Pro)** — `~10h` (storage backend lazım)
33. **Apple Watch companion** — `~3 days` (Mac + Xcode lazım)
34. **Looping exercise clips (top 30, Pro)** — `~5 days` (video kaynak + production)
35. **Onboarding-to-first-PR celebration chain** — `~4h`

---

## 5. Total effort summary

| Tier | Items | Est. hours | Spread |
|------|-------|------------|--------|
| P0 | 8 | ~22h | 1 working week |
| P1 | 12 | ~26h | 2 working weeks |
| P2 | 10 | ~28h | flexible |
| ✨ Phase 2 | 5 | ~50h+ | dış kaynak / Mac gerekir |

**Suggested rollout:**
- This week: P0 #1–4 (foundation: typography, motion, spacing, voice)
- Next week: P0 #5–8 (UX restructure)
- Week 3: P1 first half
- Week 4: P1 second half + a Phase 2 starter

---

## 6. Definition of "premium feel"

When all P0 + P1 items are done, the app should pass these tests:

1. **5-second test:** Show any screen to a stranger for 5 sec. They say "this looks like a paid app."
2. **Hand-off test:** Hand the phone to a lifter who's never seen it. They can log a set within 60 seconds without instruction.
3. **Receipt test:** When they hit a PR, the celebration is more memorable than any free app.
4. **Quiet test:** Turn off sound and haptics. The app still feels alive thanks to motion.
5. **Empty test:** Day-one Home + Progress with no data look as good as fully populated.

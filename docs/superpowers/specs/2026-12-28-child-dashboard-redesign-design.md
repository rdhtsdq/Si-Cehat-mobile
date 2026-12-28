# Redesign UI Dashboard Mode Anak (`ChildHomeScreen`)

**Date:** 2026-12-28
**Status:** Approved by user

## Intent & Why
Make the Child Mode Dashboard (`Beranda`) feel joyful, scannable, and clearly distinct from the `Belajar` tab. Previously, `ChildHomeScreen` stacked 5 identical full-width adventure rows below a plain header and banner, leaving daily mission progress and badges hidden in another tab and relying on inconsistent OS emojis.

## Goals
- Replace the monotonous 5-row vertical stack with a layered **Adventure Board + Daily Progress** layout.
- Surface daily progress directly on the dashboard: XP, unlocked badges count, hydration counter with quick `+1 Gelas` action, and daily mission completion progress bar.
- Present adventures with clear visual hierarchy: 1 featured full-width hero card (`Kebun Gizi Pixel`) + 2×2 playful pastel bento grid (`Buku Cerita`, `Gerak Yuk!`, `Detektif Gula`, `Piring Sehat Nimbo`) + a `"Lihat semua"` shortcut to the `Belajar` tab.
- Replace plain emojis on main dashboard cards and header with a cohesive set of 7 custom warm storybook flat-vector illustrations (`assets/child/`).
- Preserve all existing routes, Parent Gate access (`Mode Orang Tua` tooltip), Warm Orange & Cream palette (`ChildColors`), WCAG AA contrast (>= 4.5:1), large kid-friendly touch targets, and zero overflow at `360×640` with `1.5×` text scaling.

## Non-Goals / Anti-Goals
- Do not change Parent Mode (Calm Sage) theme or screens.
- Do not add Mini Market back into Child Mode.
- Do not change business logic, backend APIs, or database schema.
- Do not let text overflow or truncate unreadably on small viewports or large accessibility font scales.

## Approaches Considered
1. **Custom Storybook Illustration Set + Bento Adventure Board (Chosen):** Generate 7 consistent flat-vector storybook illustrations (header mascot, check-in journal, and 5 adventure cards) paired with an overlapping daily progress card, featured hero game card, and 2-column adventure grid. Best visual delight and cross-platform consistency.
2. **Header + Featured Card Illustrations Only:** Lighter asset footprint, but creates visual inconsistency between illustrated top cards and emoji bottom cards.
3. **Code-Drawn Geometric Decorations Only (`CustomPainter`):** Minimal asset size, but lacks expressive child-friendly characters.

## Layout & Component Plan
1. **Header (`ChildColors.primary`):** Soft decorative circles/clouds, greeting (`Petualangan Sehat` / `Halo, {childName}!`), Parent Mode lock button (`tooltip: 'Mode Orang Tua'`), and custom smiling child mascot illustration (`hero_kid.png`) in a warm framed medallion on the right.
2. **Overlapping Daily Progress Card (`ChildColors.paper`):** Slightly overlaps header bottom edge via negative transform/Stack; shows XP + badge count chips (tapping navigates to `Bintangku` tab index `3`), hydration progress (`{water}/8 gelas`) with quick `+1 Gelas` button wired to `trackerProvider.incrementWater` + `childEducationProvider.syncActivityBadges`, and daily mission progress bar (`{completed}/{total} misi hari ini`).
3. **Quick Check-in Banner (`Catat Kegiatanku`):** Honey-cream highlighted card with custom notebook illustration (`checkin_journal.png`), dynamic subtitle based on `tracker.childActivityCount`, tapping navigates to `Kegiatanku` tab index `2`.
4. **Petualangan Seru Section:** Section header with `"Lihat semua"` button (navigates to `Belajar` tab index `1`):
   - **Featured Hero Card:** Full-width `Kebun Gizi Pixel` card in soft garden mint (`ChildColors.gardenBg`) with `kebun_gizi.png`, short description, and clear `"Main Sekarang"` pill CTA.
   - **2-Column Bento Grid:** Uses responsive `LayoutBuilder` / `Row` pairs (so rows auto-size cleanly at `1.5×` text scale without fixed-aspect `GridView` overflow!) for:
     - `Buku Cerita` (`storyBg` / `storyTeal`, `buku_cerita.png`, `"15 kisah seru"`)
     - `Gerak Yuk!` (`berryBg` / `berryPurple`, `gerak_yuk.png`, `"${edu.completedMoveIds.length}/12 hari ini"`)
     - `Detektif Gula` (`softOrange` / `primary`, `detektif_gula.png`, `"${edu.solvedSugarIds.length}/12 selesai"`)
     - `Piring Nimbo` (`skyBg` / `skyWater`, `piring_nimbo.png`, `"Susun piring sehat"`)

## Verification Plan
- `flutter analyze` passes with 0 errors/warnings.
- `flutter test` passes all existing tests plus new widget tests covering:
  - Daily progress card rendering (XP, badges, water count, mission progress) and `+1 Gelas` quick action updating state.
  - All 5 adventure destinations still present and navigable; `"Lihat semua"` switches to `Belajar` tab; `Catat Kegiatanku` switches to `Kegiatanku` tab.
  - Zero overflow at `360×640` with `1.5×` text scaling.
  - Contrast and Parent Mode theme tests continue passing.

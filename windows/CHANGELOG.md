# DalCalendar for Windows release notes

Keep the newest entry first. For each Windows release, update `VERSION` and
`BUILD` alongside this file. Use SemVer, increment the build number by one, and
preserve entries already committed or tagged.

---

## 1.16.1 (build 93) — 2026-12-15

### Added

- In-popup live Search panel for events, tasks, and observances with category filters (`All`, `Events`, `Tasks`, `Observances`) and jump-to-date selection.
- Optional time and AM/PM / 24-hour toggles for the tray tooltip display.
- Optional "Cross out past days" toggle in Calendar settings (strikes past days and hides the today circle when enabled).
- Six new tray/menu-bar date formats (`usYearMonthDay`, `usMonthDay`, `usWeekdayMonthDay`, `ukDayMonthYear`, `isoYearMonthDay`, `caMonthDayYear`) plus BiDi formatting parity.
- Expanded `STANDARD_TIMEZONES` to 37 curated global timezones and observances dataset to 135 entries.

### Modified

- Gregorian calendar month grids now start on Monday (`M T W T F S S`) with neutral weekend column headers.
- Independent primary and secondary calendar holiday coloring in month grids.
- Version and build number aligned with macOS `1.16.1 (build 93)`.

## 1.14.1 (build 1) — 2026-12-12

### Added

- No additions.

### Modified

- Windows releases have their own version, build number, and release schedule.
- Check for updates finds newer Windows downloads even when a macOS release is marked Latest.

### Removed

- No removals.

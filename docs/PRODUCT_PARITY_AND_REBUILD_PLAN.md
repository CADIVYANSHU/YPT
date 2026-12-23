# Study Together — YPT parity and rebuild plan

## Reference boundary
This project will implement an original study-product experience informed by YPT's publicly documented features and the user's own observations of the YPT app. It will not reuse YPT source code, proprietary assets, trademarks, or private APIs.

## Research snapshot (23 December 2026)
Public App Store / Google Play material describes YPT as a study timer, tracker, planner and study-group product. Publicly documented capabilities include:
- Subject-based time tracking; focus stopwatch and Pomodoro.
- Daily planner / to-do list; recent release notes describe a timeline with schedule blocks and study/sleep records.
- App distraction blocking / allowed apps (native OS capability; not available to a normal browser-only web app).
- Study groups, shared activity and real-time rankings.
- Study statistics by day, week and month.
- Wear OS / Apple Watch integrations (native platform capabilities; not part of a browser-only implementation).
- The published YPT terms also describe camera-based group study (cam-study), digital items/study tokens, free and paid content, gifting, flashcards/books and in-app purchases. These are additional parity areas to investigate; real-money purchasing is excluded from the free-first build.
- Recent release notes also describe relative statistics, AI chat using study records, bulk moving To-Dos, profile decoration (backgrounds, stickers, text, countdowns), phone lock for schedule blocks, and app performance fixes.

The user's direct YPT feature observations additionally require parity planning for: calendar, store, attendance, invitations, notifications, internal settings, and day schedule. Exact behaviour and sub-screens for these items must be verified against the installed YPT app/screenshots where public documentation is insufficient.

## Product direction
A responsive, pastel-card study workspace for CA Foundation, CA Intermediate and CA Final learners. Keep the YPT-style core loop (plan → focus → log → review → study with peers) while adding CA syllabus depth, chapter/topic progress, revision analytics and question targets.

## Feature matrix

### Existing implementation to preserve, audit and redesign
- Authentication and learner profile.
- Subject setup, stopwatch, Pomodoro, session recovery.
- Daily planner / To-Do and study history.
- Groups, invite-code joining, chat, group ranking and presence.
- Study statistics and subject summaries.
- Hierarchical syllabus and CSV import.
- Revision plans, question targets, deadline alerts and notifications.
- Learner discovery, privacy controls, private chat, one-to-one audio and group voice rooms.

### Required parity work
- Home / day schedule: timeline blocks, study and rest/sleep blocks, quick-add, repeat rules, move/reschedule, daily agenda.
- Calendar: month/week/day views, session heatmap, planned blocks, tasks, deadlines, attendance and exam countdowns.
- Attendance: configurable study attendance goals, daily check-in, streaks, missed-day handling, group attendance and attendance history.
- Invitations: friend, group and study-room invites; accept/decline; pending/sent history; deep links or invite codes.
- Notifications centre: unread count, categories, mark read/all read, actionable links, in-app delivery; optional browser notifications with permission.
- Store: virtual items / profile customization, earned rewards, gifting and inventory. Do not implement real-money checkout or paid integrations in the free-first release; paid items remain explicitly unavailable. Investigate flashcards/books as a separate learning library module.
- Cam-study: investigate browser-based opt-in study room/video sharing as a separate consent-first feature; do not activate camera or publish video without explicit per-session permission.
- Settings: account/profile, study preferences, timer/Pomodoro, schedule, privacy, notifications, appearance, accessibility, data export/delete, session/device management and about/help.
- Profile customization: theme/background, stickers/badges, text and countdowns, with original assets.
- Relative statistics and richer analytics.
- AI study assistant: defer until a free model/API path and privacy/cost controls are selected; do not silently add a paid dependency.
- Native-only features (OS app blocking, Wear OS, Apple Watch, native push) require a separate native client and are not to be falsely represented as available in web.

### CA-specific additions
- CA course/group structure: Foundation, Intermediate (Group I/II), Final (Group I/II).
- Subjects, papers, chapters, topics, subtopics and questions.
- Chapter/topic completion and revision attempts (including repeated 2nd/3rd revisions).
- Per-subject, per-chapter and whole-syllabus progress.
- Question targets, completed-question counts and deadline tracking.
- Subject dedication, revision analytics and study-session linkage to syllabus nodes.
- Multi-course/multi-group student scenarios and cohort-specific ranking.

## Design system: soft pastel cards
- Warm off-white canvas; pastel lavender, mint, peach, butter-yellow and sky-blue accents.
- Rounded cards, subtle borders, low-elevation shadows, clear typographic hierarchy.
- Consistent iconography, whitespace and responsive desktop/tablet/mobile navigation.
- Functional density without clutter: dashboard cards, day timeline, compact calendar, clear bottom/side navigation.
- Accessible contrast, keyboard focus, reduced-motion support and responsive states.
- No YPT logo, copied screenshots, proprietary illustrations or exact branded assets.

## Engineering loop (repeat for every feature slice)
1. Inspect existing source, database schema, policies and migrations.
2. Write acceptance criteria and failure cases.
3. Implement one coherent vertical slice on this branch.
4. Run TypeScript/lint/build and automated tests.
5. Run UI/workflow tests where a browser runner is available.
6. Run data-integrity, RLS/privacy and concurrency checks.
7. Fix all regressions; repeat steps 4–6.
8. Record evidence, unresolved limitations and next loop in the audit log.

## Test cohorts and simulation plan
Use isolated test fixtures and disposable identities only; never seed synthetic records into the user's live account. Required scenarios:
- 18+ students across CA Final, Intermediate and Foundation cohorts.
- Student 102: FR planner, 10 chapters; Financial Instruments with 7 topics; mixed completion/revision states (0, 1, 2 and 3 repetitions).
- Student 102 ↔ 106 direct chat; multiple groups and group chat.
- Timers, pause/resume, interruption/recovery, timezone/day-boundary handling.
- Calendar, attendance, invitations, notification read states and settings persistence.
- Whole-syllabus, subject, chapter and topic analytics.
- Group voice consent, join/leave, microphone denial, reconnect and ICE ordering.
- Load profiles at 10, 25, 50, 100 and 200 concurrent simulated users; report separately whether the test is a pure API simulation or a real browser/device test.

## Release gates
- No critical/high security or privacy defect open.
- All migrations reviewed; no destructive production migration without backup/approval.
- Every feature marked implemented has an acceptance test.
- Build and CI pass.
- Core flows pass for multiple independent users.
- Load report includes environment, concurrency, duration, throughput, latency percentiles, error rate and resource limits.
- Explicitly label native-only and deferred features; never imply they are available in web.

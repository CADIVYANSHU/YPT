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

## Community-researched YPT feature detail (23 December 2026)

Community sources add important details that the short store description misses:

### Core timer, tasks and planner
- Subject-based timer with a 5 AM study-day reset reported in the community manual (treat reset boundary as a configurable product rule, not hard-code without validation).
- Subject-linked To-Dos, repeat on selected weekdays, and move/copy tasks to other dates.
- Planner supports adding/editing past study records and break records; users report a break-record setting.
- Calendar integration/sync and timetable/scheduler are separate requirements from the home timeline. Include external calendar connection only if a free, privacy-conscious path is available.
- To-Do completion is a journal-like outcome, not only a binary checkbox: community tutorial describes Complete / Half / Nothing.
- Group views surface members' To-Dos and progress.

### Groups, attendance and accountability
- Group creation includes name, category, target study time, member limit, private/password option and introduction.
- Invite via QR code/link; groups can be searched by case-sensitive name.
- Group leader controls membership, group chat enablement, who may chat and message limits; historical community manual says chat may be restricted to break time.
- Member insights show total study time, allowed-app time, daily target completion and status.
- Wake-up/reminder action sends a notification to a group member.
- Group missions support configurable rules, verification times and frequency; documented examples include wake-up / sit-at-desk and photo proof. Mission participation appears in a logbook, ranking and member insights.
- A 2025 major-update notice lists time-lapse, calendar sync, personal story/diary, music, To-Do time tracking, missions and timetable/scheduler. Treat these as distinct modules, not just generic planner checkboxes.
- Community reports studying across multiple groups simultaneously; design membership and presence accordingly.
- Calendar has schedule/day-off controls; community manual describes marking day off from calendar schedule.
- Study timer history and daily reset behaviour need timezone-aware tests.

### Focus support and utility tools
- Allowed Apps list; app-blocking behaviour is native OS-only.
- Community tutorial mentions in-app dictionary, timer, stopwatch, basic calculator and white noise.
- CamStudy/photo accountability is not equivalent to live video; distinguish scheduled photo proof from optional camera/video study rooms.
- Time-lapse and music are separate study-session experiences; time-lapse requires camera/storage consent and music should use licensed or user-provided audio only.
- Pomodoro/break notifications are part of the expected focus workflow.

### Social/store/profile
- Community manual documents a Studicon Store, gifts, flame currency, purchased profile icons and group-level block list management.
- Current release notes add profile backgrounds, stickers, text and countdown decorations.
- Group posts / chat, invitations and group controls are more extensive than a simple group chat.
- A community thread also asks for friend-to-friend messaging, habit tracking and a desktop version, indicating web-first availability is a product differentiator.

### Community feedback and design risks
- Users praise subject time tracking, To-Dos, Pomodoro, app blocking, groups and time-lapse/accountability.
- Complaints/requests include: no satisfying audible Pomodoro alarm, nested/slow entry for past activity, desire for desktop/web, habit tracking, calls/video calls, and less competitive/social pressure. Recent Play Store feedback also reports needing a network connection for login and stopping sessions, plus a floating-timer break overlay defect; offline-first session buffering and overlay-state tests are useful quality targets.
- Recent community posts describe some users finding the app too social/competitive and disliking intrusive ads or gimmicky changes. Therefore Study Together should make social ranking optional, support private/personal-first mode, avoid forced ads, and allow users to mute group activity.
- A historical manual warns repeated-task deletion may delete prior generated tasks; implement safe recurrence editing with per-occurrence vs entire-series controls.

### Source quality note
Community manuals and threads are user-generated and may describe older versions or region-specific behaviour. Treat them as workflow evidence, not guaranteed current product specifications. Official store listings and release notes remain authoritative for currently advertised features.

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


## Refreshed YPT benchmark review — 23 December 2026
Official Google Play listing and recent release notes were rechecked before the Android pass. The current public feature set specifically highlights:
- A home timeline made from schedule blocks, study records and sleep records.
- Focus blocks with a phone-lock / Allowed Apps mode.
- Profile personalization using backgrounds, stickers, text and countdowns.
- Subject-based study tracking, Pomodoro, automatic session records, daily/weekly/monthly statistics, To-Dos, study groups and real-time group rankings.
- Optional Wear OS tracking on supported devices.

UX observations from recent public reviews:
- Keep core actions obvious; avoid hiding basic actions several layers deep as the product grows.
- Treat app blocking as a native Android capability, not a web/PWA promise.
- Make timer state resilient to navigation, refresh and connectivity loss; never silently inflate or lose a session.
- Rankings and group competition should be optional, because some learners find comparison motivating and others find it stressful.
- The latest home timeline is a useful organizing model, but should remain scannable on a small phone screen.

Android delivery boundary:
- The current Next.js app is being prepared as an installable PWA for immediate Android browser testing.
- PWA provides a home-screen launch surface and basic offline fallback; it does not provide OS-level app blocking, reliable background timer guarantees, Wear OS integration or native push guarantees.
- Native-only functions should be considered only after the mobile web/PWA workflows have been validated.

Benchmark references checked 2026-12-23: Google Play official listing https://play.google.com/store/apps/details?id=com.pallo.passiontimerscoped ; recent reviews and release notes on the same listing; independent overview https://www.typeitout.com/article/yeolpumta-study-tracker-for-neet-ss-preparation/ .

# Study Together

Study Together is a collaborative study tracker and syllabus planner with a neo-brutalist window-kit interface. It is an original implementation inspired by publicly documented study-timer workflows; it does not copy YPT's proprietary code, brand, assets or private APIs.

## Current release scope

- Supabase email/password authentication
- Subject setup, stopwatch and Pomodoro focus timer
- Pause/resume with elapsed-time persistence and interrupted-session recovery
- Study timeline, calendar to-do planner, statistics and subject summaries
- Private study groups, invite-code joining, group chat, daily group leaderboard
- Live group-room presence and realtime group messages
- Hierarchical syllabus: course/subject/chapter/topic/subtopic/question
- CSV syllabus import with Subject, Chapter, Topic, Subtopic and Question columns
- Timer sessions linked to a syllabus item and completed-question count
- Topic-level study history with duration and questions attempted
- Revision plans with deadline and repetition/pass tracking
- Question targets with progress, deadline audit and in-app alerts
- Scheduled deadline audit through Supabase pg_cron (15-minute cadence)
- Learner discovery with privacy controls for discoverability, chat requests and voice calls
- Consent-based personal chat requests and realtime private messaging
- Consent-based one-to-one audio calling and multi-participant group voice discussions using browser WebRTC, microphone permission, realtime SDP/ICE signalling and optional TURN relay configuration
- Neo-brutalist design: flat colour blocks, strong ink borders, hard offset shadows, sharp window panels and bold typography
- Empty states instead of fabricated sample records

## Routes

- `/` — Timer, timeline, planner, groups, ranking and statistics
- `/academy` — Syllabus builder/import, revision planner, question targets, study history and alerts
- `/connect` — Learner search, privacy settings, chat requests, private messages and voice calls

## Stack

Next.js 15, React 19, TypeScript, Supabase JS, PostgreSQL, Supabase Realtime and browser WebRTC.

## Windows setup

1. Install Node.js 20.9+.
2. Download or clone the repository.
3. Copy `.env.example` to `.env.local`.
4. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` to the Supabase project URL and publishable key. Never put a service-role/secret key in browser code.
5. Optional for more reliable audio calls: configure TURN URL, username and credential. Use short-lived credentials from a TURN provider in production; do not commit permanent credentials.
6. Run `npm install`, then `npm run dev`.
7. Open http://localhost:3000.

## Syllabus CSV format

Use a CSV with a header row. Required columns: `Subject,Chapter`. Optional columns: `Course,Topic,Subtopic,Question`. One row represents one path through the hierarchy. Repeat the subject/chapter/topic values for additional rows beneath the same branch. Blank optional values are skipped. The importer avoids duplicate nodes when the same branch is imported again.

## Database

Migrations are in `supabase/migrations`. The current Supabase project has migrations through:

- `0004_syllabus_revision_chat_calls.sql` — syllabus, revision, question targets, private chat and call signalling.
- `0005_fix_call_request_policy_and_realtime.sql` — corrected bidirectional call permissions and Realtime publication.
- `0006_privacy_notifications_deadline_audit.sql` — privacy toggles, in-app notifications and scheduled deadline audit.\n- `0007_secure_question_target_notification_trigger.sql` — secure target-achievement notifications.\n- `0008_group_voice_rooms_and_signalling.sql` — group audio rooms, member consent and peer signalling.\n- `0009_tighten_group_call_privacy.sql` — enforce voice opt-in for group invites and active-call signalling.

The deadline audit runs every 15 minutes through pg_cron. The question-target audit marks unmet targets missed and sends an in-app notification; completing a target generates a success notification. Revision plans past their deadline are also marked missed and notified.

## Audio calling notes

One-to-one audio calls are peer-to-peer WebRTC. Both users must have an accepted private chat and the recipient must allow voice calls. Group audio discussions invite only members who have enabled voice calls; each invitee must accept before joining. The browser requests microphone access only after the call is accepted. STUN servers are configured by default; a TURN relay is strongly recommended for reliable connections across restrictive NATs and corporate/mobile networks. Configure the optional TURN environment variables for production.

## Verification and release caveats

This codebase has been updated against the live Supabase schema. A full production build must pass in CI before treating the release as verified. Test with at least two separate learner accounts and separate devices/browsers for group presence, private chat, voice calling, privacy denial, CSV import, deadline alerts and timer recovery. Real audio depends on browser microphone permission and suitable network/relay configuration.

No OS-level app blocking, smartwatch integrations, or push notifications are included in this web release. Native mobile support and platform integrations are a later stage.

YPT public product references:
- https://play.google.com/store/apps/details?id=com.pallo.passiontimerscoped
- https://apps.apple.com/in/app/ypt-study-timer-tracker/id1441909643

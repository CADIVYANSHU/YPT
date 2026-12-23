# Study Together

A green, collaborative study workspace inspired by publicly documented YPT workflows. This is an original implementation and does not copy YPT proprietary code, branding, assets, or private APIs.

## Current prototype features

- Supabase email/password sign-in and sign-up
- Subject creation, stopwatch sessions, pause/resume and Pomodoro mode
- Timeline, calendar planner, to-do list and study statistics
- Study groups, invite-code join, group chat and group ranking foundation
- Hierarchical syllabus builder: course/subject/chapter/topic/subtopic/question
- Revision plans with repetition counts and due dates
- Question targets with progress and deadline status audit
- Public learner directory search and consent-based personal chat requests
- Private messages become available only after a chat request is accepted
- Voice-call permission requests and call signalling database foundation
- Responsive premium green UI with glass-like panels, metallic progress bars, shadows and hover transitions
- No generated sample students, sessions, group members, rankings or statistics

## Stack

Next.js 15, React 19, TypeScript, Supabase JS, PostgreSQL.

## Windows setup

1. Install Node.js 20.9+.
2. Clone this repository.
3. Copy `.env.example` to `.env.local`.
4. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` (the Supabase publishable key). Never put a service-role/secret key in browser code.
5. Run `npm install`, then `npm run dev`.
6. Open http://localhost:3000.

## Routes

- `/` — Timer, timeline, planner, groups and statistics
- `/academy` — Syllabus hierarchy, revision plans and question targets
- `/connect` — Learner search, chat requests, accepted private chat and call requests

## Database

The application uses the existing Study Together Supabase project. Migrations are in `supabase/migrations`. Migration 0004 adds syllabus hierarchy, revision plans, question targets, direct chat requests/messages, voice-call requests and call signalling records, with row-level security policies. Migration 0005 corrects bidirectional call-request permissions and adds the chat/call tables to Supabase Realtime.

The current prototype implements voice-call permission/invitation records, not the live WebRTC audio transport. Live audio needs a browser media layer, call lifecycle handling, ICE/STUN/TURN configuration, and careful permission/device testing before it can be called functional.

## Prototype limitations / next engineering steps

- Add actual WebRTC audio calling and reliable reconnect/timeout handling.
- Add realtime subscriptions and presence to group and direct chats.
- Connect timer sessions directly to syllabus nodes and persist topic-level study history.
- Add server-side scheduled deadline notifications for revision and question targets (the current question-target audit status is calculated from stored counts and deadlines when viewed/updated).
- Add profile/privacy controls, block/report flows, and stronger moderation.
- Run a full production build and security review before public deployment.

This is an evolving prototype. Features should be tested against the live Supabase schema and RLS policies before wider use.

YPT public product references:
- https://play.google.com/store/apps/details?id=com.pallo.passiontimerscoped
- https://apps.apple.com/in/app/ypt-study-timer-tracker/id1441909643

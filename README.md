# Study Together

Green-themed study tracker and planner inspired by publicly documented workflows in YPT. This is an original implementation; it does not copy YPT's proprietary code, branding, assets, or private APIs.

## Features included in this first web build
- Supabase email/password sign-in and sign-up
- Subject creation and subject-wise recorded time
- Stopwatch study sessions with pause/resume/finish
- Pomodoro focus/break mode
- Timeline using saved study sessions
- Calendar-based planner and to-do list
- Statistics derived from the signed-in user's real records
- Green UI, responsive navigation, and empty states
- No generated sample students, sessions, group members, ranking, or statistics

## Stack
Next.js 15, React 19, TypeScript, Supabase JS, PostgreSQL.

## Windows setup
1. Install Node.js 20.9+.
2. Clone this repository.
3. Copy `.env.example` to `.env.local`.
4. Keep the supplied Supabase URL and set `NEXT_PUBLIC_SUPABASE_ANON_KEY` to the project's publishable key. Do not use a service-role key in browser code.
5. Run `npm install`, then `npm run dev`.
6. Open http://localhost:3000.

## Database
The project expects the existing Study Together Supabase project and its tables: `profiles`, `subjects`, `study_sessions`, `study_goals`, `study_groups`, `group_members`, and `friendships`. Review column names and RLS policies against your live project before applying any schema changes. Do not run migrations blindly over a database that already contains similarly named tables.

## Not yet implemented
Full group creation/join flows, live room presence, chat, friend requests, realtime leaderboard aggregation, notifications, platform-level app blocking, Wear OS/Apple Watch integrations, and planner sleep blocks/profile decorations remain future work. On web, OS-level app blocking and wearable support need native integrations and platform permissions. These areas are intentionally not filled with fabricated data.

YPT public product feature references:
- https://play.google.com/store/apps/details?id=com.pallo.passiontimerscoped
- https://apps.apple.com/in/app/ypt-study-timer-tracker/id1441909643

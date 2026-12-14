import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'Study Together', description: 'Your study time. Your people. Your progress.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
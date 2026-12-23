import type { Metadata, Viewport } from 'next';
import PwaRegister from '@/components/pwa-register';
import './globals.css';
export const metadata: Metadata = { title: { default: 'Study Together', template: '%s · Study Together' }, description: 'A calmer way to study, track progress and learn together.', applicationName: 'Study Together', manifest: '/manifest.webmanifest', appleWebApp: { capable: true, statusBarStyle: 'default', title: 'Study Together' }, icons: { icon: '/icon.svg', apple: '/icon.svg' } };
export const viewport: Viewport = { width: 'device-width', initialScale: 1, maximumScale: 1, userScalable: false, themeColor: '#8d7ac7', viewportFit: 'cover' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}<PwaRegister/></body></html>; }

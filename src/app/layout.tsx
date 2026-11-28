import type { Metadata, Viewport } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "LittleSteps — Baby care, together", description: "A gentle home for your baby's growth, care, and little moments.", manifest: "/manifest.webmanifest", icons: { icon: [{ url: "/icon.svg", type: "image/svg+xml" }], shortcut: ["/icon.svg"], apple: [{ url: "/icon.svg", type: "image/svg+xml" }] }, appleWebApp: { capable: true, title: "LittleSteps", statusBarStyle: "default" } };
export const viewport: Viewport = { themeColor: "#fbf8f5", width: "device-width", initialScale: 1 };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body>{children}</body></html>; }

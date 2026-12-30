import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "قُرْب | لوحة التاجر",
  description: "إدارة المتجر والطلبات في قُرْب",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="ar" dir="rtl"><body>{children}</body></html>;
}

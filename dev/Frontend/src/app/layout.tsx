import type { Metadata, Viewport } from "next";
import { Red_Hat_Display, Red_Hat_Text } from "next/font/google";
import { connection } from "next/server";
import "./globals.css";
import { cn } from "@/lib/utils";
import { BRAND_COLOR } from "@/lib/brand";
import { Toaster } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { KeyboardInset } from "@/components/layout/keyboard-inset";
import { ScrollHint } from "@/components/layout/scroll-hint";
import { TouchRipple } from "@/components/layout/touch-ripple";
import { BusyGuard } from "@/components/shared/busy";
import { NavigationProvider } from "@/components/shared/navigation";
import { ServiceWorkerRegistration } from "@/components/pwa/service-worker-registration";

const redHatText = Red_Hat_Text({ subsets: ["latin"], variable: "--font-red-hat-text" });
const redHatDisplay = Red_Hat_Display({ subsets: ["latin"], variable: "--font-red-hat-display" });

export const metadata: Metadata = {
  title: {
    template: "%s · Buslogix",
    default: "Buslogix",
  },
  description: "Gestión de transporte escolar: estudiantes, flota, cobros y pagos.",
  applicationName: "Buslogix",
  appleWebApp: {
    capable: true,
    title: "Buslogix",
    statusBarStyle: "black",
  },
  formatDetection: { telephone: false },
};

export const viewport: Viewport = {
  themeColor: BRAND_COLOR,
  colorScheme: "light",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export default async function RootLayout({ children }: LayoutProps<"/">) {
  // Render every route per request so the CSP nonce set in proxy.ts is applied
  // to all scripts (prerendered pages cannot carry a per-request nonce).
  await connection();

  return (
    <html lang="es" className={cn("h-full antialiased font-sans", redHatText.variable, redHatDisplay.variable)}>
      <body className="min-h-full flex flex-col">
        <NavigationProvider>
          <TooltipProvider>{children}</TooltipProvider>
        </NavigationProvider>
        <BusyGuard />
        <Toaster position="top-center" richColors />
        <KeyboardInset />
        <TouchRipple />
        <ScrollHint />
        <ServiceWorkerRegistration />
      </body>
    </html>
  );
}

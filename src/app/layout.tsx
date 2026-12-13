import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Arena Quadras | Gestão da arena",
  description: "Agenda semanal, quadras e reservas para a sua arena de areia.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}

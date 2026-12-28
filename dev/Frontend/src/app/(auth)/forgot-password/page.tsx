import type { Metadata } from "next";
import { AuthCard } from "@/features/auth/components/auth-card";
import { ForgotPasswordForm } from "@/features/auth/components/forgot-password-form";

export const metadata: Metadata = { title: "Restablecer contraseña" };

export default function ForgotPasswordPage() {
  return (
    <AuthCard title="Restablecer contraseña">
      <ForgotPasswordForm />
    </AuthCard>
  );
}

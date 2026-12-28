"use client";

import { useState } from "react";
import { PasswordField } from "@/components/forms/fields";
import { FormDialog } from "@/components/forms/form-dialog";
import { useActionForm } from "@/components/forms/use-action-form";
import { Button } from "@/components/ui/button";
import { LIMITS } from "@/lib/db-limits";
import { changePassword } from "../actions";
import { changePasswordSchema, type ChangePasswordFormValues } from "../schema";

/** Changes the user's own password in a dialog, apart from the personal data form. */
export function ChangePasswordButton({ className }: { className?: string }) {
  const [open, setOpen] = useState(false);
  const { form, control, pending, onSubmit } = useActionForm<ChangePasswordFormValues>({
    schema: changePasswordSchema,
    defaultValues: { password: "", confirmation: "" },
    submit: changePassword,
    successMessage: "Tu contraseña se actualizó.",
    onSuccess: () => handleOpenChange(false),
  });

  // The typed password is never kept after closing.
  function handleOpenChange(next: boolean) {
    setOpen(next);
    if (!next) form.reset();
  }

  return (
    <>
      <Button type="button" variant="outline" className={className} onClick={() => setOpen(true)}>
        Cambiar contraseña
      </Button>
      <FormDialog
        open={open}
        onOpenChange={handleOpenChange}
        title="Cambiar contraseña"
        description={`Máximo ${LIMITS.user.password} caracteres.`}
        onSubmit={onSubmit}
        pending={pending}
        submitLabel="Cambiar contraseña"
      >
        <PasswordField control={control} name="password" label="Nueva contraseña" required maxLength={LIMITS.user.password} />
        <PasswordField
          control={control}
          name="confirmation"
          label="Confirmar contraseña"
          required
          maxLength={LIMITS.user.password}
        />
      </FormDialog>
    </>
  );
}

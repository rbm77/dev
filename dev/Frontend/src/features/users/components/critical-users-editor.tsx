"use client";

import { useState } from "react";
import { ShieldCheck, TriangleAlert, X } from "lucide-react";
import { toast } from "sonner";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { useBusyAction } from "@/components/shared/busy";
import { EmptyState } from "@/components/shared/empty-state";
import { EntityCombobox } from "@/components/shared/entity-combobox";
import { RowAction } from "@/components/shared/row-action";
import { SaveBar } from "@/components/shared/save-bar";
import { DEFAULT_SEARCH_BY } from "@/lib/enums";
import { fullName } from "@/lib/format";
import { saveCriticalProcessUsers } from "../actions";
import type { CriticalProcessUser } from "../types";

type Entry = { id: number; label: string };

const sameIds = (a: readonly Entry[], b: readonly Entry[]) =>
  a.length === b.length && a.every((entry) => b.some((other) => other.id === entry.id));

export function CriticalUsersEditor({ initial, readOnly }: { initial: CriticalProcessUser[]; readOnly: boolean }) {
  const [saved, setSaved] = useState<Entry[]>(() =>
    initial.map((user) => ({ id: user.id, label: fullName(user.name, user.lastName) })),
  );
  const [entries, setEntries] = useState<Entry[]>(saved);
  const [saving, startSaving] = useBusyAction();
  const dirty = !sameIds(entries, saved);

  const add = (id: number, label: string) =>
    setEntries((current) => (current.some((entry) => entry.id === id) ? current : [...current, { id, label }]));

  const save = () =>
    startSaving(async () => {
      const result = await saveCriticalProcessUsers(entries.map((entry) => entry.id));
      if (result.ok) {
        setSaved(entries);
        toast.success("Lista de usuarios de proceso crítico actualizada.");
      } else {
        toast.error(result.error);
      }
    });

  return (
    <div className="flex flex-col gap-4">
      <Card>
        <CardHeader>
          <CardTitle>Para qué sirve</CardTitle>
          <CardDescription className="max-w-prose">
            Protege los datos importantes, como pagos, gastos, estudiantes, usuarios y permisos. Para modificarlos o
            eliminarlos hay que estar en esta lista y, además, tener un rol con permiso de escritura en esa sección.
          </CardDescription>
        </CardHeader>
      </Card>

      {entries.length === 0 && (
        <Alert variant="destructive">
          <TriangleAlert aria-hidden />
          <AlertDescription>
            {saved.length > 0
              ? "Si guardas la lista vacía, nadie podrá modificar ni eliminar registros sensibles."
              : "La lista está vacía: nadie puede modificar ni eliminar registros sensibles."}
          </AlertDescription>
        </Alert>
      )}

      <Card className="gap-4">
        <CardHeader>
          <CardTitle>Usuarios autorizados ({entries.length})</CardTitle>
        </CardHeader>
        <CardContent className="flex flex-col gap-4">
          {!readOnly && (
            <EntityCombobox
              endpoint="/api/lookups/users"
              label="Agregar usuario"
              value=""
              placeholder="Agregar usuario…"
              defaultSearchBy={DEFAULT_SEARCH_BY.users}
              onSelect={(item) => item && add(Number(item.value), item.label)}
            />
          )}

          {entries.length === 0 ? (
            <EmptyState icon={ShieldCheck} title="No hay usuarios autorizados" className="py-8" />
          ) : (
            <ul className="divide-y rounded-lg border bg-card">
              {entries.map((entry) => (
                <li key={entry.id} className="flex items-center justify-between gap-3 py-1 pr-1 pl-3">
                  <span className="min-w-0 py-2 font-medium break-words">{entry.label}</span>
                  {!readOnly && (
                    <RowAction
                      icon={X}
                      label={`Quitar a ${entry.label}`}
                      destructive
                      onClick={() => setEntries((current) => current.filter((item) => item.id !== entry.id))}
                    />
                  )}
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>

      {!readOnly && (
        <SaveBar
          submitLabel="Guardar lista"
          busy={saving}
          dirty={dirty}
          onSave={save}
          onDiscard={() => setEntries(saved)}
        />
      )}
    </div>
  );
}

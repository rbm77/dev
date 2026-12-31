"use client";

import { useMemo, useState } from "react";
import { toast } from "sonner";
import { useBusyAction } from "@/components/shared/busy";
import { SaveBar } from "@/components/shared/save-bar";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import type { RolePermission } from "@/features/catalogs/types";
import { availableModes, RESOURCE_LABELS, type PermissionMode } from "@/lib/permissions";
import { cn } from "@/lib/utils";
import { saveRolePermissions } from "../actions";
import { groupByArea, toResource } from "../permission-areas";

type Level = "NONE" | PermissionMode;

const LEVEL_LABELS: Record<Level, string> = { NONE: "Sin acceso", READ: "Lectura", WRITE: "Escritura" };
const LEVEL_HELP: Record<Level, string> = {
  NONE: "No ve la sección.",
  READ: "Solo consulta.",
  WRITE: "Consulta y modifica.",
};

function initialLevels(permissions: readonly RolePermission[]): Record<number, Level> {
  return Object.fromEntries(
    permissions.map((permission) => [
      permission.resourceId,
      permission.isAssigned ? (permission.isEditable ? "WRITE" : "READ") : "NONE",
    ]),
  );
}

type PermissionsEditorProps = {
  roleId: number;
  permissions: RolePermission[];
  readOnly: boolean;
};

export function PermissionsEditor({ roleId, permissions, readOnly }: PermissionsEditorProps) {
  const [saved, setSaved] = useState(() => initialLevels(permissions));
  const [levels, setLevels] = useState(saved);
  const [saving, startSaving] = useBusyAction();

  const areas = useMemo(() => groupByArea(permissions), [permissions]);
  const dirty = useMemo(() => permissions.some((p) => levels[p.resourceId] !== saved[p.resourceId]), [permissions, levels, saved]);

  const save = () => {
    const payload = permissions
      .filter((permission) => levels[permission.resourceId] !== "NONE")
      .map((permission) => ({ resourceId: permission.resourceId, isEditable: levels[permission.resourceId] === "WRITE" }));

    startSaving(async () => {
      const result = await saveRolePermissions(roleId, payload);
      if (result.ok) {
        setSaved(levels);
        toast.success("Permisos guardados. Se aplican cuando los usuarios vuelvan a iniciar sesión.");
      } else {
        toast.error(result.error);
      }
    });
  };

  return (
    <div className="flex flex-col gap-5">
      <div className="flex flex-col gap-2 text-sm text-muted-foreground">
        <dl className="flex flex-col gap-1 md:flex-row md:flex-wrap md:gap-x-8">
          {(["NONE", "READ", "WRITE"] as const).map((level) => (
            <div key={level} className="flex gap-2">
              <dt className="w-20 shrink-0 font-medium text-foreground md:w-auto">{LEVEL_LABELS[level]}</dt>
              <dd>{LEVEL_HELP[level]}</dd>
            </div>
          ))}
        </dl>
        <p className="text-pretty">Los cambios se aplican cuando los usuarios de este rol vuelven a iniciar sesión.</p>
      </div>

      {areas.map((area) => {
        const granted = area.permissions.filter((permission) => levels[permission.resourceId] !== "NONE").length;
        return (
          <section key={area.id} aria-labelledby={`area-${area.id}`}>
            <div className="mb-2 flex items-baseline justify-between gap-3">
              <h2 id={`area-${area.id}`} className="text-lg font-semibold">
                {area.label}
              </h2>
              <p className="text-sm text-muted-foreground tabular-nums">
                {granted} de {area.permissions.length} con acceso
              </p>
            </div>
            <ul className="divide-y rounded-xl border bg-card">
              {area.permissions.map((permission) => {
                const resource = toResource(permission.description);
                const label = resource ? RESOURCE_LABELS[resource] : (permission.description ?? `Recurso ${permission.resourceId}`);
                const options: Level[] = ["NONE", ...(resource ? availableModes(resource) : (["READ", "WRITE"] as const))];
                const labelId = `resource-${permission.resourceId}`;

                return (
                  <li
                    key={permission.resourceId}
                    className="flex items-center justify-between gap-3 px-4 py-2"
                  >
                    <span id={labelId} className="min-w-0 font-medium break-words">
                      {label}
                    </span>
                    <Select
                      value={levels[permission.resourceId]}
                      onValueChange={(value) =>
                        setLevels((current) => ({ ...current, [permission.resourceId]: value as Level }))
                      }
                      disabled={readOnly}
                    >
                      <SelectTrigger
                        aria-labelledby={labelId}
                        className={cn("w-36 shrink-0", levels[permission.resourceId] === "NONE" && "text-muted-foreground")}
                      >
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        {options.map((level) => (
                          <SelectItem key={level} value={level}>
                            {LEVEL_LABELS[level]}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </li>
                );
              })}
            </ul>
          </section>
        );
      })}

      {!readOnly && (
        <SaveBar
          submitLabel="Guardar permisos"
          busy={saving}
          dirty={dirty}
          onSave={save}
          onDiscard={() => setLevels(saved)}
        />
      )}
    </div>
  );
}

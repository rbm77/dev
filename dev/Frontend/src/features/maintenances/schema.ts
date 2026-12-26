import * as z from "zod";
import { LIMITS } from "@/lib/db-limits";
import { MAINTENANCE_TYPES } from "@/lib/enums";
import { entityId, enumValue, isoDate, optionalText } from "@/lib/validation";

/** POST /maintenances, PUT /maintenances/{id}. */
export const maintenanceSchema = z.object({
  vehicleId: entityId(),
  type: enumValue(MAINTENANCE_TYPES.length),
  scheduledDate: isoDate(),
  description: optionalText(LIMITS.maintenance.description),
});

/**
 * PUT /maintenances/{id} for records completed before the scheduled date was preserved:
 * a null scheduledDate tells the backend to leave that date alone.
 */
export const unscheduledMaintenanceSchema = maintenanceSchema.extend({
  scheduledDate: z.literal("").transform(() => null),
});

export type MaintenanceFormValues = z.input<typeof maintenanceSchema>;

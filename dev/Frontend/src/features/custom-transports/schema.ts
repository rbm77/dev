import * as z from "zod";
import { LIMITS } from "@/lib/db-limits";
import { entityId, isoDate, money, optionalText } from "@/lib/validation";

/** POST /custom-transports, PUT /custom-transports/{id}. */
export const customTransportSchema = z.object({
  scheduledDate: isoDate(),
  vehicleId: entityId(),
  driverId: entityId(),
  amount: money(),
  description: optionalText(LIMITS.customTransport.description),
});

/**
 * PUT /custom-transports/{id} for records completed before the scheduled date was preserved:
 * a null scheduledDate tells the backend to leave that date alone.
 */
export const unscheduledCustomTransportSchema = customTransportSchema.extend({
  scheduledDate: z.literal("").transform(() => null),
});

export type CustomTransportFormValues = z.input<typeof customTransportSchema>;

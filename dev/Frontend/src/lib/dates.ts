// The API exchanges every date as "yyyy-MM-dd" (DateOnlyJsonConverter), except the
// few with time, sent as "yyyy-MM-ddTHH:mm:ss" (DateTimeJsonConverter).
// Dates are handled as plain strings so no time zone can shift the day.

const TIME_ZONE = "America/Costa_Rica";
const ISO_DATE = /^(\d{4})-(\d{2})-(\d{2})$/;
const ISO_DATE_TIME = /^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}):\d{2}$/;

/** Today in Costa Rica as "yyyy-MM-dd", independent of the server time zone. */
export function todayIso(): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
}

/** True for a real calendar date in "yyyy-MM-dd" format. */
export function isIsoDate(value: string): boolean {
  const match = ISO_DATE.exec(value);
  if (!match) {
    return false;
  }
  const [, year, month, day] = match.map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  return date.getUTCFullYear() === year && date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
}

const weekdayFormatter = new Intl.DateTimeFormat("es-CR", { weekday: "long", timeZone: "UTC" });

/** Weekday of a "yyyy-MM-dd" date, e.g. "Lunes". */
export function formatWeekday(value: string): string {
  if (!isIsoDate(value)) {
    return "";
  }
  const weekday = weekdayFormatter.format(new Date(`${value}T00:00:00Z`));
  return weekday.charAt(0).toUpperCase() + weekday.slice(1);
}

/** Days in a range, counting both ends, e.g. "1 día" or "12 días". Returns "—" when a date is missing. */
export function formatDuration(start: string | null | undefined, end: string | null | undefined): string {
  if (!start || !end) {
    return "—";
  }
  const days = Math.round((Date.parse(`${end}T00:00:00Z`) - Date.parse(`${start}T00:00:00Z`)) / 86_400_000) + 1;
  return days === 1 ? "1 día" : `${days} días`;
}

/** "yyyy-MM-dd" → "dd/mm/aaaa". Returns "—" when there is no date. */
export function formatDate(value: string | null | undefined): string {
  if (!value) {
    return "—";
  }
  const match = ISO_DATE.exec(value);
  return match ? `${match[3]}/${match[2]}/${match[1]}` : "—";
}

/** "yyyy-MM-ddTHH:mm:ss" → "dd/mm/aaaa HH:mm". Returns "—" when there is no date. */
export function formatDateTime(value: string | null | undefined): string {
  const match = ISO_DATE_TIME.exec(value ?? "");
  return match ? `${formatDate(match[1])} ${match[2]}` : "—";
}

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

const dayAndMonthFormatter = new Intl.DateTimeFormat("es-CR", { day: "numeric", month: "long", timeZone: "UTC" });
const monthFormatter = new Intl.DateTimeFormat("es-CR", { month: "long", timeZone: "UTC" });

/** "yyyy-MM-dd" → "30 de diciembre". */
export function formatDayAndMonth(value: string): string {
  return isIsoDate(value) ? dayAndMonthFormatter.format(new Date(`${value}T00:00:00Z`)) : "";
}

/** Month of a "yyyy-MM-dd" date, e.g. "Diciembre". */
export function formatMonth(value: string): string {
  if (!isIsoDate(value)) {
    return "";
  }
  const month = monthFormatter.format(new Date(`${value}T00:00:00Z`));
  return month.charAt(0).toUpperCase() + month.slice(1);
}

/** "yyyy-MM-dd" → "Miércoles 30 de diciembre". */
export function formatLongDate(value: string): string {
  return isIsoDate(value) ? `${formatWeekday(value)} ${formatDayAndMonth(value)}` : "";
}

export type DayPart = "morning" | "afternoon" | "night";

/** Part of the day in Costa Rica now: morning until 12, afternoon until 18, and night. */
export function dayPart(): DayPart {
  const hour = Number(new Intl.DateTimeFormat("en-GB", { timeZone: TIME_ZONE, hour: "2-digit" }).format(new Date()));
  if (hour < 12) {
    return "morning";
  }
  return hour < 18 ? "afternoon" : "night";
}

const GREETINGS: Record<DayPart, string> = {
  morning: "Buenos días",
  afternoon: "Buenas tardes",
  night: "Buenas noches",
};

/** Greeting for the current time in Costa Rica. */
export function greeting(): string {
  return GREETINGS[dayPart()];
}

/** Days from one "yyyy-MM-dd" date to another; negative when the second one is earlier. */
export function daysBetween(from: string, to: string): number {
  return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);
}

/** Days in a range, counting both ends, e.g. "1 día" or "12 días". Returns "—" when a date is missing. */
export function formatDuration(start: string | null | undefined, end: string | null | undefined): string {
  if (!start || !end) {
    return "—";
  }
  const days = daysBetween(start, end) + 1;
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

function toIso(date: Date): string {
  return date.toISOString().slice(0, 10);
}

/** Adds days to a "yyyy-MM-dd" date. */
export function addDays(value: string, days: number): string {
  const date = new Date(`${value}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + days);
  return toIso(date);
}

/** Adds months to a "yyyy-MM-dd" date, keeping the day when the month has it (31 Jan + 1 → 28 Feb). */
export function addMonths(value: string, months: number): string {
  const date = new Date(`${value.slice(0, 7)}-01T00:00:00Z`);
  date.setUTCMonth(date.getUTCMonth() + months + 1, 0);
  date.setUTCDate(Math.min(Number(value.slice(8)), date.getUTCDate()));
  return toIso(date);
}

/** Text typed as a date ("5/1/2026", "05-01-2026") → "yyyy-MM-dd", or null when it is not a real date. */
export function parseTypedDate(text: string): string | null {
  const match = /^\s*(\d{1,2})\D(\d{1,2})\D(\d{4})\s*$/.exec(text);
  const iso = match ? `${match[3]}-${match[2].padStart(2, "0")}-${match[1].padStart(2, "0")}` : text.trim();
  return isIsoDate(iso) ? iso : null;
}

/** Adds the slashes while a date is typed: "05012026" → "05/01/2026". */
export function maskTypedDate(text: string): string {
  const digits = text
    .replace(/^(\d)\D/, "0$1/")
    .replace(/^(\d{2}\D?)(\d)\D/, "$10$2/")
    .replace(/\D/g, "")
    .slice(0, 8);
  return [digits.slice(0, 2), digits.slice(2, 4), digits.slice(4)].filter(Boolean).join("/");
}

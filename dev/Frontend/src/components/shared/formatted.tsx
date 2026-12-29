import { formatDate, formatDateTime } from "@/lib/dates";
import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";

/** Amount in colones with aligned digits. */
export function Money({ value, className }: { value: number | null | undefined; className?: string }) {
  const text = formatMoney(value);
  const hasSymbol = text.startsWith("₡");
  return (
    <span className={cn("tabular-nums whitespace-nowrap", className)}>
      {/* The strokes of the symbol run together in bold. */}
      {hasSymbol && <span className="font-normal">₡</span>}
      {hasSymbol ? text.slice(1) : text}
    </span>
  );
}

/** "yyyy-MM-dd" rendered as dd/mm/aaaa. */
export function DateText({ value, className }: { value: string | null | undefined; className?: string }) {
  if (!value) {
    return <span className={className}>—</span>;
  }
  return (
    <time dateTime={value} className={cn("tabular-nums whitespace-nowrap", className)}>
      {formatDate(value)}
    </time>
  );
}

/** "yyyy-MM-ddTHH:mm:ss" rendered as dd/mm/aaaa HH:mm. */
export function DateTimeText({ value, className }: { value: string | null | undefined; className?: string }) {
  if (!value) {
    return <span className={className}>—</span>;
  }
  return (
    <time dateTime={value} className={cn("tabular-nums whitespace-nowrap", className)}>
      {formatDateTime(value)}
    </time>
  );
}

/** Date range read as one value: "dd/mm/aaaa al dd/mm/aaaa", or a single date when both ends match. */
export function DateRangeText({ start, end }: { start: string | null | undefined; end: string | null | undefined }) {
  if (start === end) {
    return <DateText value={start} />;
  }
  return (
    <span>
      <DateText value={start} /> al <DateText value={end} />
    </span>
  );
}

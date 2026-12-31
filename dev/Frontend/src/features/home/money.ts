const wholeFormatter = new Intl.NumberFormat("es-CR", { maximumFractionDigits: 0 });

/** Amount in colones without decimals, for the totals of the home page, e.g. ₡1 250. */
export function formatWholeMoney(value: number): string {
  return `₡${wholeFormatter.format(value)}`;
}

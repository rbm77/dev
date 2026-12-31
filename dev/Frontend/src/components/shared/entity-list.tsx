import Link from "@/components/shared/link";
import { Table, TableBody, TableCaption, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { cn } from "@/lib/utils";
import { ListResults } from "./list-results";

export type Column<T> = {
  key: string;
  header: string;
  cell: (row: T) => React.ReactNode;
  /** Extra classes for the table cell and header (e.g. "text-right"). */
  className?: string;
  /** Title of the row and link to the detail page. Exactly one column should set it. */
  primary?: boolean;
  /**
   * Place in the compact phone row: "aside" sits to the right of the title (status, amount) and
   * "plain" goes below without its header, for values that explain themselves. "footer" shares the
   * last line with the text buttons. By default the value goes below as "Header: value".
   */
  mobile?: "aside" | "plain" | "footer";
  /** Hide the field on phones (it still shows in the table). */
  hideOnMobile?: boolean;
};

type EntityListProps<T> = {
  rows: readonly T[];
  columns: readonly Column<T>[];
  rowKey: (row: T) => string | number;
  /** Detail page of the row. The whole row links to it. */
  rowHref?: (row: T) => string;
  /** Row actions (buttons, menus). Rendered above the row link so they stay clickable. */
  rowActions?: (row: T) => React.ReactNode;
  /** On phones, show the actions next to the title ("inline", icon buttons) or below the row ("footer", text buttons). */
  mobileActions?: "inline" | "footer";
  /** Accessible description of the table. */
  caption: string;
  /** Rendered instead of the list when there are no rows. */
  empty: React.ReactNode;
};

/** Responsive list: a table on md+ screens and compact tappable rows on phones. */
export function EntityList<T>({
  rows,
  columns,
  rowKey,
  rowHref,
  rowActions,
  mobileActions = "inline",
  caption,
  empty,
}: EntityListProps<T>) {
  if (rows.length === 0) {
    return <ListResults>{empty}</ListResults>;
  }

  // Text buttons need room: tablets and small laptops keep the compact rows so the actions stay in view.
  const textActions = rowActions !== undefined && mobileActions === "footer";
  const primary = columns.find((column) => column.primary) ?? columns[0];
  const secondary = columns.filter((column) => column !== primary && !column.hideOnMobile);
  const asides = secondary.filter((column) => column.mobile === "aside");
  const footers = secondary.filter((column) => column.mobile === "footer");
  const hasFooter = footers.length > 0 || textActions;
  // Values that explain themselves go first, then the ones with their header.
  const details = [
    ...secondary.filter((column) => column.mobile === "plain"),
    ...secondary.filter((column) => column.mobile === undefined),
  ];

  return (
    <ListResults
      rows={rows.length}
      details={details.length > 0}
      actions={rowActions && !textActions ? 2 : 0}
      footer={textActions}
    >
      {/* From xl up the table always fits, so it does not scroll sideways and its header can stick below the top bar. */}
      <div className={cn(
          "hidden rounded-xl border bg-card max-xl:overflow-hidden xl:*:data-[slot=table-container]:overflow-visible",
          textActions ? "xl:block" : "md:block",
        )}
      >
        <Table>
          <TableCaption className="sr-only">{caption}</TableCaption>
          <TableHeader className="[&_tr]:border-0">
            <TableRow>
              {columns.map((column) => (
                <TableHead key={column.key} className={cn(headClass, column.className)}>
                  {column.header}
                </TableHead>
              ))}
              {rowActions && (
                <TableHead className={cn(headClass, "w-0")}>
                  <span className="sr-only">Acciones</span>
                </TableHead>
              )}
            </TableRow>
          </TableHeader>
          <TableBody>
            {rows.map((row) => (
              <TableRow key={rowKey(row)} className="group/row relative hover:bg-transparent has-aria-expanded:bg-transparent">
                {columns.map((column) => (
                  <TableCell key={column.key} className={cn(cellClass, "xl:whitespace-normal", column === primary && "xl:min-w-40", column.className)}>
                    {column === primary ? (
                      <span className="font-medium">
                        {rowHref ? (
                          // The ::after overlay makes the whole row clickable.
                          <Link href={rowHref(row)} data-ripple="row" className={cn(rowLinkClass, "group-last/row:after:rounded-b-[calc(var(--radius-xl)-1px)]")}>
                            {column.cell(row)}
                          </Link>
                        ) : (
                          column.cell(row)
                        )}
                      </span>
                    ) : (
                      column.cell(row)
                    )}
                  </TableCell>
                ))}
                {rowActions && (
                  <TableCell className={cn(cellClass, "py-1 text-right")}>
                    {/* The row is already bg-muted under the cursor, so its buttons use a slightly darker gray. */}
                    <div className={cn("relative z-1 flex justify-end [--muted:var(--row-button-hover)]", textActions ? "gap-1.5" : "gap-1")}>{rowActions(row)}</div>
                  </TableCell>
                )}
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>

      <ul
        className={cn("divide-y rounded-xl border bg-card tabular-nums", textActions ? "xl:hidden" : "md:hidden")}
        aria-label={caption}
      >
        {rows.map((row) => (
          <li key={rowKey(row)} className="relative px-4 py-3 first:rounded-t-[calc(var(--radius-xl)-1px)] last:rounded-b-[calc(var(--radius-xl)-1px)]">
            <div className="flex min-h-7 items-start justify-between gap-3">
              <div className="min-w-0 flex-1 font-medium break-words">
                {rowHref ? (
                  <Link href={rowHref(row)} data-ripple="row" className={rowLinkClass}>
                    {primary.cell(row)}
                  </Link>
                ) : (
                  primary.cell(row)
                )}
              </div>
              {asides.map((column) => (
                <div key={column.key} className="shrink-0">
                  <span className="sr-only">{column.header}: </span>
                  {column.cell(row)}
                </div>
              ))}
              {rowActions && mobileActions === "inline" && (
                <div className="relative z-1 -my-2 -mr-2 flex shrink-0">{rowActions(row)}</div>
              )}
            </div>
            {details.length > 0 && (
              <div className="mt-0.5 flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-muted-foreground">
                {details.map((column) => (
                  <MobileDetail key={column.key} column={column} row={row} />
                ))}
              </div>
            )}
            {hasFooter && (
              <div className="mt-2 flex items-center justify-between gap-3">
                {footers.map((column) => (
                  <div key={column.key} className="shrink-0">
                    <span className="sr-only">{column.header}: </span>
                    {column.cell(row)}
                  </div>
                ))}
                {textActions && <div className="relative z-1 ml-auto flex gap-2">{rowActions(row)}</div>}
              </div>
            )}
          </li>
        ))}
      </ul>
    </ListResults>
  );
}

// The line is a shadow so it stays with the header when it sticks. The gradient below sets it apart from the rows.
const headClass =
  "relative z-1 bg-card font-semibold text-foreground shadow-[inset_0_-1px_0_var(--table-header-border)] after:pointer-events-none after:absolute after:inset-x-0 after:top-full after:h-1 after:bg-linear-to-b after:from-foreground/4 after:to-transparent first:rounded-tl-xl last:rounded-tr-xl xl:sticky xl:top-16 xl:z-10";
// The hover color goes on the cells, not on the row, so the last row can follow the rounded corners of the table.
const cellClass =
  "transition-colors group-hover/row:bg-muted group-has-aria-expanded/row:bg-muted group-last/row:first:rounded-bl-[calc(var(--radius-xl)-1px)] group-last/row:last:rounded-br-[calc(var(--radius-xl)-1px)]";
const rowLinkClass =
  "after:absolute after:inset-0 focus-visible:outline-none focus-visible:after:outline-2 focus-visible:after:-outline-offset-2 focus-visible:after:outline-ring";

function MobileDetail<T>({ column, row }: { column: Column<T>; row: T }) {
  const value = column.cell(row);
  // An empty value ("—") says nothing in the compact row.
  if (value === "—") {
    return null;
  }
  return (
    <span className="max-w-full min-w-0 break-words">
      <span className={cn(column.mobile === "plain" && "sr-only")}>{column.header}: </span>
      {value}
    </span>
  );
}

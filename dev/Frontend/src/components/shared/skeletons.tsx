import { Card, CardContent } from "@/components/ui/card";
import { cn } from "@/lib/utils";
import { ActionBar } from "./action-bar";
import { PageHeader } from "./page-header";

/*
 * Silhouettes shown while a page loads (docs/diseno.md, section 8.1). They go in the loading.tsx
 * of each page. What is already known (title, tabs, way back) is real; the rest has the place and
 * height of the real content, so nothing jumps when it arrives.
 */

export const times = (count: number) => Array.from({ length: Math.max(count, 0) }, (_, index) => index);

/** Piece of a silhouette. The size goes in `className`. */
export function Bone({ className }: { className?: string }) {
  return <span className={cn("block h-3.5 max-w-full rounded-md bg-skeleton", className)} />;
}

/** Piece in the place of a line of text: `className` has the letter size of the real one, `bone` the width. */
export function TextBone({ className, bone }: { className?: string; bone: string }) {
  return (
    <span className={cn("flex h-[1lh] items-center", className)}>
      <Bone className={bone} />
    </span>
  );
}

/** Area with a silhouette: appears after a moment and is crossed by a soft light. */
export function Skeleton({ className, children }: { className?: string; children: React.ReactNode }) {
  return (
    <div className={cn("skeleton", className)}>
      <p role="status" className="sr-only">
        Cargando…
      </p>
      <div aria-hidden>{children}</div>
    </div>
  );
}

// Uneven widths, like real names.
const TITLE_WIDTHS = ["w-40", "w-52", "w-36", "w-48", "w-44"];
const DETAIL_WIDTHS = ["w-48", "w-36", "w-44", "w-32"];
const pick = (widths: readonly string[], index: number) => widths[index % widths.length];

type RowsProps = {
  rows?: number;
  /** Second line of the rows on phones. */
  details?: boolean;
  /** Icon buttons of each row. */
  actions?: number;
  /** Rows with a last line of status and text buttons, which keep this shape up to laptops. */
  footer?: boolean;
};

/** Silhouette of EntityList: rows on phones and a table on larger screens. */
function Rows({ rows = 8, details = true, actions = 0, footer = false }: RowsProps) {
  return (
    <>
      <div className={cn("divide-y rounded-xl border bg-card", footer ? "xl:hidden" : "md:hidden")}>
        {times(rows).map((row) => (
          <div key={row} className="px-4 py-3">
            <div className="flex h-7 items-center justify-between gap-3">
              <Bone className={cn("h-4", pick(TITLE_WIDTHS, row))} />
              {actions > 0 ? <IconBones count={actions} /> : <Bone className="h-5 w-16 shrink-0" />}
            </div>
            {details && (
              <div className="mt-0.5 flex h-5 items-center">
                <Bone className={pick(DETAIL_WIDTHS, row)} />
              </div>
            )}
            {footer && (
              <div className="mt-2 flex items-center justify-between gap-3">
                <Bone className="h-6 w-20" />
                <div className="flex gap-2">
                  <Bone className="h-10 w-20 md:h-9" />
                  <Bone className="h-10 w-20 md:h-9" />
                </div>
              </div>
            )}
          </div>
        ))}
      </div>
      <div className={cn("hidden divide-y rounded-xl border bg-card", footer ? "xl:block" : "md:block")}>
        {times(rows + 1).map((row) => (
          // The first one is the header.
          <div key={row} className={cn("flex items-center gap-6 px-4", row === 0 ? "h-11" : "h-12")}>
            {["w-44", "w-32", "w-28", "w-20"].map((width, column) => (
              <span key={column} className={column === 0 ? "flex-[1.5]" : "flex-1"}>
                <Bone className={row === 0 ? "w-24" : width} />
              </span>
            ))}
            {actions > 0 && row > 0 && <IconBones count={actions} />}
          </div>
        ))}
      </div>
    </>
  );
}

function IconBones({ count }: { count: number }) {
  return (
    <span className="flex shrink-0 gap-4 pr-1">
      {times(count).map((icon) => (
        <Bone key={icon} className="size-5" />
      ))}
    </span>
  );
}

type FiltersProps = {
  /** Search box; "by" adds the selector of the column to search in. */
  search?: "text" | "by";
  /** Filters besides the search. */
  filters?: number;
};

/** Silhouette of FilterBar: on phones the filters are behind a button. */
function Filters({ search, filters = 0 }: FiltersProps) {
  if (!search && filters === 0) return null;
  const control = "h-11 md:h-10";
  return (
    <div className="mb-4 flex flex-col gap-3 md:flex-row md:flex-wrap md:items-end">
      <div className={cn("gap-2 md:contents", search === "by" ? "grid grid-cols-[1fr_auto]" : "flex")}>
        {search && <Bone className={cn(control, "md:w-64", search === "by" ? "col-span-2" : "flex-1 md:flex-none")} />}
        {search === "by" && <Bone className={cn(control, "md:w-36")} />}
        {filters > 0 && <Bone className={cn(control, "w-27 md:hidden")} />}
      </div>
      {times(filters).map((filter) => (
        <div key={filter} className="hidden w-40 md:block">
          <TextBone className="mb-2 text-sm" bone="w-16" />
          <Bone className={control} />
        </div>
      ))}
    </div>
  );
}

type ListContentProps = RowsProps & FiltersProps;

/** Filters and rows, for the content of a tab. */
export function ListContentSkeleton({ search, filters, ...rows }: ListContentProps) {
  return (
    <Skeleton>
      <Filters search={search} filters={filters} />
      <Rows {...rows} />
    </Skeleton>
  );
}

type ListSkeletonProps = ListContentProps & {
  title: string;
  description?: string;
  /** Button of the header that also shows on phones. */
  headerButton?: boolean;
  /** Create button: on phones it floats over the page. */
  createButton?: boolean;
  /** Real tabs of the page. */
  tabs?: React.ReactNode;
};

/** List page. */
export function ListSkeleton({ title, description, headerButton = false, createButton = false, tabs, ...content }: ListSkeletonProps) {
  return (
    <>
      <PageHeader
        title={title}
        description={description}
        actions={
          (headerButton || createButton) && (
            <div aria-hidden className="skeleton">
              <div className="flex gap-2">
                {headerButton && <Bone className="h-11 w-33 md:h-10" />}
                {createButton && <Bone className="hidden h-11 w-40 sm:block md:h-10" />}
              </div>
            </div>
          )
        }
      />
      {tabs}
      <ListContentSkeleton {...content} />
    </>
  );
}

/**
 * Field of a form: in half of the card, or in all its width ("wide", a "text" of several lines or a
 * "switch"). A "hint" has a line of help below.
 */
type FieldShape = "half" | "wide" | "text" | "switch" | "hint";

/** Fields of a card, or how many when all take half of it, and the lines of its description on phones. */
type Section = number | { fields: number | readonly FieldShape[]; description?: number };

function FieldBones({ shape, bone }: { shape: FieldShape; bone: string }) {
  const wide = shape !== "half" && shape !== "hint";
  if (shape === "switch") return <Bone className="h-23 md:col-span-2 md:h-17.5" />;
  return (
    <div className={cn(wide && "md:col-span-2")}>
      <TextBone className="mb-2 text-sm leading-snug" bone={bone} />
      <Bone className={shape === "text" ? "h-26" : "h-11 md:h-10"} />
      {shape === "hint" && <TextBone className="mt-2 text-sm" bone="w-48" />}
    </div>
  );
}

/** Cards of a form. */
function FormCards({ sections }: { sections: readonly Section[] }) {
  return (
    <div className="flex flex-col gap-6">
      {sections.map((section, index) => {
        const { fields, description = 0 } = typeof section === "number" ? { fields: section } : section;
        const shapes = typeof fields === "number" ? times(fields).map((): FieldShape => "half") : fields;
        return (
          <Card key={index} className="gap-4">
            <CardContent>
              <div>
                <TextBone className="text-lg leading-snug" bone="h-5 w-36" />
                {times(description).map((line) => (
                  <TextBone
                    key={line}
                    className={cn("text-sm", line === 0 ? "mt-1" : "sm:hidden")}
                    bone={line === 0 ? "w-72" : "w-40"}
                  />
                ))}
              </div>
            </CardContent>
            <CardContent className="grid gap-5 md:grid-cols-2">
              {shapes.map((shape, field) => (
                <FieldBones key={field} shape={shape} bone={field % 2 === 0 ? "w-20" : "w-28"} />
              ))}
            </CardContent>
          </Card>
        );
      })}
    </div>
  );
}

/** Place of the save bar, which is fixed on phones. */
function SaveBarBones() {
  return (
    <ActionBar className="lg:static lg:mt-6 lg:border-0 lg:bg-transparent lg:py-0">
      <Bone className="h-11 flex-1 sm:w-40 sm:flex-none md:h-10" />
    </ActionBar>
  );
}

type FormSkeletonProps = {
  /** Omit it in the forms inside a detail, which already have their header. */
  title?: string;
  description?: string;
  backHref?: string;
  backLabel?: string;
  sections: readonly Section[];
};

/** Page with a form (new records and settings), or the form of a tab. */
export function FormSkeleton({ title, sections, ...header }: FormSkeletonProps) {
  return (
    <>
      {title && <PageHeader title={title} {...header} />}
      <Skeleton>
        <FormCards sections={sections} />
        <SaveBarBones />
      </Skeleton>
    </>
  );
}

type DetailSkeletonProps = {
  /** Omit it when it is the name of the record. */
  title?: string;
  backHref: string;
  backLabel: string;
  /** The name of the record has a line below. */
  description?: boolean;
  /** Rows that the buttons of the header take on phones, when they do not fit next to the title. */
  headerRows?: number;
  /** Summary card: a main value above the facts, only facts, or none. */
  summary?: "value" | "facts" | "none";
  facts?: number;
  /** Buttons of the summary that open other pages. */
  links?: number;
  tabs?: boolean;
  sections: readonly Section[];
};

/** Detail page: header, summary and form. */
export function DetailSkeleton({
  title,
  backHref,
  backLabel,
  description = false,
  headerRows = 0,
  summary = "value",
  facts = 2,
  links = 0,
  tabs = false,
  sections,
}: DetailSkeletonProps) {
  return (
    <>
      <PageHeader
        title={title ?? <TitleBone />}
        description={
          description && (
            <span className="skeleton block">
              <TextBone bone="w-60" />
            </span>
          )
        }
        actions={
          <div aria-hidden className={cn("skeleton", headerRows > 0 && "w-84 sm:w-64")}>
            <div className="flex flex-col gap-2">
              <Bone className={cn("h-11 md:h-10", headerRows === 0 && "w-28")} />
              {times(headerRows - 1).map((row) => (
                <Bone key={row} className="h-11 sm:hidden" />
              ))}
            </div>
          </div>
        }
        backHref={backHref}
        backLabel={backLabel}
      />
      <Skeleton>
        {summary === "value" && (
          <Card className="mb-6">
            <CardContent className="gap-4 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <TextBone className="text-3xl leading-tight" bone="h-7 w-44" />
                <TextBone className="mt-1" bone="w-52" />
              </div>
              <div className="border-t pt-4 xl:border-0 xl:pt-0">
                <Facts count={facts} />
              </div>
            </CardContent>
          </Card>
        )}
        {summary === "facts" && <FactsCard facts={facts} links={links} />}
        {tabs && <TabsBone />}
        <FormCards sections={sections} />
        <SaveBarBones />
      </Skeleton>
    </>
  );
}

/** Name of a record in its header. */
export function TitleBone() {
  return (
    <span className="skeleton block">
      <span className="sr-only">Cargando…</span>
      <TextBone bone="h-6 w-56" />
    </span>
  );
}

function Facts({ count, badges = false, className }: { count: number; badges?: boolean; className?: string }) {
  return (
    <div className={cn("grid grid-cols-2 gap-x-6 gap-y-3 md:flex md:gap-x-10", className)}>
      {times(count).map((fact) => (
        <div key={fact}>
          <TextBone className="text-sm" bone="w-16" />
          {badges ? <Bone className="mt-0.5 h-6 w-20" /> : <TextBone bone="w-24" />}
        </div>
      ))}
    </div>
  );
}

/** Summary card with only facts and, maybe, buttons to other pages. */
export function FactsCard({ facts, links = 0, badges }: { facts: number; links?: number; badges?: boolean }) {
  return (
    <Card className="mb-5">
      <CardContent className="gap-4 lg:flex-row lg:items-center lg:justify-between">
        {/* Three short facts next to the buttons fit in one row. */}
        <Facts count={facts} badges={badges} className={cn(links > 0 && facts === 3 && "grid-cols-3")} />
        {links > 0 && (
          <div className="flex gap-2 border-t pt-4 lg:border-0 lg:pt-0">
            {times(links).map((link) => (
              <Bone key={link} className="h-11 flex-1 md:h-10 md:w-32 md:flex-none" />
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}

/** Place of the tabs that depend on the permissions of the user. */
export function TabsBone() {
  return <Bone className="mb-5 h-13 w-full rounded-lg sm:w-60 md:h-11" />;
}

/** Results of a search inside a field. */
export function SearchSkeleton() {
  return (
    <Skeleton className="p-1">
      {times(3).map((row) => (
        <div key={row} className="flex h-15 flex-col justify-center gap-2.5 pr-2 pl-8">
          <Bone className={pick(TITLE_WIDTHS, row)} />
          <Bone className="h-3 w-28" />
        </div>
      ))}
    </Skeleton>
  );
}

/** Settings and other pages with their own shape: header and whatever goes below. */
export function PageSkeleton({
  title,
  description,
  children,
  ...header
}: Omit<React.ComponentProps<typeof PageHeader>, "actions"> & { children: React.ReactNode }) {
  return (
    <>
      <PageHeader title={title} description={description} {...header} />
      <Skeleton>{children}</Skeleton>
    </>
  );
}

/** Lines of text outside a card, for PageSkeleton. */
export function TextLines({ count, className }: { count: number; className?: string }) {
  return (
    <div className={className}>
      {times(count).map((line) => (
        <TextBone key={line} className="h-6 text-sm" bone={pick(TITLE_WIDTHS, line)} />
      ))}
    </div>
  );
}

/** Card with a title and some lines, for PageSkeleton. */
export function CardSkeleton({ lines = 2, className }: { lines?: number; className?: string }) {
  return (
    <Card className={className}>
      <CardContent>
        <Bone className="h-5 w-40" />
        {times(lines).map((line) => (
          <Bone key={line} className={line === lines - 1 ? "w-3/5" : "w-full"} />
        ))}
      </CardContent>
    </Card>
  );
}

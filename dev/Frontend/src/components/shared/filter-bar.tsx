"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { usePathname, useSearchParams } from "next/navigation";
import { Search, SlidersHorizontal, X } from "lucide-react";
import { useAppRouter, useNavigationTarget } from "@/components/shared/navigation";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { DatePicker } from "@/components/ui/date-picker";
import { Field, FieldLabel } from "@/components/ui/field";
import { InputGroup, InputGroupAddon, InputGroupButton, InputGroupInput } from "@/components/ui/input-group";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Sheet, SheetContent, SheetDescription, SheetFooter, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { isIsoDate, parseTypedDate } from "@/lib/dates";
import { cn } from "@/lib/utils";

export type FilterOption = { value: string; label: string };

/** Select next to the search text that tells which column to search in. */
type SearchByOption = { name: string; options: readonly FilterOption[]; defaultValue: string };

export type FilterField =
  | { type: "search"; name: string; label: string; placeholder?: string; maxLength: number; by?: SearchByOption }
  | { type: "select"; name: string; label: string; options: readonly FilterOption[]; allLabel?: string }
  | { type: "date"; name: string; label: string };

// Radix Select does not accept "" as an item value.
const ALL = "__all__";
const DEBOUNCE_MS = 400;

/**
 * Query params in use, counting the ones still loading, so a filter changed before the list
 * arrives adds to the previous one. `update` replaces some of them in the URL (empty removes)
 * and resets pagination.
 */
function useFilterParams() {
  const router = useAppRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const loading = useNavigationTarget() !== null;
  const latest = useRef(searchParams.toString());

  useEffect(() => {
    if (!loading) latest.current = searchParams.toString();
  }, [loading, searchParams]);

  const read = useCallback((name: string) => new URLSearchParams(latest.current).get(name) ?? "", []);

  const update = useCallback(
    (changes: Record<string, string>) => {
      const next = new URLSearchParams(latest.current);
      for (const [key, raw] of Object.entries(changes)) {
        const value = raw.trim();
        if (value) {
          next.set(key, value);
        } else {
          next.delete(key);
        }
      }
      next.delete("page");
      const query = next.toString();
      latest.current = query;
      router.replace(query ? `${pathname}?${query}` : pathname, { scroll: false });
    },
    [router, pathname],
  );

  return { read, update };
}

/**
 * Local value mirrored from a query param. `markApplied` records the value this
 * component pushed, so only changes made elsewhere (clear, back button) reset it.
 */
function useParamValue(name: string) {
  const searchParams = useSearchParams();
  const urlValue = searchParams.get(name) ?? "";
  const [value, setValue] = useState(urlValue);
  const [applied, setApplied] = useState(urlValue);
  const [lastUrlValue, setLastUrlValue] = useState(urlValue);

  const loading = useNavigationTarget() !== null;
  const [wasLoading, setWasLoading] = useState(loading);

  // The URL only changes when the results arrive: until then the value chosen stays.
  if (urlValue !== lastUrlValue || loading !== wasLoading) {
    setLastUrlValue(urlValue);
    setWasLoading(loading);
    const changedElsewhere = urlValue !== lastUrlValue || !loading;
    if (changedElsewhere && urlValue !== applied) {
      setApplied(urlValue);
      // Text typed after the last search stays: it is about to be searched.
      if (value.trim() === applied) setValue(urlValue);
    }
  }

  return { value, setValue, applied, markApplied: setApplied };
}

type FilterBarProps = { fields: readonly FilterField[] };

export function FilterBar({ fields }: FilterBarProps) {
  const searchParams = useSearchParams();
  const { read, update: updateParams } = useFilterParams();
  const search = fields.find((field) => field.type === "search");
  const filters = fields.filter((field) => field.type !== "search");
  const activeFilters = filters.filter((field) => searchParams.get(field.name)).length;
  const anyActive = activeFilters > 0 || (search !== undefined && Boolean(searchParams.get(search.name)));

  const clearAll = () =>
    updateParams({
      ...Object.fromEntries(fields.map((field) => [field.name, ""])),
      ...(search?.by && { [search.by.name]: "" }),
    });

  return (
    <div className="mb-4 flex flex-col gap-3 md:flex-row md:flex-wrap md:items-end">
      {/* With a "search by" selector, phones show the text on its own line and the selector next to "Filtros". */}
      <div className={cn("gap-2 md:contents", search?.by ? "grid grid-cols-[1fr_auto]" : "flex")}>
        {search && <SearchFilter field={search} updateParams={updateParams} />}
        {filters.length > 0 && (
          <MobileFilters fields={filters} activeCount={activeFilters} readParam={read} updateParams={updateParams} />
        )}
      </div>

      {filters.map((field) => (
        <div key={field.name} className="hidden md:block">
          <ImmediateFilter field={field} updateParams={updateParams} />
        </div>
      ))}

      {anyActive && (
        <Button variant="ghost" onClick={clearAll} className="hidden md:inline-flex">
          <X aria-hidden />
          Limpiar
        </Button>
      )}
    </div>
  );
}

type FieldControlProps<F extends FilterField> = {
  field: F;
  updateParams: (changes: Record<string, string>) => void;
};

function SearchFilter({ field, updateParams }: FieldControlProps<Extract<FilterField, { type: "search" }>>) {
  const { value, setValue, applied, markApplied } = useParamValue(field.name);
  const urlBy = useSearchParams().get(field.by?.name ?? "") ?? "";
  const [lastUrlBy, setLastUrlBy] = useState(urlBy);
  const [by, setBy] = useState(urlBy || field.by?.defaultValue || "");
  const byName = field.by?.name;

  // Follow changes made elsewhere (clear, back button).
  if (urlBy !== lastUrlBy) {
    setLastUrlBy(urlBy);
    setBy(urlBy || field.by?.defaultValue || "");
  }

  const changeBy = (next: string) => {
    setBy(next);
    const text = value.trim();
    // Without text there is nothing to search yet; the column travels with the text.
    if (text && byName) {
      updateParams({ [field.name]: text, [byName]: next });
    }
  };

  useEffect(() => {
    const trimmed = value.trim();
    if (trimmed === applied) {
      return;
    }
    const timer = setTimeout(() => {
      markApplied(trimmed);
      updateParams({ [field.name]: trimmed, ...(byName && { [byName]: by }) });
    }, DEBOUNCE_MS);
    return () => clearTimeout(timer);
  }, [value, applied, markApplied, updateParams, field.name, byName, by]);

  const byLabel = field.by?.options.find((option) => option.value === by)?.label;

  const input = (
    <InputGroup className={cn("md:w-64 md:flex-none", field.by ? "col-span-2" : "flex-1")}>
      <InputGroupAddon>
        <Search aria-hidden />
      </InputGroupAddon>
      <InputGroupInput
        type="search"
        enterKeyHint="search"
        aria-label={field.label}
        placeholder={field.placeholder ?? (byLabel ? `Buscar por ${byLabel.toLowerCase()}` : field.label)}
        maxLength={field.maxLength}
        value={value}
        onChange={(event) => setValue(event.target.value)}
      />
      {value && (
        <InputGroupAddon align="inline-end">
          <InputGroupButton size="icon-sm" aria-label="Borrar búsqueda" onClick={() => setValue("")}>
            <X aria-hidden />
          </InputGroupButton>
        </InputGroupAddon>
      )}
    </InputGroup>
  );

  if (!field.by) {
    return input;
  }

  return (
    <div className="contents md:flex md:flex-none md:gap-2">
      {input}
      <Select value={by} onValueChange={changeBy}>
        <SelectTrigger aria-label="Buscar por" className="w-full md:w-36">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {field.by.options.map((option) => (
            <SelectItem key={option.value} value={option.value}>
              {option.label}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}

function ImmediateFilter({ field, updateParams }: FieldControlProps<Extract<FilterField, { type: "select" | "date" }>>) {
  const { value, setValue, applied, markApplied } = useParamValue(field.name);

  const apply = (next: string) => {
    setValue(next);
    markApplied(next);
    updateParams({ [field.name]: next });
  };

  return (
    <Field className="w-40">
      <FieldLabel htmlFor={`filter-${field.name}`} className="text-sm text-muted-foreground">
        {field.label}
      </FieldLabel>
      {field.type === "select" ? (
        <Select value={value || ALL} onValueChange={(next) => apply(next === ALL ? "" : next)}>
          <SelectTrigger id={`filter-${field.name}`} className="w-full">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value={ALL}>{field.allLabel ?? "Todos"}</SelectItem>
            {field.options.map((option) => (
              <SelectItem key={option.value} value={option.value}>
                {option.label}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      ) : (
        <DatePicker
          id={`filter-${field.name}`}
          clearable
          value={value}
          // A date still being typed waits; if it is left incomplete, the applied one comes back.
          onChange={(next) => (next === "" || isIsoDate(next) ? apply(next) : setValue(next))}
          onBlur={() => !parseTypedDate(value) && setValue(applied)}
        />
      )}
    </Field>
  );
}

type MobileFiltersProps = {
  fields: readonly FilterField[];
  activeCount: number;
  readParam: (name: string) => string;
  updateParams: (changes: Record<string, string>) => void;
};

/** Filters in a bottom sheet with a draft that is applied on "Aplicar". */
function MobileFilters({ fields, activeCount, readParam, updateParams }: MobileFiltersProps) {
  const [open, setOpen] = useState(false);
  const [draft, setDraft] = useState<Record<string, string>>({});

  const openSheet = () => {
    setDraft(Object.fromEntries(fields.map((field) => [field.name, readParam(field.name)])));
    setOpen(true);
  };

  const setField = (name: string, value: string) => setDraft((current) => ({ ...current, [name]: value }));

  const apply = (values: Record<string, string>) => {
    updateParams(values);
    setOpen(false);
  };

  return (
    <>
      <Button variant="outline" onClick={openSheet} className="md:hidden" aria-label="Filtros">
        <SlidersHorizontal aria-hidden />
        <span>Filtros</span>
        {activeCount > 0 && (
          <Badge className="ml-0.5 size-5 justify-center rounded-full bg-foreground p-0 text-background tabular-nums">{activeCount}</Badge>
        )}
      </Button>

      <Sheet open={open} onOpenChange={setOpen}>
        <SheetContent side="bottom" className="rounded-t-2xl pb-[env(safe-area-inset-bottom)]">
          <SheetHeader>
            <SheetTitle>Filtros</SheetTitle>
            <SheetDescription className="sr-only">Ajusta los filtros del listado</SheetDescription>
          </SheetHeader>
          {/* The bottom padding leaves room for the focus border of the last field, which the scroll area would cut. */}
          <div className="-mb-1 flex flex-col gap-4 overflow-y-auto px-4 pb-1">
            {fields.map((field) => (
              <Field key={field.name}>
                <FieldLabel htmlFor={`mobile-filter-${field.name}`}>{field.label}</FieldLabel>
                {field.type === "select" ? (
                  <Select
                    value={draft[field.name] || ALL}
                    onValueChange={(next) => setField(field.name, next === ALL ? "" : next)}
                  >
                    <SelectTrigger id={`mobile-filter-${field.name}`} className="w-full">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value={ALL}>{field.allLabel ?? "Todos"}</SelectItem>
                      {field.options.map((option) => (
                        <SelectItem key={option.value} value={option.value}>
                          {option.label}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                ) : (
                  <DatePicker
                    id={`mobile-filter-${field.name}`}
                    clearable
                    value={draft[field.name] ?? ""}
                    onChange={(next) => setField(field.name, next)}
                    onBlur={() => !parseTypedDate(draft[field.name] ?? "") && setField(field.name, "")}
                  />
                )}
              </Field>
            ))}
          </div>
          <SheetFooter className="flex-row gap-2">
            <Button
              variant="outline"
              className="flex-1"
              onClick={() => apply(Object.fromEntries(fields.map((field) => [field.name, ""])))}
            >
              Limpiar
            </Button>
            <Button className="flex-1" onClick={() => apply(draft)}>
              Aplicar
            </Button>
          </SheetFooter>
        </SheetContent>
      </Sheet>
    </>
  );
}

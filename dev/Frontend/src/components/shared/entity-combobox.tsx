"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Check, ChevronsUpDown, Loader2, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Command, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList } from "@/components/ui/command";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { PERSON_SEARCH_FIELDS } from "@/lib/enums";
import { cn } from "@/lib/utils";

export type ComboboxItem = { value: string; label: string; detail?: string };

type EntityComboboxProps = {
  /** Route Handler that answers `?q=&by=` with `{ items: ComboboxItem[] }`. */
  endpoint: string;
  value: string;
  selectedLabel?: string;
  onSelect: (item: ComboboxItem | null) => void;
  placeholder?: string;
  /** Column (PERSON_SEARCH_FIELDS) selected when the search opens. */
  defaultSearchBy: string;
  allowClear?: boolean;
  disabled?: boolean;
  invalid?: boolean;
  id?: string;
  /** Accessible name when there is no <label> pointing to `id`. */
  label?: string;
};

const MIN_QUERY = 2;
const DEBOUNCE_MS = 300;
const FORBIDDEN_TEXT = "No tienes permiso para hacer esta búsqueda.";
const FAILED_TEXT = "No se pudo buscar. Intenta de nuevo.";

/** Searchable select backed by the server (used for students and users). */
export function EntityCombobox({
  endpoint,
  value,
  selectedLabel,
  onSelect,
  placeholder = "Buscar…",
  defaultSearchBy,
  allowClear = false,
  disabled,
  invalid,
  id,
  label,
}: EntityComboboxProps) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [by, setBy] = useState(defaultSearchBy);
  const [items, setItems] = useState<ComboboxItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const router = useRouter();

  useEffect(() => {
    if (!open) {
      return;
    }
    const controller = new AbortController();
    const timer = setTimeout(async () => {
      const term = query.trim();
      if (term.length < MIN_QUERY) {
        setItems([]);
        setError(null);
        setLoading(false);
        return;
      }
      setLoading(true);
      try {
        const response = await fetch(`${endpoint}?q=${encodeURIComponent(term)}&by=${by}`, {
          headers: { Accept: "application/json" },
          signal: controller.signal,
        });
        // 401, or a redirect issued because the API rejected the token.
        if (response.status === 401 || response.redirected) {
          router.replace("/session-expired");
          return;
        }
        if (!response.ok) {
          setItems([]);
          setError(response.status === 403 ? FORBIDDEN_TEXT : FAILED_TEXT);
          return;
        }
        const data = (await response.json()) as { items: ComboboxItem[] };
        setItems(data.items);
        setError(null);
      } catch {
        if (!controller.signal.aborted) {
          setItems([]);
          setError(FAILED_TEXT);
        }
      } finally {
        if (!controller.signal.aborted) {
          setLoading(false);
        }
      }
    }, DEBOUNCE_MS);

    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [open, query, by, endpoint, router]);

  const choose = (item: ComboboxItem | null) => {
    onSelect(item);
    setOpen(false);
    setQuery("");
  };

  const emptyText = query.trim().length < MIN_QUERY ? "Escribe al menos 2 caracteres." : "Sin resultados.";

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <Button
          id={id}
          type="button"
          variant="outline"
          role="combobox"
          aria-label={label}
          aria-expanded={open}
          aria-invalid={invalid}
          disabled={disabled}
          className={cn(
            "w-full justify-between font-normal",
            !value && "text-muted-foreground",
            invalid && "border-destructive",
          )}
        >
          <span className="truncate">{value ? (selectedLabel ?? `#${value}`) : placeholder}</span>
          <ChevronsUpDown className="opacity-50" aria-hidden />
        </Button>
      </PopoverTrigger>
      <PopoverContent className="w-(--radix-popover-trigger-width) min-w-80 p-0" align="start">
        <Command shouldFilter={false}>
          <div className="flex items-center">
            <div className="min-w-0 flex-1">
              <CommandInput
                value={query}
                onValueChange={setQuery}
                placeholder="Escribe para buscar"
                maxLength={50}
                className="text-base md:text-sm"
              />
            </div>
            {/* Keep the select's keys away from the results list. */}
            <div className="pt-1 pr-1" onKeyDown={(event) => event.stopPropagation()}>
              <Select value={by} onValueChange={setBy}>
                <SelectTrigger aria-label="Buscar por" className="w-36">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PERSON_SEARCH_FIELDS.map((field) => (
                    <SelectItem key={field.value} value={field.value}>
                      {field.label}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          </div>
          <CommandList>
            {loading ? (
              <div className="flex items-center justify-center gap-2 py-6 text-sm text-muted-foreground">
                <Loader2 className="size-4 animate-spin" aria-hidden />
                Buscando…
              </div>
            ) : error ? (
              <p role="alert" className="px-4 py-6 text-center text-sm">
                {error}
              </p>
            ) : (
              <CommandEmpty>{emptyText}</CommandEmpty>
            )}
            {!loading && (
              <CommandGroup>
                {allowClear && value && (
                  <CommandItem value="__clear__" onSelect={() => choose(null)} className="text-muted-foreground">
                    <X aria-hidden />
                    Quitar selección
                  </CommandItem>
                )}
                {items.map((item) => (
                  <CommandItem key={item.value} value={item.value} onSelect={() => choose(item)} className="py-2.5 md:py-1.5">
                    <Check className={cn(item.value === value ? "opacity-100" : "opacity-0")} aria-hidden />
                    <span className="flex min-w-0 flex-col">
                      <span className="truncate">{item.label}</span>
                      {item.detail && <span className="truncate text-xs text-muted-foreground">{item.detail}</span>}
                    </span>
                  </CommandItem>
                ))}
              </CommandGroup>
            )}
          </CommandList>
        </Command>
      </PopoverContent>
    </Popover>
  );
}

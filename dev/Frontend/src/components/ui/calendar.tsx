"use client"

import { useRef, useState } from "react"
import { flushSync } from "react-dom"
import { ChevronDownIcon, ChevronLeftIcon, ChevronRightIcon } from "lucide-react"
import { Button } from "@/components/ui/button"
import { addDays, addMonths, isIsoDate, todayIso } from "@/lib/dates"
import { cn } from "@/lib/utils"

const MONTHS = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
// Weeks start on Monday, as usual in Costa Rica.
const WEEKDAYS = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]
const WEEKDAYS_SHORT = ["Lu", "Ma", "Mi", "Ju", "Vi", "Sá", "Do"]
const YEARS_PER_PAGE = 12

type View = "days" | "months" | "years"

type CalendarProps = {
  /** Selected date as "yyyy-MM-dd". Anything else means no selection. */
  value: string
  onSelect: (value: string) => void
  /** Last date that can be chosen ("yyyy-MM-dd"). */
  max?: string
  /** Shows "Borrar", for optional dates. */
  onClear?: () => void
}

/** 0 = Monday … 6 = Sunday. */
function weekdayIndex(iso: string) {
  return (new Date(`${iso}T00:00:00Z`).getUTCDay() + 6) % 7
}

function dayLabel(iso: string) {
  return `${WEEKDAYS[weekdayIndex(iso)]} ${Number(iso.slice(8))} de ${MONTHS[Number(iso.slice(5, 7)) - 1].toLowerCase()} de ${iso.slice(0, 4)}`
}

/** Month calendar in Spanish. The title opens the months and the years, to reach distant dates quickly. */
export function Calendar({ value, onSelect, max, onClear }: CalendarProps) {
  const today = todayIso()
  const selected = isIsoDate(value) ? value : ""
  const gridRef = useRef<HTMLTableElement>(null)
  const [view, setView] = useState<View>("days")
  // The date the keyboard is on. It also tells which month is shown.
  const [cursor, setCursor] = useState(selected || (max && max < today ? max : today))

  const year = Number(cursor.slice(0, 4))
  const month = Number(cursor.slice(5, 7)) - 1
  const firstYear = year - (year % YEARS_PER_PAGE)

  const firstOfMonth = `${cursor.slice(0, 7)}-01`
  const gridStart = addDays(firstOfMonth, -weekdayIndex(firstOfMonth))
  // Always six weeks, so the height does not change between months.
  const weeks = Array.from({ length: 6 }, (_, week) => Array.from({ length: 7 }, (_, day) => addDays(gridStart, week * 7 + day)))

  const isBlocked = (iso: string) => max !== undefined && iso > max
  const step = view === "days" ? 1 : view === "months" ? 12 : 12 * YEARS_PER_PAGE
  const unit = view === "days" ? "Mes" : view === "months" ? "Año" : "Años"
  const nextStart = view === "days" ? addMonths(firstOfMonth, 1) : view === "months" ? `${year + 1}-01-01` : `${firstYear + YEARS_PER_PAGE}-01-01`

  const moveByKey = (event: React.KeyboardEvent) => {
    const moves: Record<string, () => string> = {
      ArrowLeft: () => addDays(cursor, -1),
      ArrowRight: () => addDays(cursor, 1),
      ArrowUp: () => addDays(cursor, -7),
      ArrowDown: () => addDays(cursor, 7),
      Home: () => addDays(cursor, -weekdayIndex(cursor)),
      End: () => addDays(cursor, 6 - weekdayIndex(cursor)),
      PageUp: () => addMonths(cursor, event.shiftKey ? -12 : -1),
      PageDown: () => addMonths(cursor, event.shiftKey ? 12 : 1),
    }
    const move = moves[event.key]
    if (!move) return
    event.preventDefault()
    const target = move()
    flushSync(() => setCursor(max && target > max ? max : target))
    gridRef.current?.querySelector<HTMLButtonElement>("[data-cursor]")?.focus()
  }

  const choose = (nextCursor: string, nextView: View) => {
    setCursor(nextCursor)
    setView(nextView)
  }

  const title = view === "days" ? `${MONTHS[month]} ${year}` : view === "months" ? String(year) : `${firstYear} – ${firstYear + YEARS_PER_PAGE - 1}`

  return (
    <div data-slot="calendar" className="w-full select-none">
      <div className="mb-2 flex items-center justify-between gap-1">
        <Button type="button" variant="ghost" size="icon" aria-label={`${unit} anterior`} onClick={() => setCursor(addMonths(cursor, -step))}>
          <ChevronLeftIcon aria-hidden />
        </Button>
        {view === "years" ? (
          <span className="font-heading text-base font-semibold tabular-nums" aria-live="polite">
            {title}
          </span>
        ) : (
          <Button
            type="button"
            variant="ghost"
            className="gap-1.5 px-3 font-heading text-base font-semibold"
            onClick={() => setView(view === "days" ? "months" : "years")}
          >
            <span aria-live="polite">{title}</span>
            <span className="sr-only">, {view === "days" ? "elegir mes" : "elegir año"}</span>
            <ChevronDownIcon className="text-muted-foreground" aria-hidden />
          </Button>
        )}
        <Button
          type="button"
          variant="ghost"
          size="icon"
          aria-label={`${unit} siguiente`}
          disabled={isBlocked(nextStart)}
          onClick={() => setCursor(addMonths(cursor, step))}
        >
          <ChevronRightIcon aria-hidden />
        </Button>
      </div>

      {view === "days" ? (
        <table ref={gridRef} role="grid" aria-label={title} className="w-full table-fixed border-collapse" onKeyDown={moveByKey}>
          <thead>
            <tr>
              {WEEKDAYS.map((name, index) => (
                <th key={name} scope="col" abbr={name} className="h-8 text-center text-sm font-medium text-muted-foreground">
                  {WEEKDAYS_SHORT[index]}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {weeks.map((week) => (
              <tr key={week[0]}>
                {week.map((iso) => {
                  const isSelected = iso === selected
                  return (
                    <td key={iso} role="gridcell" aria-selected={isSelected} className="p-0 text-center">
                      <button
                        type="button"
                        data-cursor={iso === cursor ? "" : undefined}
                        tabIndex={iso === cursor ? 0 : -1}
                        disabled={isBlocked(iso)}
                        aria-label={dayLabel(iso)}
                        aria-current={iso === today ? "date" : undefined}
                        onClick={() => onSelect(iso)}
                        className={cn(
                          optionClass,
                          "relative mx-auto flex size-11 items-center justify-center md:size-9",
                          !iso.startsWith(cursor.slice(0, 7)) && "font-normal text-muted-foreground",
                          iso === today && "font-bold text-link after:absolute after:bottom-1 after:size-1 after:rounded-full after:bg-current",
                          isSelected && selectedClass,
                        )}
                      >
                        {Number(iso.slice(8))}
                      </button>
                    </td>
                  )
                })}
              </tr>
            ))}
          </tbody>
        </table>
      ) : (
        // Same height as the days: weekday row plus six weeks.
        <div className="grid h-74 grid-cols-3 gap-1 md:h-62">
          {view === "months"
            ? MONTHS.map((name, index) => {
                const first = `${cursor.slice(0, 4)}-${String(index + 1).padStart(2, "0")}-01`
                const isSelected = selected.startsWith(first.slice(0, 7))
                return (
                  <button
                    key={name}
                    type="button"
                    disabled={isBlocked(first)}
                    aria-pressed={isSelected}
                    onClick={() => choose(clamp(addMonths(cursor, index - month), max), "days")}
                    className={cn(optionClass, first.slice(0, 7) === today.slice(0, 7) && "font-bold text-link", isSelected && selectedClass)}
                  >
                    {name}
                  </button>
                )
              })
            : Array.from({ length: YEARS_PER_PAGE }, (_, index) => {
                const option = firstYear + index
                const isSelected = selected.startsWith(`${option}-`)
                return (
                  <button
                    key={option}
                    type="button"
                    disabled={isBlocked(`${option}-01-01`)}
                    aria-pressed={isSelected}
                    onClick={() => choose(clamp(addMonths(cursor, (option - year) * 12), max), "months")}
                    className={cn(optionClass, today.startsWith(`${option}-`) && "font-bold text-link", isSelected && selectedClass)}
                  >
                    {option}
                  </button>
                )
              })}
        </div>
      )}

      <div className="mt-2 flex items-center justify-between border-t pt-2">
        <Button type="button" variant="ghost" size="sm" className="text-link hover:text-link" disabled={isBlocked(today)} onClick={() => onSelect(today)}>
          Hoy
        </Button>
        {onClear && selected && (
          <Button type="button" variant="ghost" size="sm" className="text-muted-foreground" onClick={onClear}>
            Borrar
          </Button>
        )}
      </div>
    </div>
  )
}

function clamp(iso: string, max?: string) {
  return max && iso > max ? max : iso
}

const optionClass =
  "rounded-md text-[0.9375rem] font-medium tabular-nums transition-colors hover:bg-muted focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-40"
const selectedClass = "bg-primary font-semibold text-primary-foreground hover:bg-primary-hover"

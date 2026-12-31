"use client"

import { useRef, useState } from "react"
import { CalendarDaysIcon } from "lucide-react"
import { ResponsiveDialogContent } from "@/components/shared/responsive-dialog"
import { Calendar } from "@/components/ui/calendar"
import { Dialog, DialogDescription, DialogTitle } from "@/components/ui/dialog"
import { Input } from "@/components/ui/input"
import { Popover, PopoverAnchor, PopoverContent, PopoverTrigger } from "@/components/ui/popover"
import { formatDate, isIsoDate, maskTypedDate, parseTypedDate } from "@/lib/dates"

// Room the calendar needs above or below the field, with its margins.
const CALENDAR_HEIGHT = 390

type DatePickerProps = Omit<React.ComponentProps<"input">, "value" | "onChange" | "type" | "max" | "min"> & {
  /** "yyyy-MM-dd", or the text as typed while it is not a complete date. */
  value: string
  onChange: (value: string) => void
  /** Last date that can be chosen ("yyyy-MM-dd"). */
  max?: string
  /** Offers "Borrar" in the calendar. */
  clearable?: boolean
}

/**
 * Date field with its own calendar, in Spanish and with the app's colors. The date can also be typed as
 * dd/mm/aaaa. On phones the calendar is a bottom sheet and the whole field opens it.
 */
export function DatePicker({ value, onChange, onBlur, max, clearable = false, ...props }: DatePickerProps) {
  const triggerRef = useRef<HTMLButtonElement>(null)
  const [open, setOpen] = useState(false)
  const [asSheet, setAsSheet] = useState(false)
  const [side, setSide] = useState<"bottom" | "right">("bottom")

  const changeOpen = (next: boolean) => {
    if (next) {
      setAsSheet(!window.matchMedia("(min-width: 40rem)").matches)
      // On short windows it goes beside the field, where it can move up or down until it fits.
      const field = triggerRef.current?.getBoundingClientRect()
      const fits = !field || Math.max(field.top, window.innerHeight - field.bottom) >= CALENDAR_HEIGHT
      setSide(fits ? "bottom" : "right")
    }
    setOpen(next)
  }

  const type = (event: React.ChangeEvent<HTMLInputElement>) => {
    const { value: text, selectionStart } = event.target
    const pasted = isIsoDate(text.trim())
    // A correction in the middle keeps the text as it is, so the caret does not jump.
    const atEnd = selectionStart === null || selectionStart === text.length
    const next = pasted ? text.trim() : atEnd ? maskTypedDate(text) : text.replace(/[^\d/]/g, "").slice(0, 10)
    onChange(next.length === 10 ? (parseTypedDate(next) ?? next) : next)
  }

  const finishTyping = (event: React.FocusEvent<HTMLInputElement>) => {
    const parsed = parseTypedDate(value)
    if (parsed && parsed !== value) {
      onChange(parsed)
    }
    onBlur?.(event)
  }

  const select = (next: string) => {
    onChange(next)
    setOpen(false)
  }

  const focusSelectedDay = (event: Event) => {
    event.preventDefault()
    ;(event.currentTarget as HTMLElement | null)?.querySelector<HTMLElement>("[data-cursor]")?.focus()
  }

  const calendar = <Calendar value={value} onSelect={select} max={max} onClear={clearable ? () => select("") : undefined} />

  return (
    <Popover open={open && !asSheet} onOpenChange={changeOpen}>
      <PopoverAnchor asChild>
        <div className="relative w-full">
          <Input
            {...props}
            data-active={open || undefined}
            type="text"
            inputMode="numeric"
            autoComplete="off"
            placeholder="dd/mm/aaaa"
            className="pr-11 tabular-nums"
            value={isIsoDate(value) ? formatDate(value) : value}
            onChange={type}
            onBlur={finishTyping}
          />
          <PopoverTrigger
            ref={triggerRef}
            type="button"
            disabled={props.disabled}
            aria-label="Abrir calendario"
            className="absolute inset-y-0 right-0 flex w-11 items-center justify-end rounded-md pr-3 text-muted-foreground transition-colors outline-none hover:text-foreground focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-50 aria-expanded:text-foreground pointer-coarse:w-full"
          >
            <CalendarDaysIcon className="size-4" aria-hidden />
          </PopoverTrigger>
        </div>
      </PopoverAnchor>
      <PopoverContent
        side={side}
        align="start"
        collisionPadding={8}
        aria-label="Elegir fecha"
        className="max-h-(--radix-popover-content-available-height) w-84 overflow-y-auto p-3 md:w-76"
        onOpenAutoFocus={focusSelectedDay}
      >
        {calendar}
      </PopoverContent>

      <Dialog open={open && asSheet} onOpenChange={setOpen}>
        <ResponsiveDialogContent
          showCloseButton={false}
          className="p-4"
          onOpenAutoFocus={focusSelectedDay}
          onCloseAutoFocus={(event) => {
            event.preventDefault()
            triggerRef.current?.focus()
          }}
        >
          <DialogTitle className="sr-only">Elegir fecha</DialogTitle>
          <DialogDescription className="sr-only">Toca un día del calendario</DialogDescription>
          {calendar}
        </ResponsiveDialogContent>
      </Dialog>
    </Popover>
  )
}

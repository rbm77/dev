"use client";

import {
  useLayoutEffect,
  useSyncExternalStore,
  useTransition,
  type TransitionStartFunction,
} from "react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

/*
 * Actions in progress (docs/diseno.md, section 8.1): the button that was pressed says what is
 * happening and, until the action ends, nothing else on the screen responds. The block is
 * invisible. Pages and lists that load are in navigation.tsx and skeletons.tsx.
 */

/** `label` is what screen readers announce. */
type Task = { label: string };

let tasks: readonly Task[] = [];
const listeners = new Set<() => void>();

function setTasks(next: readonly Task[]) {
  tasks = next;
  listeners.forEach((listener) => listener());
}

const currentLabel = () => tasks.at(-1)?.label ?? null;

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => void listeners.delete(listener);
}

/**
 * useTransition for Server Actions: `[busy, startAction]`. Give `busy` to the button that was
 * pressed (BusyButton or BusyLabel). It lasts until the action ends and the page it opens arrives.
 */
export function useBusyAction(): [boolean, TransitionStartFunction] {
  return useTransition();
}

/** Text of a button in progress: "Guardar cambios" → "Guardando…". Always a single word. */
function progressOf(label: string): string {
  const [verb] = label.split(" ");
  return verb.endsWith("ar") ? `${verb.slice(0, -1)}ndo…` : "Procesando…";
}

type BusyLabelProps = {
  busy: boolean;
  /** Text of the button, which starts with its verb. */
  label: string;
  /** Text in progress, when it does not come from the verb of `label`. */
  busyLabel?: string;
  icon?: React.ReactNode;
  className?: string;
};

/**
 * Content of a button that runs an action, and the block of the screen while it lasts. Both
 * texts take the same place, so the button never changes its size.
 */
export function BusyLabel({ busy, label, busyLabel = progressOf(label), icon, className }: BusyLabelProps) {
  useLayoutEffect(() => {
    if (!busy) return;
    const task: Task = { label: busyLabel };
    setTasks([...tasks, task]);
    return () => setTasks(tasks.filter((other) => other !== task));
  }, [busy, busyLabel]);

  return (
    <span className={cn("inline-grid items-center justify-items-center *:[grid-area:1/1]", className)}>
      <span className={cn("inline-flex items-center gap-2", busy && "invisible")}>
        {icon}
        {label}
      </span>
      <span className={cn(!busy && "invisible")}>{busyLabel}</span>
    </span>
  );
}

type BusyButtonProps = Omit<React.ComponentProps<typeof Button>, "children" | "asChild"> &
  Omit<BusyLabelProps, "className">;

/** Button of an action that takes time (save, sign in, generate...). */
export function BusyButton({ busy, label, busyLabel, icon, ...props }: BusyButtonProps) {
  return (
    // Not `disabled`: it would lose the focus and its color.
    <Button {...props} aria-disabled={busy || undefined}>
      <BusyLabel busy={busy} label={label} busyLabel={busyLabel} icon={icon} />
    </Button>
  );
}

function blockEvent(event: Event) {
  // The shortcuts of the browser, such as reloading, always work.
  if (event instanceof KeyboardEvent && (event.ctrlKey || event.metaKey || event.altKey || /^F\d+$/.test(event.key))) {
    return;
  }
  event.preventDefault();
  event.stopImmediatePropagation();
}

const BLOCKED_EVENTS = ["pointerdown", "mousedown", "click", "keydown", "beforeinput", "submit"];

/** Goes once in the root layout. */
export function BusyGuard() {
  const label = useSyncExternalStore(subscribe, currentLabel, () => null);
  const busy = label !== null;

  // On the window and before anyone else, so open dialogs and menus do not react either.
  useLayoutEffect(() => {
    if (!busy) return;
    BLOCKED_EVENTS.forEach((type) => window.addEventListener(type, blockEvent, true));
    return () => BLOCKED_EVENTS.forEach((type) => window.removeEventListener(type, blockEvent, true));
  }, [busy]);

  // Always present, so screen readers announce the text when it appears.
  return (
    <p role="status" aria-live="polite" className="sr-only">
      {label}
    </p>
  );
}

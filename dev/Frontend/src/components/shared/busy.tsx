"use client";

import {
  createContext,
  useContext,
  useEffect,
  useLayoutEffect,
  useMemo,
  useState,
  useSyncExternalStore,
  useTransition,
  type TransitionStartFunction,
} from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";

/*
 * The only waiting signal of the application (docs/diseno.md, section 8.1). While something
 * is running it covers the whole screen, says what is happening and blocks everything else.
 */

/** `label` is a single word, such as "Guardando…". */
type Task = { label: string };

let tasks: readonly Task[] = [];
const listeners = new Set<() => void>();

function setTasks(next: readonly Task[]) {
  tasks = next;
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => void listeners.delete(listener);
}

/** Shows the waiting screen while `active` is true. For actions, use useBusyAction. */
export function useBusy(active: boolean, label: string) {
  useLayoutEffect(() => {
    if (!active) return;
    const task: Task = { label };
    setTasks([...tasks, task]);
    return () => setTasks(tasks.filter((other) => other !== task));
  }, [active, label]);
}

/** startTransition for Server Actions: the waiting screen stays until the action ends. */
export function useBusyAction(label: string): TransitionStartFunction {
  const [pending, startTransition] = useTransition();
  useBusy(pending, label);
  return startTransition;
}

const LOADING = "Cargando…";
const NavigationContext = createContext<TransitionStartFunction>((callback) => void callback());

/** Runs a navigation, a refresh or a retry behind the waiting screen. */
export const useNavigationTransition = () => useContext(NavigationContext);

/** useRouter whose navigations show the waiting screen until the new page is ready. */
export function useAppRouter() {
  const router = useRouter();
  const navigate = useNavigationTransition();

  return useMemo(
    () => ({
      push: (...args: Parameters<typeof router.push>) => navigate(() => router.push(...args)),
      replace: (...args: Parameters<typeof router.replace>) => navigate(() => router.replace(...args)),
      refresh: () => navigate(() => router.refresh()),
    }),
    [router, navigate],
  );
}

/** Put it in a search box that looks for results as you type: it can still be written in while waiting. */
export const TYPING_WHILE_BUSY = { "data-typing-while-busy": "" };

const LEAVE_FIELD_KEYS = ["Tab", "Enter", "Escape"];

function blockEvent(event: Event) {
  const typing = event.target instanceof Element && event.target.closest("[data-typing-while-busy]") !== null;
  if (typing && event.type === "beforeinput") return;
  if (event instanceof KeyboardEvent) {
    // The shortcuts of the browser, such as reloading, always work.
    if (event.ctrlKey || event.metaKey || event.altKey || /^F\d+$/.test(event.key)) return;
    if (typing && !LEAVE_FIELD_KEYS.includes(event.key)) return;
  }
  event.preventDefault();
  event.stopImmediatePropagation();
}

const BLOCKED_EVENTS = ["pointerdown", "mousedown", "click", "keydown", "beforeinput", "submit"];

/** Goes once in the root layout. */
export function BusyProvider({ children }: { children: React.ReactNode }) {
  const [navigating, startNavigation] = useTransition();
  useBusy(navigating, LOADING);
  const label = useSyncExternalStore(
    subscribe,
    () => tasks.at(-1)?.label ?? null,
    () => null,
  );
  const busy = label !== null;

  // On the window and before anyone else, so open dialogs and menus do not react either.
  useLayoutEffect(() => {
    if (!busy) return;
    BLOCKED_EVENTS.forEach((type) => window.addEventListener(type, blockEvent, true));
    return () => BLOCKED_EVENTS.forEach((type) => window.removeEventListener(type, blockEvent, true));
  }, [busy]);

  return (
    <NavigationContext value={startNavigation}>
      {children}
      {/* Always present, so screen readers announce the text when it appears. */}
      <div role="status" aria-live="polite">
        {busy && <BusyScreen label={label} />}
      </div>
    </NavigationContext>
  );
}

/**
 * Back and forward of the browser, which do not go through useAppRouter. The address changes
 * at once and Next reports it when the page is ready: until both match, it is loading.
 */
export function HistoryLoading() {
  const pathname = usePathname();
  const search = useSearchParams().toString();
  const [waiting, setWaiting] = useState(false);
  useBusy(waiting, LOADING);

  useEffect(() => {
    const check = () =>
      setWaiting(
        pathname !== window.location.pathname ||
          search !== new URLSearchParams(window.location.search).toString(),
      );
    const onPopState = () => void setTimeout(check);
    window.addEventListener("popstate", onPopState);
    const timer = waiting ? setInterval(check, 50) : undefined;
    return () => {
      window.removeEventListener("popstate", onPopState);
      clearInterval(timer);
    };
  }, [pathname, search, waiting]);

  return null;
}

const subscribeToNothing = () => () => {};

/** Fallback of the application layout. On a full load it is drawn by the server, before the scripts run. */
export function PageLoading() {
  const fromServer = useSyncExternalStore(
    subscribeToNothing,
    () => false,
    () => true,
  );
  useBusy(true, LOADING);
  return fromServer ? <BusyScreen label={LOADING} /> : null;
}

function BusyScreen({ label }: { label: string }) {
  return (
    <div className="busy-screen pointer-events-auto fixed inset-x-0 top-0 bottom-keyboard z-60 flex cursor-progress flex-col items-center justify-center bg-foreground/50 p-4 text-center text-white print:hidden">
      <span aria-hidden className="busy-ring size-18 animate-spin rounded-full" />
      <p className="busy-label mt-4 font-heading text-lg font-semibold">{label}</p>
    </div>
  );
}

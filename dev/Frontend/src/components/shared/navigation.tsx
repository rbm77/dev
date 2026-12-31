"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useOptimistic,
  useState,
  useTransition,
} from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";

/*
 * Navigation of the application (docs/diseno.md, section 8.1). Another page opens at once with
 * its silhouette (layout/page-content.tsx), and so do another tab (tab-panel.tsx) and other rows of
 * a list (list-results.tsx). A line below the top bar shows while the server answers. Nothing is blocked: another tap replaces the navigation in progress.
 */

type Target = {
  href: string;
  /** The whole page loads again, although the address is the same (retry). */
  reload: boolean;
  /** Scroll position when it was pressed; 0 when the navigation keeps it. */
  offset: number;
};

type NavigateOptions = { reload?: boolean; scroll?: boolean };

type Navigation = {
  /** What is being opened, or null when nothing is loading. */
  target: Target | null;
  navigate: (href: string | null, run: () => void, options?: NavigateOptions) => void;
};

const NavigationContext = createContext<Navigation>({ target: null, navigate: (_, run) => run() });

/** Goes once in the root layout. */
export function NavigationProvider({ children }: { children: React.ReactNode }) {
  const [, startNavigation] = useTransition();
  // Goes back to null by itself when the navigation ends, fails or is replaced.
  const [target, setTarget] = useOptimistic<Target | null>(null);

  const navigate = useCallback<Navigation["navigate"]>(
    (href, run, { reload = false, scroll = true } = {}) =>
      startNavigation(() => {
        setTarget({
          href: new URL(href ?? "", window.location.href).href,
          reload,
          offset: scroll ? window.scrollY : 0,
        });
        run();
      }),
    [setTarget],
  );

  return <NavigationContext value={useMemo(() => ({ target, navigate }), [target, navigate])}>{children}</NavigationContext>;
}

/** Address being opened, or null. */
export function useNavigationTarget(): URL | null {
  const { target } = useContext(NavigationContext);
  return useMemo(() => (target === null ? null : new URL(target.href)), [target]);
}

/** Page being opened, or null when it is the current one with other tab, filters or data. */
export function usePageTarget(): { pathname: string; offset: number } | null {
  const current = usePathname();
  const { target } = useContext(NavigationContext);
  if (target === null) return null;
  const { pathname } = new URL(target.href);
  return pathname !== current || target.reload ? { pathname, offset: target.offset } : null;
}

/** Path for the menus: the option that was pressed is marked at once, before its page opens. */
export function useMenuPathname(): string {
  const pathname = usePathname();
  return useNavigationTarget()?.pathname ?? pathname;
}

/** useRouter that shows the navigation in progress. */
export function useAppRouter() {
  const router = useRouter();
  const { navigate } = useContext(NavigationContext);

  return useMemo(
    () => ({
      push: (href: string, options?: Parameters<typeof router.push>[1]) =>
        navigate(href, () => router.push(href, options), { scroll: options?.scroll }),
      replace: (href: string, options?: Parameters<typeof router.replace>[1]) =>
        navigate(href, () => router.replace(href, options), { scroll: options?.scroll }),
      refresh: () => navigate(null, () => router.refresh()),
      /** For the retry of an error page, which refreshes by itself. */
      retry: (run: () => void) => navigate(null, run, { reload: true }),
    }),
    [router, navigate],
  );
}

/**
 * Line below the top bar while something loads. The same mark dims the list on the screen
 * when it is the one being loaded again (globals.css).
 */
export function NavigationLine() {
  const pathname = usePathname();
  const target = useNavigationTarget();
  const history = useHistoryNavigation();
  const loading = target !== null || history !== null;
  const samePage = (target?.pathname ?? history) === pathname;

  return (
    <>
      {/* Always here: it also shows while a silhouette waits for its data (globals.css). */}
      <div
        aria-hidden
        data-loading={loading || undefined}
        data-same-page={(loading && samePage) || undefined}
        className="navigation-line print:hidden"
      />
      <p role="status" className="sr-only">
        {loading && samePage && "Cargando…"}
      </p>
    </>
  );
}

/**
 * Back and forward of the browser, which do not go through useAppRouter: path being opened, or
 * null. The address changes at once and Next reports it when it is ready: until both match, it is loading.
 */
function useHistoryNavigation(): string | null {
  const pathname = usePathname();
  const search = useSearchParams().toString();
  const [path, setPath] = useState<string | null>(null);

  useEffect(() => {
    const check = () => {
      const { pathname: nextPath, search: nextSearch } = window.location;
      const ready = pathname === nextPath && search === new URLSearchParams(nextSearch).toString();
      setPath(ready ? null : nextPath);
    };
    const onPopState = () => void setTimeout(check);
    window.addEventListener("popstate", onPopState);
    const timer = path === null ? undefined : setInterval(check, 50);
    return () => {
      window.removeEventListener("popstate", onPopState);
      clearInterval(timer);
    };
  }, [pathname, search, path]);

  return path;
}

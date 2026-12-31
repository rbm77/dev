"use client";

import { createElement, useLayoutEffect, useRef } from "react";
import { usePathname } from "next/navigation";
import { usePageTarget } from "@/components/shared/navigation";
import { cn } from "@/lib/utils";
import { findSilhouette } from "./page-silhouettes";

/**
 * Current page. When another one is opened, its silhouette takes the place at once. The page
 * being left stays below, invisible, so the browser remembers its scroll position for Back.
 */
export function PageContent({ children }: { children: React.ReactNode }) {
  const target = usePageTarget();
  const silhouette = target && findSilhouette(target.pathname);
  useStartAtTop(target);

  return (
    // flow-root: the negative margin of the home page stays inside and does not move the silhouette.
    <div className="relative flow-root">
      <div inert={silhouette !== null} className={cn(silhouette && "invisible")}>
        {children}
      </div>
      {silhouette && (
        // Moved down by what was scrolled: on the screen it looks like the top of the new page.
        <div key={target.pathname} className="absolute inset-x-0" style={{ top: target.offset }}>
          {createElement(silhouette)}
        </div>
      )}
    </div>
  );
}

/**
 * The page that arrives stays where its silhouette was. Next does not go to the top when the title
 * is already in view, which happens when the new page is shorter than what was scrolled.
 */
function useStartAtTop(target: ReturnType<typeof usePageTarget>) {
  const pathname = usePathname();
  const opening = useRef<typeof target>(null);

  useLayoutEffect(() => {
    if (target) opening.current = target;
  }, [target]);

  useLayoutEffect(() => {
    // Back and forward have no target, and keep the position of the browser.
    const opened = opening.current;
    opening.current = null;
    if (opened?.pathname === pathname && opened.offset > 0) window.scrollTo(0, 0);
  }, [pathname]);
}

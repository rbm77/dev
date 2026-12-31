"use client";

import { createElement } from "react";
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

  return (
    <div className="relative">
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

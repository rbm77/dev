"use client";

import { useEffect, useRef } from "react";

/** Scrolls a row of links sideways so the current one (aria-current) is in view, without moving the page. */
export function useCurrentInView<T extends HTMLElement>(current: string) {
  const ref = useRef<T>(null);

  useEffect(() => {
    const row = ref.current;
    const link = row?.querySelector<HTMLElement>("[aria-current]");
    if (row && link) {
      const offset = link.getBoundingClientRect().left - row.getBoundingClientRect().left;
      row.scrollLeft += offset - (row.clientWidth - link.offsetWidth) / 2;
    }
  }, [current]);

  return ref;
}

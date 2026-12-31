"use client";

import { useEffect, useRef } from "react";

/** Time without movement before it fades away. */
const HIDE_AFTER = 500;
/** A scroll that starts later than this after the last gesture was made by the app, not by the person. */
const GESTURE_TIME = 150;
const MIN_LENGTH = 32;
const MARGIN = 4;
const SCROLL_KEYS = new Set(["ArrowUp", "ArrowDown", "PageUp", "PageDown", "Home", "End", " "]);

/** Visible part of what is being scrolled. The page is seen between the top bar and the bottom one. */
function findTrack(area: HTMLElement) {
  if (area !== document.scrollingElement) {
    const { top, bottom, right } = area.getBoundingClientRect();
    return { top, bottom, right };
  }
  const edge = (name: string) => document.querySelector(`[data-page-edge=${name}]`)?.getBoundingClientRect();
  const lower = edge("bottom");
  return {
    top: edge("top")?.bottom ?? 0,
    // On large screens the bottom bar is hidden and measures zero.
    bottom: lower?.height ? lower.top : window.innerHeight,
    right: document.documentElement.clientWidth,
  };
}

/**
 * Thin mark of the position, seen only while the person scrolls. The browser's own bars are hidden
 * in globals.css because they take width from the page. This one floats, so nothing moves.
 */
export function ScrollHint() {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    let lastGesture = -Infinity;
    let lastShown = -Infinity;
    let current: HTMLElement | null = null;
    let frame = 0;
    let timer: ReturnType<typeof setTimeout> | undefined;

    const hide = () => {
      if (ref.current) ref.current.style.opacity = "0";
    };

    const draw = (area: HTMLElement) => {
      const mark = ref.current;
      const { scrollTop, scrollHeight, clientHeight } = area;
      if (!mark || !area.isConnected || scrollHeight - clientHeight < 2) return hide();
      const track = findTrack(area);
      const room = track.bottom - track.top - MARGIN * 2;
      const length = Math.max(MIN_LENGTH, (room * clientHeight) / scrollHeight);
      if (room <= length) return hide();
      // The phone's bounce goes past the ends.
      const progress = Math.min(1, Math.max(0, scrollTop / (scrollHeight - clientHeight)));
      if (area !== current) {
        current = area;
        // Charcoal over white and ivory over charcoal: the color of the text there.
        mark.style.backgroundColor = getComputedStyle(area === document.scrollingElement ? document.body : area).color;
      }
      mark.style.height = `${length}px`;
      mark.style.transform = `translate(${track.right - mark.offsetWidth - 2}px, ${track.top + MARGIN + (room - length) * progress}px)`;
      mark.style.opacity = "0.25";
      clearTimeout(timer);
      timer = setTimeout(hide, HIDE_AFTER);
    };

    const onGesture = () => {
      lastGesture = performance.now();
    };
    const onKey = (event: KeyboardEvent) => {
      if (SCROLL_KEYS.has(event.key)) onGesture();
    };
    const onScroll = (event: Event) => {
      const area = event.target === document ? document.scrollingElement : event.target;
      if (!(area instanceof HTMLElement)) return;
      const now = performance.now();
      const keepsMoving = area === current && now - lastShown < GESTURE_TIME;
      if (now - lastGesture > GESTURE_TIME && !keepsMoving) return;
      lastShown = now;
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(() => draw(area));
    };

    const options = { capture: true, passive: true };
    document.addEventListener("wheel", onGesture, options);
    document.addEventListener("touchmove", onGesture, options);
    document.addEventListener("keydown", onKey, options);
    document.addEventListener("scroll", onScroll, options);
    return () => {
      clearTimeout(timer);
      cancelAnimationFrame(frame);
      document.removeEventListener("wheel", onGesture, options);
      document.removeEventListener("touchmove", onGesture, options);
      document.removeEventListener("keydown", onKey, options);
      document.removeEventListener("scroll", onScroll, options);
    };
  }, []);

  return (
    <div
      ref={ref}
      aria-hidden
      data-scroll-hint
      className="pointer-events-none fixed top-0 left-0 z-60 w-[3px] rounded-full opacity-0 transition-opacity duration-300 print:hidden"
    />
  );
}

"use client";

import { useEffect } from "react";

/** A scroll also starts with a touch: wait a moment so the rows do not flash while scrolling. */
const START_DELAY = 60;
const GROW_TIME = 300;
const FADE_TIME = 250;
/** Time the circle is seen before a link changes the page. */
const LINK_WAIT = 100;

const PRESSABLE = "a[href], button, summary, [role=button], [role=option], [role^=menuitem]";
const DISABLED = ":disabled, [aria-disabled=true], [data-disabled=true], [data-disabled='']";

/** Element that shows the ripple, or null when the touch is not on something to press. */
function findSurface(target: EventTarget | null) {
  const pressed = target instanceof Element ? target.closest<HTMLElement>(PRESSABLE) : null;
  // The switch already moves when it is touched.
  if (!pressed || pressed.matches(DISABLED) || pressed.role === "switch") return null;
  // The link of a list row covers the whole row (entity-list.tsx).
  if (pressed.dataset.ripple === "row") return pressed.closest<HTMLElement>("li, tr");
  // Links inside a text have no surface of their own.
  return getComputedStyle(pressed).display === "inline" ? null : pressed;
}

function startRipple(surface: HTMLElement, clientX: number, clientY: number) {
  const box = surface.getBoundingClientRect();
  const x = clientX - box.left;
  const y = clientY - box.top;
  const radius = Math.hypot(Math.max(x, box.width - x), Math.max(y, box.height - y)) + 2;
  const calm = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  surface.getAnimations().forEach((animation) => animation.id === "ripple" && animation.cancel());
  surface.style.setProperty("--ripple-x", `${x}px`);
  surface.style.setProperty("--ripple-y", `${y}px`);
  surface.dataset.rippling = "";
  const grow = surface.animate(
    { "--ripple-size": [calm ? `${radius}px` : "0px", `${radius}px`] },
    { id: "ripple", duration: calm ? 0 : GROW_TIME, easing: "ease-out", fill: "forwards" },
  );

  /** The circle always finishes growing, so a quick tap is also seen. */
  return async () => {
    try {
      await grow.finished;
      await surface.animate({ "--ripple-tint": ["0%"] }, { id: "ripple", duration: FADE_TIME, fill: "forwards" }).finished;
    } catch {
      return; // Another touch on the same element took over.
    }
    delete surface.dataset.rippling;
    surface.style.removeProperty("--ripple-x");
    surface.style.removeProperty("--ripple-y");
    surface.getAnimations().forEach((animation) => animation.id === "ripple" && animation.cancel());
  };
}

/** Link of the page content that would take its own circle away by opening another page of the app. */
function findPageLink(target: EventTarget | null) {
  const link = target instanceof Element ? target.closest<HTMLAnchorElement>("main a[href]") : null;
  // Tabs and pagination of the same page stay on the screen with their circle.
  if (link?.pathname === location.pathname) return null;
  return link && link.origin === location.origin && !link.target && !link.download ? link : null;
}

/**
 * Soft circle that grows from the finger on anything that can be pressed, like
 * in Android apps. Only for touch screens; the look is in globals.css.
 */
export function TouchRipple() {
  useEffect(() => {
    let timer: ReturnType<typeof setTimeout> | undefined;
    let start: (() => void) | undefined;
    let release: (() => void) | undefined;
    let startedAt = 0;
    let waiting: ReturnType<typeof setTimeout> | undefined;
    let resuming = false;

    const finish = () => {
      clearTimeout(timer);
      start = undefined;
      release?.();
      release = undefined;
    };
    const onDown = (event: PointerEvent) => {
      if (event.pointerType === "mouse" || !event.isPrimary) return;
      finish();
      const surface = findSurface(event.target);
      if (!surface) return;
      const { clientX, clientY } = event;
      start = () => {
        start = undefined;
        startedAt = performance.now();
        release = startRipple(surface, clientX, clientY);
      };
      timer = setTimeout(() => start?.(), START_DELAY);
    };
    const onUp = () => {
      start?.();
      finish();
    };

    const onClick = (event: MouseEvent) => {
      if (resuming) return;
      const link = findPageLink(event.target);
      const surface = link && findSurface(link);
      const wait = startedAt + LINK_WAIT - performance.now();
      if (!link || surface?.dataset.rippling === undefined || wait <= 0) return;
      event.preventDefault();
      event.stopPropagation();
      clearTimeout(waiting);
      waiting = setTimeout(() => {
        if (!link.isConnected) return;
        resuming = true;
        link.click();
        resuming = false;
      }, wait);
    };

    // The browser cancels the touch when it becomes a scroll.
    const options = { capture: true, passive: true };
    document.addEventListener("pointerdown", onDown, options);
    document.addEventListener("pointerup", onUp, options);
    document.addEventListener("pointercancel", finish, options);
    document.addEventListener("click", onClick, true);
    return () => {
      finish();
      clearTimeout(waiting);
      document.removeEventListener("click", onClick, true);
      document.removeEventListener("pointerdown", onDown, options);
      document.removeEventListener("pointerup", onUp, options);
      document.removeEventListener("pointercancel", finish, options);
    };
  }, []);

  return null;
}

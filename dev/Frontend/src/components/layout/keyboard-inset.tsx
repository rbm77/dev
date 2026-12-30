"use client";

import { useEffect } from "react";

/** Smaller differences are browser bars, not a keyboard. */
const MIN_KEYBOARD_HEIGHT = 120;

/**
 * Phone keyboards cover the page without resizing it, so anything fixed to the
 * bottom ends up behind them. While the keyboard is open this publishes, for the
 * dialogs and sheets (see globals.css):
 * --keyboard-inset, the height it covers, and --visible-height, what is left.
 */
export function KeyboardInset() {
  useEffect(() => {
    const viewport = window.visualViewport;
    if (!viewport) return;
    const root = document.documentElement;
    let lastHeight = viewport.height;

    const update = () => {
      // With pinch zoom the visible area also shrinks, but there is no keyboard.
      const isOpen = viewport.scale < 1.01 && window.innerHeight - viewport.height > MIN_KEYBOARD_HEIGHT;
      if (isOpen) {
        const inset = Math.max(0, window.innerHeight - viewport.height - viewport.offsetTop);
        root.style.setProperty("--keyboard-inset", `${inset}px`);
        root.style.setProperty("--visible-height", `${viewport.height}px`);
      } else {
        root.style.removeProperty("--keyboard-inset");
        root.style.removeProperty("--visible-height");
      }

      // The panel just got shorter: keep the field being typed in view.
      if (isOpen && viewport.height !== lastHeight) {
        const field = document.activeElement;
        if (field?.closest("[role=dialog], [role=alertdialog]")) {
          field.scrollIntoView({ block: "nearest" });
        }
      }
      lastHeight = viewport.height;
    };

    update();
    viewport.addEventListener("resize", update);
    viewport.addEventListener("scroll", update);
    return () => {
      viewport.removeEventListener("resize", update);
      viewport.removeEventListener("scroll", update);
    };
  }, []);

  return null;
}

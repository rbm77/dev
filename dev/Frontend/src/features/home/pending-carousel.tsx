"use client";

import { useEffect, useRef, useState, type CSSProperties } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";

/** From this distance to a card's place, in pixels, the light of the edges is complete. */
const LIGHT_DISTANCE = 40;

/**
 * Pending cards with their title. On large screens they are columns. On phones and tablets, more
 * than two slide inside the margins, with two arrows, a line that follows the progress and a soft
 * light on the side where a card comes in or out.
 */
export function PendingCarousel({ count, children }: { count: number; children: React.ReactNode }) {
  const root = useRef<HTMLElement>(null);
  const list = useRef<HTMLUListElement>(null);
  const [edge, setEdge] = useState<"start" | "end" | null>("start");
  const slides = count > 2;

  useEffect(() => {
    const cards = list.current;
    if (!slides || !cards) {
      return;
    }
    const update = () => {
      const room = cards.scrollWidth - cards.clientWidth;
      if (room < 2) {
        return;
      }
      const position = Math.min(room, Math.max(0, cards.scrollLeft));
      const start = (cards.firstElementChild as HTMLElement).offsetLeft;
      const toCard = Math.min(...[...cards.children].map((card) => Math.abs((card as HTMLElement).offsetLeft - start - position)));
      const light = (distance: number) => Math.min(1, distance / LIGHT_DISTANCE).toFixed(2);
      const style = root.current?.style;
      style?.setProperty("--progress", String(position / room));
      style?.setProperty("--light-start", light(Math.min(room - position, toCard)));
      style?.setProperty("--light-end", light(room - position));
      setEdge(position / room < 0.02 ? "start" : position / room > 0.98 ? "end" : null);
    };
    update();
    cards.addEventListener("scroll", update, { passive: true });
    const resize = new ResizeObserver(update);
    resize.observe(cards);
    return () => {
      cards.removeEventListener("scroll", update);
      resize.disconnect();
    };
  }, [slides]);

  const move = (step: 1 | -1) => {
    const cards = list.current;
    if (!cards) {
      return;
    }
    const room = cards.scrollWidth - cards.clientWidth;
    const next = Math.round((cards.scrollLeft / room) * (count - 1)) + step;
    const start = (cards.firstElementChild as HTMLElement).offsetLeft;
    const left = next >= count - 1 ? room : (cards.children[Math.max(0, next)] as HTMLElement).offsetLeft - start;
    cards.scrollTo({ left, behavior: "smooth" });
  };

  return (
    <section ref={root} aria-labelledby="pending-title" style={{ "--cards": count } as CSSProperties}>
      <div className="home-heading">
        <h2 id="pending-title">Pendientes</h2>
        {slides && (
          <div className="flex gap-2 lg:hidden">
            <button type="button" className="home-arrow" aria-label="Pendiente anterior" disabled={edge === "start"} onClick={() => move(-1)}>
              <ChevronLeft aria-hidden />
            </button>
            <button type="button" className="home-arrow" aria-label="Pendiente siguiente" disabled={edge === "end"} onClick={() => move(1)}>
              <ChevronRight aria-hidden />
            </button>
          </div>
        )}
      </div>
      <div className="home-cards-frame" data-slides={slides || undefined}>
        <ul ref={list} className="home-cards">
          {children}
        </ul>
      </div>
      {slides && (
        <div className="home-progress" aria-hidden>
          <span />
        </div>
      )}
    </section>
  );
}

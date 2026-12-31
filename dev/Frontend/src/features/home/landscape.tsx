"use client";

import { useEffect, useRef, type CSSProperties } from "react";
import type { StaticImageData } from "next/image";
import type { DayPart } from "@/lib/dates";
import beamNight from "./landscape/beam-night.webp";
import busAfternoon from "./landscape/bus-afternoon.webp";
import busMorning from "./landscape/bus-morning.webp";
import busNight from "./landscape/bus-night.webp";
import cabinNight from "./landscape/cabin-night.webp";
import headlightsNight from "./landscape/headlights-night.webp";
import phoneAfternoon from "./landscape/phone-afternoon.webp";
import phoneMorning from "./landscape/phone-morning.webp";
import phoneNight from "./landscape/phone-night.webp";
import wideAfternoon from "./landscape/wide-afternoon.webp";
import wideMorning from "./landscape/wide-morning.webp";
import wideNight from "./landscape/wide-night.webp";

/** Units of the picture. */
const WIDTH = 1280;
const HEIGHT = 176;

const PICTURES: Record<DayPart, { phone: StaticImageData; wide: StaticImageData; bus: StaticImageData }> = {
  morning: { phone: phoneMorning, wide: wideMorning, bus: busMorning },
  afternoon: { phone: phoneAfternoon, wide: wideAfternoon, bus: busAfternoon },
  night: { phone: phoneNight, wide: wideNight, bus: busNight },
};

/** Place of a piece, in units of the picture. */
function place(x: number, y: number, width: number, height: number): CSSProperties {
  return {
    left: `${(x / WIDTH) * 100}%`,
    top: `${(y / HEIGHT) * 100}%`,
    width: `${(width / WIDTH) * 100}%`,
    height: `${(height / HEIGHT) * 100}%`,
  };
}

const GLOW = place(845, -16, 120, 120);
const SUN = place(896, 35, 18, 18);
const SMOKE = place(741, 127.5, 10, 10);
const BEAM = place(847, 118, 110, 30);
const BUS = place(746, 98.5, 112, 44);
const PUFFS = [0, 1, 2, 3];

/**
 * Shows the landscape, and starts its movement, when all its pictures are here: no piece appears
 * before the others. A picture that fails does not hide them. It also travels as text in the page
 * (below), so it cannot use anything from outside.
 */
function revealWhenLoaded(stage: HTMLElement) {
  const loaded = Array.from(stage.querySelectorAll("img"), (image) =>
    image.complete
      ? undefined
      : new Promise((resolve) => {
          image.addEventListener("load", resolve, { once: true });
          image.addEventListener("error", resolve, { once: true });
        }),
  );
  Promise.all(loaded).then(() => {
    stage.dataset.ready = "";
  });
}

/**
 * Landscape of the home page: one picture for the time of day and the size of the screen, with the
 * sun or the moon rising behind it and a parked bus that starts its engine. Everything is CSS and
 * is still in 5 seconds. On a full load it does not wait for React, which takes seconds on slow
 * phones: the script runs as soon as the browser reads it. When the page is opened from another
 * one, React does not run it and the effect takes its place.
 */
export function Landscape({ dayPart, nonce }: { dayPart: DayPart; nonce?: string }) {
  const stage = useRef<HTMLDivElement>(null);
  const { phone, wide, bus } = PICTURES[dayPart];
  const night = dayPart === "night";

  useEffect(() => {
    if (stage.current && stage.current.dataset.ready === undefined) {
      revealWhenLoaded(stage.current);
    }
  }, []);

  // Plain images: they are already saved in their final size and quality.
  /* eslint-disable @next/next/no-img-element */
  return (
    <>
      <div ref={stage} className="home-landscape" aria-hidden suppressHydrationWarning>
        <i className="home-glow" style={GLOW} />
        <i className="home-sun" style={SUN} />
        <picture>
          <source media="(min-width: 481px)" srcSet={wide.src} />
          <img className="home-land" src={phone.src} alt="" fetchPriority="high" />
        </picture>
        {PUFFS.map((puff) => (
          <i key={puff} className="home-smoke" style={{ ...SMOKE, "--puff": puff } as CSSProperties} />
        ))}
        {night && <img className="home-headlights" src={beamNight.src} alt="" style={BEAM} />}
        <div className="home-bus" style={BUS}>
          <img src={bus.src} alt="" />
          {night && <img className="home-cabin" src={cabinNight.src} alt="" />}
          {night && <img className="home-headlights" src={headlightsNight.src} alt="" />}
        </div>
        {!night && (
          <>
            <Macaw />
            <Macaw />
          </>
        )}
      </div>
      <script
        nonce={nonce}
        type={typeof window === "undefined" ? undefined : "text/plain"}
        suppressHydrationWarning
        dangerouslySetInnerHTML={{ __html: `(${revealWhenLoaded})(document.currentScript.previousElementSibling)` }}
      />
    </>
  );
  /* eslint-enable @next/next/no-img-element */
}

function Macaw() {
  return (
    <span className="home-macaw">
      <svg viewBox="-29 -24 48 32">
        <path d="M-4-1L-27 3L-6 3Z" fill="#c23a28" />
        <path d="M-10 1.5L-24 4.5L-7 3.5Z" fill="#2f6aa3" />
        <path d="M-8 0Q0-5 8-4Q13-4 13 0Q9 4 1 4Q-5 4-8 0Z" fill="#cf3a26" />
        <path d="M9.5-3Q13-3.5 13.2 0L10 .5Z" fill="#f4eadb" />
        <path d="M12.5-2.5Q16-2 14 2Q13.5 0 12.3 0Z" fill="#211a17" />
      </svg>
      <svg className="home-wing" viewBox="-29 -24 48 32">
        <path d="M5-1Q2-14-10-22Q-13-10-5 1Z" fill="#2f6aa3" />
        <path d="M5-1Q2-11-6-16Q-8-7-4 1Z" fill="#f0b941" />
        <path d="M5-1Q3-7-3-10Q-5-4-3 1Z" fill="#cf3a26" />
      </svg>
    </span>
  );
}

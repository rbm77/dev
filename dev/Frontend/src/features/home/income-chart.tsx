"use client";

import { useState, type CSSProperties } from "react";
import type { MonthTotal } from "./data";
import { formatWholeMoney } from "./money";

const WIDTH = 320;
const HEIGHT = 110;
/** Room above the highest month. */
const TOP = 14;

/** Line of what was collected per month. The month under the cursor or the finger shows its amount. */
export function IncomeChart({ months }: { months: MonthTotal[] }) {
  const [active, setActive] = useState<number | null>(null);
  const highest = Math.max(...months.map((month) => month.amount), 1);
  const steps = months.length - 1;
  const heightOf = (amount: number) => HEIGHT - (amount / highest) * (HEIGHT - TOP);
  const line = months
    .map(({ amount }, index) => `${index ? "L" : "M"}${(index / steps) * WIDTH} ${heightOf(amount).toFixed(1)}`)
    .join("");

  const point = (event: React.PointerEvent<HTMLDivElement>) => {
    const { left, width } = event.currentTarget.getBoundingClientRect();
    setActive(Math.max(0, Math.min(steps, Math.round(((event.clientX - left) / width) * steps))));
  };

  const shown = months[active ?? steps];
  const place = {
    "--x": `${((active ?? steps) / steps) * 100}%`,
    "--y": `${(heightOf(shown.amount) / HEIGHT) * 100}%`,
  } as CSSProperties;

  return (
    <>
      <ul className="sr-only">
        {months.map(({ month, amount }) => (
          <li key={month}>
            {month}: {formatWholeMoney(amount)}
          </li>
        ))}
      </ul>
      <div aria-hidden>
        <div
          className="home-chart"
          data-active={active !== null || undefined}
          style={place}
          onPointerMove={point}
          onPointerDown={point}
          onPointerLeave={() => setActive(null)}
        >
          <svg viewBox={`0 0 ${WIDTH} ${HEIGHT}`} preserveAspectRatio="none">
            <path className="home-chart-area" d={`${line}V${HEIGHT}H0Z`} />
            <path className="home-chart-line" vectorEffect="non-scaling-stroke" d={line} />
          </svg>
          <span className="home-chart-rule" />
          <span className="home-chart-dot" />
          <span className="home-chart-label">
            {shown.month}: {formatWholeMoney(shown.amount)}
          </span>
        </div>
        <div className="mt-1.5 flex justify-between text-xs text-muted-foreground">
          {months.map(({ month }) => (
            <span key={month}>{month.slice(0, 3)}</span>
          ))}
        </div>
      </div>
    </>
  );
}

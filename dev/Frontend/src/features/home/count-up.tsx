import type { CSSProperties } from "react";
import { formatWholeMoney } from "./money";

/** Number that counts up from zero, in CSS: each group of three digits counts on its own. */
function Digits({ value }: { value: number }) {
  const groups = value.toLocaleString("en-US", { maximumFractionDigits: 0 }).split(",");
  return groups.map((group, index) => {
    const amount = Number(group);
    return (
      // Zeros on the left are fixed: "1 005" counts up in its 5.
      <span key={index} className="home-digits" data-inner={index > 0 || undefined}>
        {group.slice(0, group.length - String(amount).length)}
        <span className="home-count" style={{ "--count": amount } as CSSProperties} />
      </span>
    );
  });
}

export function CountUp({ value }: { value: number }) {
  return (
    <>
      <span className="sr-only">{value}</span>
      <span aria-hidden>
        <Digits value={value} />
      </span>
    </>
  );
}

export function MoneyCountUp({ value }: { value: number }) {
  return (
    <>
      <span className="sr-only">{formatWholeMoney(value)}</span>
      <span className="whitespace-nowrap" aria-hidden>
        {/* The strokes of the symbol run together in bold. */}
        <span className="font-normal">₡</span>
        <Digits value={value} />
      </span>
    </>
  );
}

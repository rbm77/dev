import { headers } from "next/headers";
import { dayPart, formatLongDate, greeting, todayIso } from "@/lib/dates";
import { Landscape } from "./landscape";

/** Date and greeting over the landscape of the time of day. */
export async function HomeHero({ name }: { name: string }) {
  const part = dayPart();
  const nonce = (await headers()).get("x-nonce") ?? undefined;
  return (
    <div className="home-hero" data-day-part={part}>
      <div className="home-hello home-enter">
        <p>{formatLongDate(todayIso())}</p>
        <h1>
          {greeting()}, {name}
        </h1>
      </div>
      <Landscape key={part} dayPart={part} nonce={nonce} />
    </div>
  );
}

import { Banknote, BusFront } from "lucide-react";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { formatLongDate, greeting, todayIso } from "@/lib/dates";
import { cn } from "@/lib/utils";

/** Stops of the route, as a percentage of its width. The bus has already passed the first ones. */
const STOPS = [
  { className: "left-[12%]", passed: true },
  { className: "left-[32%]", passed: true },
  { className: "left-[52%]", passed: true },
  { className: "left-[90%]", passed: false },
];

/** Welcome panel: greeting, date and the shortcut to register a payment. */
export function HomeHero({ username, canCreatePayment }: { username: string; canCreatePayment: boolean }) {
  return (
    <div className="relative mb-7 overflow-hidden rounded-2xl charcoal px-5 pt-5 pb-18 md:px-8 md:pt-7 md:pb-20 lg:mb-8">
      <div className="flex flex-wrap items-center justify-between gap-x-6 gap-y-4">
        <div className="min-w-0">
          <p className="text-sm text-muted-foreground">{formatLongDate(todayIso())}</p>
          <h1 className="mt-1 text-[1.625rem] leading-tight font-bold wrap-anywhere md:text-[2rem]">
            {greeting()}, {username}
          </h1>
        </div>
        {canCreatePayment && (
          <Button asChild variant="secondary" className="max-sm:w-full">
            <Link href="/payments/new">
              <Banknote aria-hidden />
              Registrar pago
            </Link>
          </Button>
        )}
      </div>
      <Route />
    </div>
  );
}

/** Decorative route: the bus travels it once when the page opens. */
function Route() {
  return (
    <div className="absolute inset-x-0 bottom-0 h-14" aria-hidden>
      <span className="absolute inset-x-0 bottom-5 h-0.5 bg-secondary" />
      <span className="home-route absolute bottom-5 left-0 h-0.5 w-[72%] bg-primary">
        <BusFront className="absolute -right-3.5 bottom-0.5 size-7" />
      </span>
      {STOPS.map((stop) => (
        <span
          key={stop.className}
          className={cn(
            "absolute bottom-4 size-2.5 rounded-full border-2 bg-background",
            stop.className,
            stop.passed ? "border-primary" : "border-border",
          )}
        />
      ))}
    </div>
  );
}

import { type CSSProperties } from "react";
import type { Metadata } from "next";
import { ArrowRight, Compass, HandCoins, Inbox, Route, Wrench, type LucideIcon } from "lucide-react";
import { EmptyState } from "@/components/shared/empty-state";
import Link from "@/components/shared/link";
import { buttonVariants } from "@/components/ui/button";
import { getPendingCounters, hasCounterPermissions, type Counter, type CounterKey } from "@/features/home/counters";
import { HomeHero } from "@/features/home/home-hero";
import { visibleNavGroups, type NavGroup } from "@/lib/navigation";
import { can, type Permission } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { cn } from "@/lib/utils";

export const metadata: Metadata = { title: "Inicio" };

// Same icons as their sections in the menu.
const COUNTER_ICONS: Record<CounterKey, LucideIcon> = {
  "payment-requests": Inbox,
  debtors: HandCoins,
  maintenances: Wrench,
  "custom-transports": Route,
};

/** The most frequent one, shown larger and with its action. */
const MAIN_COUNTER: CounterKey = "payment-requests";

// On phones the main card takes a full row and the others share the next one (two per row on very narrow phones).
const PENDING_LIST = "flex flex-wrap gap-2.5 md:flex-nowrap md:gap-4";
const PENDING_MAIN = "min-h-37 min-w-0 basis-full md:min-h-43 md:flex-[1.5_1_0%]";
const PENDING_ITEM = "min-h-25 min-w-0 flex-1 max-[379px]:basis-[40%] md:min-h-43";

const enterOrder = (order: number) => ({ "--order": order }) as CSSProperties;

export default async function HomePage() {
  const { username, permissions } = await verifySession();
  const groups = visibleNavGroups(permissions);

  return (
    <>
      <HomeHero username={username} canCreatePayment={can(permissions, "PAYMENT", "WRITE")} />

      {hasCounterPermissions(permissions) && (
        <section aria-labelledby="pending-title" className="mb-8 lg:mb-10">
          <h2 id="pending-title" className="mb-3 text-lg font-semibold">
            Pendientes
          </h2>
          <PendingCounters permissions={permissions} />
        </section>
      )}

      {groups.length === 0 ? (
        <EmptyState
          icon={Compass}
          title="Aún no tienes secciones asignadas"
          description="Tu rol no tiene permisos sobre ningún módulo. Comunícate con el administrador."
        />
      ) : (
        <section aria-labelledby="sections-title">
          <h2 id="sections-title" className="mb-3 text-lg font-semibold">
            Secciones
          </h2>
          <GroupCards groups={groups} />
          <GroupPanels groups={groups} />
        </section>
      )}
    </>
  );
}

/** Phones: one card per group. It opens the first section and the others are one tap away there. */
function GroupCards({ groups }: { groups: readonly NavGroup[] }) {
  return (
    <ul className="grid grid-cols-2 gap-2.5 md:hidden">
      {groups.map((group, index) => (
        <li key={group.id} className="home-enter" style={enterOrder(index + 3)}>
          <Link href={group.items[0].href} className="home-card block h-full p-3.5 active:scale-98">
            <CardIcon icon={group.icon} />
            <span className="mt-3 block font-heading font-semibold">{group.label}</span>
            <span className="block text-sm text-muted-foreground">
              {group.items.length === 1 ? "1 sección" : `${group.items.length} secciones`}
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

/** Tablets and computers: one card per group with all its sections. */
function GroupPanels({ groups }: { groups: readonly NavGroup[] }) {
  return (
    <div className="hidden gap-4 md:grid md:grid-cols-2 xl:grid-cols-3">
      {groups.map((group, index) => (
        <div key={group.id} className="home-enter" style={enterOrder(index + 3)}>
          <div className="home-card h-full p-4.5">
            <h3 className="mb-2.5 flex items-center gap-3 text-base font-semibold">
              <CardIcon icon={group.icon} />
              {group.label}
            </h3>
            <ul className="grid grid-cols-2 gap-x-3">
              {group.items.map((item) => (
                <li key={item.href}>
                  <Link
                    href={item.href}
                    className="flex min-h-11 items-center rounded-md text-sm leading-tight transition-colors hover:text-link focus-visible:-outline-offset-2 lg:min-h-9"
                  >
                    {item.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>
        </div>
      ))}
    </div>
  );
}

function CardIcon({ icon: Icon }: { icon: LucideIcon }) {
  return (
    <span className="flex size-10 shrink-0 items-center justify-center rounded-lg charcoal">
      <Icon className="size-5" aria-hidden />
    </span>
  );
}

async function PendingCounters({ permissions }: { permissions: Permission[] }) {
  const counters = await getPendingCounters(permissions);
  if (counters.length === 0) {
    return <p className="text-muted-foreground">No se pudieron cargar los pendientes. Recarga la página para intentarlo de nuevo.</p>;
  }

  return (
    <ul className={PENDING_LIST}>
      {counters.map((counter, index) => {
        const main = counter.key === MAIN_COUNTER;
        return (
          <li key={counter.key} className={cn("home-enter", main ? PENDING_MAIN : PENDING_ITEM)} style={enterOrder(index)}>
            <CounterCard counter={counter} main={main} />
          </li>
        );
      })}
    </ul>
  );
}

function CounterCard({ counter, main }: { counter: Counter; main: boolean }) {
  const Icon = COUNTER_ICONS[counter.key];
  return (
    <Link
      href={counter.href}
      className={cn("home-card flex h-full flex-col active:scale-98 md:p-4.5", main ? "p-4" : "p-2.5")}
    >
      <span className="flex items-start justify-between gap-1">
        <span
          className={cn(
            "font-heading leading-none font-bold tabular-nums",
            main ? "text-6xl" : "text-[1.75rem] md:text-4xl",
            counter.count === 0 && "font-medium text-muted-foreground",
          )}
        >
          <CountUp value={counter.count} />
        </span>
        {main ? (
          <CardIcon icon={Icon} />
        ) : (
          <span className="flex size-7 shrink-0 items-center justify-center rounded-lg bg-muted text-muted-foreground md:size-10">
            <Icon className="size-4 md:size-5" aria-hidden />
          </span>
        )}
      </span>
      <span className="mt-auto flex items-end justify-between gap-3 pt-3">
        <span className="min-w-0">
          <span
            className={cn(
              "block leading-snug font-semibold",
              !main && "text-xs md:text-base",
              counter.count === 0 && "text-muted-foreground",
            )}
          >
            {counter.label}
          </span>
          <span className={cn("text-[0.8125rem] leading-snug text-muted-foreground", main ? "block" : "hidden md:block")}>
            {counter.description}
          </span>
        </span>
        {/* The whole card is the link: this only looks like a button. */}
        {main && counter.count > 0 && (
          <span className={buttonVariants({ size: "sm" })} aria-hidden>
            Revisar
            <ArrowRight />
          </span>
        )}
      </span>
    </Link>
  );
}

/** Counts up from zero. From a thousand on, it is shown at once with its separator. */
function CountUp({ value }: { value: number }) {
  if (value >= 1000) {
    return value.toLocaleString("es-CR");
  }
  return (
    <>
      <span className="sr-only">{value}</span>
      <span className="home-count" style={{ "--count": value } as CSSProperties} aria-hidden />
    </>
  );
}

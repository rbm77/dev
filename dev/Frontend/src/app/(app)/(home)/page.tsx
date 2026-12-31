import { Suspense, type CSSProperties } from "react";
import type { Metadata } from "next";
import { ChevronRight, Compass, HandCoins, Inbox, Route, Wrench, type LucideIcon } from "lucide-react";
import { EmptyState } from "@/components/shared/empty-state";
import Link from "@/components/shared/link";
import { canSeeAgenda, canSeeIncome, visiblePending, type PendingKey } from "@/features/home/blocks";
import { CountUp, MoneyCountUp } from "@/features/home/count-up";
import {
  getAgenda,
  getMonthlyIncome,
  getPendingCards,
  type AgendaItem,
  type PendingCard,
} from "@/features/home/data";
import { HomeHero } from "@/features/home/home-hero";
import { HomeAgendaSkeleton, HomeIncomeSkeleton, HomePendingSkeleton } from "@/features/home/home-skeleton";
import { IncomeChart } from "@/features/home/income-chart";
import { MotionIcon } from "@/features/home/motion-icon";
import { PendingCarousel } from "@/features/home/pending-carousel";
import { getShortcuts, hasLongNames, type Shortcut } from "@/features/home/shortcuts";
import { getDisplayName } from "@/features/users/display-name";
import { formatWeekday } from "@/lib/dates";
import type { Permission } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { cn } from "@/lib/utils";

export const metadata: Metadata = { title: "Inicio" };

// Same icons as their sections in the menu.
const PENDING_ICONS: Record<PendingKey, LucideIcon> = {
  "payment-requests": Inbox,
  debtors: HandCoins,
  maintenances: Wrench,
  "custom-transports": Route,
};

const enterOrder = (order: number) => ({ "--order": order }) as CSSProperties;

/** The landscape and the shortcuts are shown at once; each block of data arrives on its own. */
export default async function HomePage() {
  const { permissions } = await verifySession();
  const { name } = await getDisplayName();
  const shortcuts = getShortcuts(permissions);
  const pendingCards = visiblePending(permissions).length;
  const showIncome = canSeeIncome(permissions);
  const showAgenda = canSeeAgenda(permissions);

  return (
    <div className="home">
      <HomeHero name={name} />
      <div className="home-sheet">
        {shortcuts.length > 0 ? (
          <Shortcuts shortcuts={shortcuts} />
        ) : (
          <EmptyState
            className="mt-6"
            icon={Compass}
            title="Aún no tienes secciones asignadas"
            description="Tu rol no tiene permisos sobre ningún módulo. Comunícate con el administrador."
          />
        )}

        {pendingCards > 0 && (
          <Suspense fallback={<HomePendingSkeleton cards={pendingCards} />}>
            <Pending permissions={permissions} />
          </Suspense>
        )}

        {(showIncome || showAgenda) && (
          <div className={cn("mt-6.5 grid gap-5", showIncome && showAgenda && "lg:grid-cols-[1.35fr_1fr]")}>
            {showIncome && (
              <Suspense fallback={<HomeIncomeSkeleton />}>
                <Income />
              </Suspense>
            )}
            {showAgenda && (
              <Suspense fallback={<HomeAgendaSkeleton />}>
                <Agenda permissions={permissions} />
              </Suspense>
            )}
          </div>
        )}
      </div>
    </div>
  );
}

function Shortcuts({ shortcuts }: { shortcuts: Shortcut[] }) {
  return (
    <nav aria-label="Accesos directos">
      <ul className="home-shortcuts" data-long-names={hasLongNames(shortcuts) || undefined}>
        {shortcuts.map(({ href, label, icon, main }, index) => (
          <li key={`${href} ${label}`} className="home-enter" style={enterOrder(index * 0.6)}>
            <Link href={href} className="home-shortcut" data-main={main || undefined}>
              <span className="home-circle">
                <MotionIcon icon={icon} />
              </span>
              <span className="home-shortcut-label">{label}</span>
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}

async function Pending({ permissions }: { permissions: Permission[] }) {
  const cards = await getPendingCards(permissions);
  if (cards.length === 0) {
    return (
      <section aria-labelledby="pending-title">
        <div className="home-heading">
          <h2 id="pending-title">Pendientes</h2>
        </div>
        <LoadFailed>No se pudieron cargar los pendientes.</LoadFailed>
      </section>
    );
  }

  return (
    <PendingCarousel count={cards.length}>
      {cards.map((card, index) => (
        <li key={card.key} className="home-enter" style={enterOrder(index + 1)}>
          {/* The first one stands out, whatever it is, when there is another one to compare with. */}
          <PendingLink card={card} main={index === 0 && cards.length > 1} />
        </li>
      ))}
    </PendingCarousel>
  );
}

function PendingLink({ card, main }: { card: PendingCard; main: boolean }) {
  return (
    <Link href={card.href} className="home-card" data-main={main || undefined}>
      <span className="flex items-start justify-between gap-1">
        <span className="home-number" data-digits={String(card.count).length} data-zero={card.count === 0 || undefined}>
          <CountUp value={card.count} />
        </span>
        <MotionIcon icon={PENDING_ICONS[card.key]} className="home-bubble" />
      </span>
      <span className="mt-auto pt-3 text-base leading-tight font-semibold">{card.label}</span>
      <span className="home-card-detail">{card.detail}</span>
    </Link>
  );
}

async function Income() {
  const months = await getMonthlyIncome();
  const total = months?.reduce((sum, month) => sum + month.amount, 0) ?? 0;
  return (
    <section aria-labelledby="income-title" className="home-panel">
      <h2 id="income-title" className="font-sans text-sm font-normal text-muted-foreground">
        Recaudado en los últimos 6 meses
      </h2>
      {months ? (
        <>
          <p className="font-heading text-[2rem] leading-tight font-bold tabular-nums">
            <MoneyCountUp value={Math.round(total)} />
          </p>
          {total > 0 ? (
            <IncomeChart months={months} />
          ) : (
            <p className="home-panel-note">Aquí se verá lo recaudado cada mes cuando se registren pagos.</p>
          )}
        </>
      ) : (
        <LoadFailed>No se pudo cargar lo recaudado.</LoadFailed>
      )}
    </section>
  );
}

async function Agenda({ permissions }: { permissions: Permission[] }) {
  const items = await getAgenda(permissions);
  return (
    <section aria-labelledby="agenda-title" className="home-panel" data-agenda>
      <h2 id="agenda-title" className="text-base font-semibold">
        Próximos días
      </h2>
      {!items && <LoadFailed>No se pudieron cargar los próximos días.</LoadFailed>}
      {items?.length === 0 && <p className="home-panel-note">No hay nada programado en los próximos 30 días.</p>}
      {items && items.length > 0 && (
        <ul className="mt-2 divide-y divide-skeleton">
          {items.map((item, index) => (
            <li key={item.key} className="home-enter" style={enterOrder(index + 3)}>
              <AgendaLink item={item} />
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function AgendaLink({ item }: { item: AgendaItem }) {
  return (
    <Link href={item.href} className="home-event">
      <time dateTime={item.date} className="home-circle">
        <span>
          {formatWeekday(item.date).slice(0, 3)}
          <b>{Number(item.date.slice(8))}</b>
        </span>
      </time>
      <span className="home-event-kind" data-kind={item.kind} />
      <span className="min-w-0">
        <span className="home-event-title">{item.title}</span>
        <span className="block text-sm text-muted-foreground">{item.detail}</span>
      </span>
      <ChevronRight className="home-event-arrow" aria-hidden />
    </Link>
  );
}

function LoadFailed({ children }: { children: string }) {
  return <p className="mt-2 text-muted-foreground">{children} Recarga la página para intentarlo de nuevo.</p>;
}

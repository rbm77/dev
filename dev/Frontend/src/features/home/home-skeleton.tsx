"use client";

import type { CSSProperties } from "react";
import { usePermissions } from "@/components/layout/permissions-provider";
import { Bone, Skeleton, TextBone, times } from "@/components/shared/skeletons";
import { dayPart } from "@/lib/dates";
import { cn } from "@/lib/utils";
import { canSeeAgenda, canSeeIncome, visiblePending } from "./blocks";
import { getShortcuts, hasLongNames } from "./shortcuts";

/*
 * Silhouettes of the home page. They have the blocks of each user and use the classes of the real
 * ones (home.css), so everything is already in its place when it arrives.
 */

export function HomeSkeleton() {
  const permissions = usePermissions();
  const shortcuts = getShortcuts(permissions);
  const pendingCards = visiblePending(permissions).length;
  const showIncome = canSeeIncome(permissions);
  const showAgenda = canSeeAgenda(permissions);

  return (
    // The silhouette hides what goes out of it: it is inside the area that takes the whole width.
    <div className="home">
      <Skeleton className="pointer-events-none">
        {/* The browser and the server could tell the time at both sides of the change of sky. */}
        <div className="home-hero" data-day-part={dayPart()} suppressHydrationWarning />
        <div className="home-sheet">
          <div className="home-shortcuts" data-long-names={hasLongNames(shortcuts) || undefined}>
            {shortcuts.map(({ href, label }) => (
              <div key={`${href} ${label}`} className="home-shortcut">
                <span className="home-circle bg-skeleton!" />
                {/* The name takes its real lines. */}
                <span className="home-shortcut-label">
                  <span className="rounded-md bg-skeleton box-decoration-clone text-transparent">{label}</span>
                </span>
              </div>
            ))}
          </div>
          {pendingCards > 0 && <PendingBones cards={pendingCards} />}
          {(showIncome || showAgenda) && (
            <div className={cn("mt-6.5 grid gap-5", showIncome && showAgenda && "lg:grid-cols-[1.35fr_1fr]")}>
              {showIncome && <IncomeBones />}
              {showAgenda && <AgendaBones />}
            </div>
          )}
        </div>
      </Skeleton>
    </div>
  );
}

function PendingBones({ cards }: { cards: number }) {
  return (
    <>
      <div className="home-heading">
        <h2>Pendientes</h2>
      </div>
      <div className="home-cards-frame overflow-hidden" data-slides={cards > 2 || undefined}>
        <div className="home-cards" style={{ "--cards": cards } as CSSProperties}>
          {times(cards).map((card) => (
            <div key={card}>
              <div className="home-card-place rounded-[20px] bg-skeleton" />
            </div>
          ))}
        </div>
      </div>
      {/* Place of the line that follows the cards. */}
      {cards > 2 && <div className="h-5 lg:hidden" />}
    </>
  );
}

function IncomeBones() {
  return (
    <div className="home-panel">
      <p className="text-sm text-muted-foreground">Recaudado en los últimos 6 meses</p>
      <TextBone className="text-[2rem] leading-tight" bone="h-7 w-44" />
      <Bone className="mt-9 h-27.5 lg:h-35" />
      <TextBone className="mt-1.5 text-xs" bone="h-3 w-full" />
    </div>
  );
}

function AgendaBones() {
  return (
    <div className="home-panel" data-agenda>
      <h2 className="text-base font-semibold">Próximos días</h2>
      <ul className="mt-2 divide-y divide-skeleton">
        {times(3).map((row) => (
          <li key={row}>
            <div className="home-event">
              <Bone className="size-14 shrink-0 rounded-full" />
              <div className="space-y-2">
                <Bone className="w-36" />
                <Bone className="h-3 w-24" />
              </div>
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Blocks of the home page, each one until its own data arrives. */
export function HomePendingSkeleton({ cards }: { cards: number }) {
  return (
    <Skeleton>
      <PendingBones cards={cards} />
    </Skeleton>
  );
}

export function HomeIncomeSkeleton() {
  return (
    <Skeleton>
      <IncomeBones />
    </Skeleton>
  );
}

export function HomeAgendaSkeleton() {
  return (
    <Skeleton>
      <AgendaBones />
    </Skeleton>
  );
}

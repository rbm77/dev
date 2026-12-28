import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { ChevronRight, Compass } from "lucide-react";
import { EmptyState } from "@/components/shared/empty-state";
import { PageHeader } from "@/components/shared/page-header";
import { getPendingCounters, hasCounterPermissions } from "@/features/home/counters";
import { PendingSkeleton } from "@/features/home/home-skeleton";
import { visibleNavGroups, type NavGroup } from "@/lib/navigation";
import type { Permission } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { cn } from "@/lib/utils";

export const metadata: Metadata = { title: "Inicio" };

export default async function HomePage() {
  const { username, permissions } = await verifySession();
  const groups = visibleNavGroups(permissions);

  return (
    <>
      <PageHeader title={`Hola, ${username}`} />

      {hasCounterPermissions(permissions) && (
        <section aria-labelledby="pending-title" className="mb-8 lg:mb-10">
          <h2 id="pending-title" className="mb-3 text-lg font-semibold">
            Pendientes
          </h2>
          <Suspense fallback={<PendingSkeleton />}>
            <PendingCounters permissions={permissions} />
          </Suspense>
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
          <GroupRows groups={groups} />
          <GroupColumns groups={groups} />
        </section>
      )}
    </>
  );
}

/** Phones: one row per group. It opens the first section and the others are one tap away there. */
function GroupRows({ groups }: { groups: readonly NavGroup[] }) {
  return (
    <ul className="divide-y overflow-hidden rounded-xl border bg-card md:hidden">
      {groups.map((group) => {
        const sections = group.items.map((item) => item.label).join(", ");
        return (
          <li key={group.id}>
            <Link
              href={group.items[0].href}
              className="flex min-h-16 items-center gap-3 px-4 py-2.5 focus-visible:-outline-offset-2 active:bg-accent"
            >
              <group.icon className="size-5 shrink-0 text-muted-foreground" aria-hidden />
              <span className="min-w-0 flex-1">
                <span className="block font-medium">{group.label}</span>
                {sections !== group.label && (
                  <span className="block truncate text-sm text-muted-foreground">{sections}</span>
                )}
              </span>
              <ChevronRight className="size-4 shrink-0 text-muted-foreground" aria-hidden />
            </Link>
          </li>
        );
      })}
    </ul>
  );
}

/** Tablets and computers: every section, in columns that balance themselves. */
function GroupColumns({ groups }: { groups: readonly NavGroup[] }) {
  return (
    <div className="hidden gap-x-10 md:block md:columns-2 xl:columns-3">
      {groups.map((group) => (
        <div key={group.id} className="break-inside-avoid pb-7">
          <h3 className="flex items-center gap-2.5 border-b pb-2 text-base font-semibold">
            <group.icon className="size-4 text-muted-foreground" aria-hidden />
            {group.label}
          </h3>
          <ul className="pt-1.5">
            {group.items.map((item) => (
              <li key={item.href}>
                <Link
                  href={item.href}
                  className="-mx-2 flex min-h-11 items-center rounded-md px-2 transition-colors hover:bg-accent focus-visible:-outline-offset-2 lg:min-h-9"
                >
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      ))}
    </div>
  );
}

async function PendingCounters({ permissions }: { permissions: Permission[] }) {
  const counters = await getPendingCounters(permissions);
  if (counters.length === 0) {
    return <p className="text-muted-foreground">No se pudieron cargar los pendientes. Recarga la página para intentarlo de nuevo.</p>;
  }

  return (
    <ul className="divide-y overflow-hidden rounded-xl border bg-card lg:flex lg:divide-x lg:divide-y-0">
      {counters.map((counter) => (
        <li key={counter.key} className="lg:flex-1">
          <Link
            href={counter.href}
            className="flex min-h-16 items-center gap-3 px-4 py-2.5 transition-colors hover:bg-accent focus-visible:-outline-offset-2 lg:h-full lg:min-h-33 lg:flex-col lg:items-start lg:gap-1 lg:p-5"
          >
            <span className="min-w-0 flex-1 lg:order-2 lg:flex-none">
              <span className="block leading-snug font-medium">{counter.label}</span>
              <span className="block text-sm text-muted-foreground">{counter.description}</span>
            </span>
            <span
              className={cn(
                "font-heading text-2xl font-bold tabular-nums lg:text-3xl",
                counter.count === 0 && "font-medium text-muted-foreground",
              )}
            >
              {counter.count.toLocaleString("es-CR")}
            </span>
            <ChevronRight className="size-4 shrink-0 text-muted-foreground lg:hidden" aria-hidden />
          </Link>
        </li>
      ))}
    </ul>
  );
}

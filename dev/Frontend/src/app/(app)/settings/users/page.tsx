import { Suspense } from "react";
import type { Metadata } from "next";
import { Users } from "lucide-react";
import { CreateButton } from "@/components/shared/create-button";
import { EntityList } from "@/components/shared/entity-list";
import { FilterBar } from "@/components/shared/filter-bar";
import { ListEmpty } from "@/components/shared/list-empty";
import { ResultsSkeleton } from "@/components/shared/list-skeleton";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { Pagination } from "@/components/shared/pagination";
import { ActiveBadge } from "@/components/shared/status-badge";
import { getRoleOptions, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { listUsers } from "@/features/users/api";
import { LIMITS } from "@/lib/db-limits";
import { ACTIVE_FILTER_OPTIONS, DEFAULT_SEARCH_BY, PERSON_SEARCH_FIELDS } from "@/lib/enums";
import { fullName } from "@/lib/format";
import { can } from "@/lib/permissions";
import {
  getBoolParam,
  getIdParam,
  getPage,
  getParam,
  getSearchBy,
  hasFilters,
  PAGE_SIZE,
  paramsKey,
  type SearchParams,
} from "@/lib/search-params";
import { verifySession } from "@/lib/session";

export const metadata: Metadata = { title: "Usuarios" };

const PATH = "/settings/users";
const FILTERS = ["search", "roleId", "isActive"];

export default async function UsersPage({ searchParams }: PageProps<"/settings/users">) {
  const session = await verifySession();
  if (!can(session.permissions, "USER", "READ")) {
    return <NoAccess />;
  }
  const params = await searchParams;
  const roleOptions = await getRoleOptions();

  return (
    <>
      <PageHeader
        title="Usuarios"
        description="Personas con acceso al sistema."
        actions={can(session.permissions, "USER", "WRITE") && <CreateButton href="/settings/users/new" label="Nuevo usuario" />}
      />
      <FilterBar
        fields={[
          {
            type: "search",
            name: "search",
            label: "Buscar usuario",
            maxLength: LIMITS.search.text,
            by: { name: "searchBy", options: PERSON_SEARCH_FIELDS, defaultValue: DEFAULT_SEARCH_BY.users },
          },
          { type: "select", name: "roleId", label: "Rol", options: roleOptions },
          { type: "select", name: "isActive", label: "Estado", options: ACTIVE_FILTER_OPTIONS },
        ]}
      />
      <Suspense key={paramsKey(params)} fallback={<ResultsSkeleton />}>
        <UsersResults params={params} />
      </Suspense>
    </>
  );
}

async function UsersResults({ params }: { params: SearchParams }) {
  const page = getPage(params);
  const [data, roles] = await Promise.all([
    listUsers({
      search: getParam(params, "search", LIMITS.search.text),
      searchBy: getSearchBy(params, PERSON_SEARCH_FIELDS, DEFAULT_SEARCH_BY.users),
      roleId: getIdParam(params, "roleId"),
      isActive: getBoolParam(params, "isActive"),
      page,
      pageSize: PAGE_SIZE,
    }),
    getRoleOptions().then(toLabelMap),
  ]);

  return (
    <>
      <EntityList
        rows={data.items}
        rowKey={(user) => user.id}
        rowHref={(user) => `${PATH}/${user.id}`}
        caption="Usuarios"
        columns={[
          { key: "name", header: "Nombre", primary: true, cell: (user) => fullName(user.name, user.lastName) },
          { key: "role", mobile: "plain", header: "Rol", cell: (user) => labelOf(roles, user.roleId) },
          { key: "username", header: "Usuario", cell: (user) => user.username ?? "—" },
          { key: "identity", hideOnMobile: true, header: "Identificación", cell: (user) => user.identityDocument ?? "—" },
          { key: "status", mobile: "aside", header: "Estado", cell: (user) => <ActiveBadge active={user.isActive} /> },
        ]}
        empty={<ListEmpty filtered={hasFilters(params, FILTERS)} icon={Users} noun="usuarios registrados" />}
      />
      <Pagination page={page} pageSize={PAGE_SIZE} totalCount={data.totalCount} pathname={PATH} searchParams={params} />
    </>
  );
}

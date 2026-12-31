"use client";

import { useSearchParams } from "next/navigation";
import { usePermissions } from "@/components/layout/permissions-provider";
import { useNavigationTarget } from "@/components/shared/navigation";
import { TabLinks } from "@/components/shared/tab-links";
import { exemptionTabs } from "../tabs";

/** Tabs between both lists of exemptions, which keep the student chosen. */
export function ExemptionTabs() {
  // In the silhouette the address is still the previous one.
  const searchParams = useSearchParams();
  const studentId = (useNavigationTarget()?.searchParams ?? searchParams).get("studentId");
  const tabs = exemptionTabs(usePermissions(), studentId);
  if (tabs.length < 2) return null;

  return (
    // On phones both lists are already in the section links of the header, but those drop the student filter.
    <div className={studentId ? undefined : "max-lg:hidden"}>
      <TabLinks tabs={tabs} label="Tipos de exención" />
    </div>
  );
}

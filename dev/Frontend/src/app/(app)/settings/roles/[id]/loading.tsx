import { ListContentSkeleton, PageSkeleton, TextLines, TitleBone } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <PageSkeleton
      title={<TitleBone />}
      description="Lo que pueden ver y modificar los usuarios con este rol."
      backHref="/settings/roles"
      backLabel="Roles y permisos"
    >
      <TextLines count={6} className="mb-6 md:*:nth-[n+4]:hidden" />
      <ListContentSkeleton rows={7} details={false} />
    </PageSkeleton>
  );
}

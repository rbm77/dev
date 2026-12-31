import { ChevronLeft } from "lucide-react";
import { SectionNav } from "@/components/layout/section-nav";
import Link from "@/components/shared/link";

type PageHeaderProps = {
  title: React.ReactNode;
  description?: React.ReactNode;
  /** Shows a back link above the title (detail and form pages). */
  backHref?: string;
  backLabel?: string;
  actions?: React.ReactNode;
};

export function PageHeader({ title, description, backHref, backLabel = "Volver", actions }: PageHeaderProps) {
  return (
    <>
      <div className="mb-5 flex flex-wrap items-end justify-between gap-x-4 gap-y-3 lg:mb-6">
        <div className="min-w-0 flex-1 basis-48">
          {backHref && (
            <Link
              href={backHref}
              className="-mt-2 -ml-1 mb-1 inline-flex min-h-11 items-center gap-1 rounded-md px-1 text-sm text-muted-foreground hover:text-foreground md:mt-0 md:min-h-8"
            >
              <ChevronLeft className="size-4" aria-hidden />
              {backLabel}
            </Link>
          )}
          <h1 className="text-2xl leading-tight font-bold text-balance lg:text-[1.75rem]">{title}</h1>
          {description && <p className="mt-1 max-w-prose text-base text-pretty text-muted-foreground">{description}</p>}
        </div>
        {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
      </div>
      {!backHref && <SectionNav />}
    </>
  );
}

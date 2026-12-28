import type { LucideIcon } from "lucide-react";
import { Brand } from "./brand";

type SystemMessageProps = {
  icon: LucideIcon;
  title: string;
  description: string;
  action: React.ReactNode;
};

/** Message that replaces a whole page (error, no access, not found, offline), always with a way out. */
export function SystemMessage({ icon: Icon, title, description, action }: SystemMessageProps) {
  return (
    <div className="mx-auto flex w-full max-w-md flex-col items-center py-12 text-center lg:py-20">
      <Icon className="mb-5 size-10 text-muted-foreground" strokeWidth={1.5} aria-hidden />
      <h1 className="text-2xl leading-tight font-bold text-balance">{title}</h1>
      <p className="mt-2 text-base text-pretty text-muted-foreground">{description}</p>
      <div className="mt-6 flex w-full flex-col gap-2 sm:w-auto sm:flex-row">{action}</div>
    </div>
  );
}

/** Same message for the pages outside the app layout, with the charcoal bar on top. */
export function SystemPage(props: SystemMessageProps) {
  return (
    <div className="flex min-h-dvh flex-col">
      <header className="charcoal pt-[env(safe-area-inset-top)]">
        <div className="flex h-14 items-center px-4 lg:h-16 lg:px-8">
          <Brand />
        </div>
      </header>
      <main className="flex flex-1 flex-col justify-center px-4 pb-14">
        <SystemMessage {...props} />
      </main>
    </div>
  );
}

import { BrandMark } from "@/components/shared/brand";

/**
 * Access pages: charcoal band with the brand and the form card resting on it.
 * The form sits near the top so it stays visible with the phone keyboard open.
 */
export default function AuthLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <div className="flex min-h-dvh flex-col">
      <header className="charcoal px-4 pt-[env(safe-area-inset-top)]">
        <div className="mx-auto flex w-full max-w-md items-center gap-3.5 pt-8 pb-20 md:justify-center md:pt-16 md:pb-28">
          <BrandMark className="size-12 [&>svg]:size-7" />
          <div>
            <p className="font-heading text-2xl leading-tight font-bold">Buslogix</p>
            <p className="text-sm text-muted-foreground">Gestión de transporte escolar</p>
          </div>
        </div>
      </header>
      <main className="mx-auto -mt-12 w-full max-w-md px-4 pb-[calc(2rem+env(safe-area-inset-bottom))] md:-mt-16">
        {children}
      </main>
    </div>
  );
}

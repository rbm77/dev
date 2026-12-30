import { cn } from "@/lib/utils";

type ActionBarProps = {
  children: React.ReactNode;
  /** Large screens, where the bar goes back to the page flow. */
  className?: string;
  /** Height reserved in the page, so the end of the content is not left behind the bar. */
  spacerClassName?: string;
};

/**
 * Main actions of a page. Up to tablets it is fixed right above the bottom
 * navigation, in the same place whatever the scroll or the length of the page.
 */
export function ActionBar({ children, className, spacerClassName }: ActionBarProps) {
  return (
    <>
      <div aria-hidden className={cn("h-17 shrink-0 lg:hidden print:hidden", spacerClassName)} />
      <div
        className={cn(
          "fixed inset-x-0 bottom-[calc(4rem+env(safe-area-inset-bottom))] z-20 flex gap-2 border-t bg-background px-4 py-3 sm:justify-end lg:px-0 print:hidden",
          className,
        )}
      >
        {children}
      </div>
    </>
  );
}

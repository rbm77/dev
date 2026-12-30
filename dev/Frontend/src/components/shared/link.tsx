"use client";

import NextLink from "next/link";
import { useAppRouter } from "./busy";

type LinkProps = Omit<React.ComponentProps<typeof NextLink>, "href" | "onNavigate"> & { href: string };

/** Link of the application: opens the page behind the waiting screen. Use it instead of next/link. */
export default function Link({ href, replace, scroll, ...props }: LinkProps) {
  const router = useAppRouter();

  return (
    <NextLink
      {...props}
      href={href}
      replace={replace}
      scroll={scroll}
      // Not called when the link opens in another tab.
      onNavigate={(event) => {
        event.preventDefault();
        router[replace ? "replace" : "push"](href, { scroll });
      }}
    />
  );
}

import { createLucideIcon } from "lucide-react";

/** Receipt with the sign of the colón: the one of lucide has a dollar. Same outline and stroke. */
export const ReceiptColon = createLucideIcon("receipt-colon", [
  [
    "path",
    {
      d: "M4 3a1 1 0 0 1 1-1 1.3 1.3 0 0 1 .7.2l.933.6a1.3 1.3 0 0 0 1.4 0l.934-.6a1.3 1.3 0 0 1 1.4 0l.933.6a1.3 1.3 0 0 0 1.4 0l.933-.6a1.3 1.3 0 0 1 1.4 0l.934.6a1.3 1.3 0 0 0 1.4 0l.933-.6A1.3 1.3 0 0 1 19 2a1 1 0 0 1 1 1v18a1 1 0 0 1-1 1 1.3 1.3 0 0 1-.7-.2l-.933-.6a1.3 1.3 0 0 0-1.4 0l-.934.6a1.3 1.3 0 0 1-1.4 0l-.933-.6a1.3 1.3 0 0 0-1.4 0l-.933.6a1.3 1.3 0 0 1-1.4 0l-.934-.6a1.3 1.3 0 0 0-1.4 0l-.933.6a1.3 1.3 0 0 1-.7.2 1 1 0 0 1-1-1z",
      key: "outline",
    },
  ],
  ["path", { d: "M15.8 9.6a4 4 0 1 0 0 4.8", key: "letter" }],
  ["path", { d: "m11.6 6-.4 2", key: "top-left" }],
  ["path", { d: "m14.6 6-.5 2.2", key: "top-right" }],
  ["path", { d: "m10.6 16-.4 2", key: "bottom-left" }],
  ["path", { d: "m13.6 15.9-.4 2.1", key: "bottom-right" }],
]);

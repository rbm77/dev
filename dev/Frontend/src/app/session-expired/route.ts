import { NextResponse } from "next/server";
import { SESSION_COOKIE, SESSION_COOKIE_OPTIONS } from "@/lib/session-cookie";

// Reached when the API rejects the token (401) or the cookie is unusable:
// clears the session cookie and sends the user to sign in again.
export function GET() {
  // Relative: behind another address, like the one of the computer on the network, `request.url` says localhost.
  const response = new NextResponse(null, { status: 307, headers: { Location: "/login?expired=1" } });
  response.cookies.set(SESSION_COOKIE, "", { ...SESSION_COOKIE_OPTIONS, maxAge: 0 });
  return response;
}

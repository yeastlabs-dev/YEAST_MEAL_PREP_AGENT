import { NextResponse, type NextRequest } from "next/server";
import { createSupabaseRouteClient, type CookieToSet } from "@/lib/supabase/server";

export async function POST(req: NextRequest) {
  const { supabase, cookiesToSet } = await createSupabaseRouteClient(req);

  const { error } = await supabase.auth.signOut();
  if (error) {
    const res = NextResponse.json({ error: error.message }, { status: 400 });
    cookiesToSet.forEach((c: CookieToSet) => res.cookies.set(c.name, c.value, c.options));
    return res;
  }

  const res = NextResponse.json({ ok: true }, { status: 200 });
  cookiesToSet.forEach((c: CookieToSet) => res.cookies.set(c.name, c.value, c.options));
  return res;
}
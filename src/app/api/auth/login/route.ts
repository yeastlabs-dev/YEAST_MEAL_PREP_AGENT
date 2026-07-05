import { NextResponse, type NextRequest } from "next/server";
import { createSupabaseRouteClient } from "@/lib/supabase/server";

export async function POST(req: NextRequest) {
  const { supabase, cookiesToSet } = await createSupabaseRouteClient(req);

  const body = await req.json().catch(() => ({}));
  const email = typeof body?.email === "string" ? body.email.trim() : "";
  const password = typeof body?.password === "string" ? body.password : "";

  if (!email || !password) {
    return NextResponse.json({ error: "Missing email or password" }, { status: 400 });
  }

  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) {
    const res = NextResponse.json({ error: error.message }, { status: 401 });
    cookiesToSet.forEach((c) => res.cookies.set(c.name, c.value, c.options));
    return res;
  }

  const res = NextResponse.json({ user_id: data.user?.id }, { status: 200 });
  cookiesToSet.forEach((c) => res.cookies.set(c.name, c.value, c.options));
  return res;
}
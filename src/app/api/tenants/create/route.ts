import { NextResponse, type NextRequest } from "next/server";
import { createSupabaseRouteClient } from "@/lib/supabase/server";

export async function POST(req: NextRequest) {
  const { supabase, cookiesToSet } = await createSupabaseRouteClient(req);

  const body = await req.json().catch(() => ({}));
  const name =
    typeof body?.name === "string" && body.name.trim() ? body.name.trim() : "New Tenant";

  const { data: authData, error: authError } = await supabase.auth.getUser();
  if (authError || !authData?.user) {
    const res = NextResponse.json({ error: "Not authenticated" }, { status: 401 });
    cookiesToSet.forEach((c) => res.cookies.set(c.name, c.value, c.options));
    return res;
  }

  const { data, error } = await supabase.rpc("create_tenant", { _name: name });
  if (error) {
    const res = NextResponse.json({ error: error.message }, { status: 400 });
    cookiesToSet.forEach((c) => res.cookies.set(c.name, c.value, c.options));
    return res;
  }

  const res = NextResponse.json({ tenant_id: data }, { status: 200 });
  cookiesToSet.forEach((c) => res.cookies.set(c.name, c.value, c.options));
  return res;
}
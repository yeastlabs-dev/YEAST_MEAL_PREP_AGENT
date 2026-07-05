import { createClient } from "@/lib/supabase/server";

export default async function AppHomePage() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getUser();

  return (
    <div className="space-y-2">
      <h1 className="text-2xl font-bold">Admin</h1>
      <p className="text-muted-foreground">
        Logged in as: <span className="font-mono">{data.user?.email}</span>
      </p>
    </div>
  );
}
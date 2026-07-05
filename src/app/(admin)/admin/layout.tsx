import Link from "next/link";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

import { Button } from "@/components/ui/button";

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const supabase = await createClient();
  const { data } = await supabase.auth.getUser();

  if (!data.user) {
    redirect("/login?next=/app");
  }

  return (
    <div className="min-h-screen">
      <header className="border-b">
        <div className="mx-auto max-w-5xl px-4 py-3 flex items-center gap-3">
          <div className="font-semibold">Meal Prep Admin</div>

          <nav className="flex items-center gap-2 text-sm">
            <Link href="/app" className="underline-offset-4 hover:underline">
              Home
            </Link>
            <Link href="/app/categories" className="underline-offset-4 hover:underline">
              Categories
            </Link>
            <Link href="/app/ingredients" className="underline-offset-4 hover:underline">
              Ingredients
            </Link>
            <Link href="/app/recipes" className="underline-offset-4 hover:underline">
              Recipes
            </Link>
          </nav>

          <form action="/auth/signout" method="post" className="ml-auto">
            <Button type="submit" variant="outline" size="sm">
              Sign out
            </Button>
          </form>
        </div>
      </header>

      <main className="mx-auto max-w-5xl px-4 py-6">{children}</main>
    </div>
  );
}
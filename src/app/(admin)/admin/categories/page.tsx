import { createClient } from "@/lib/supabase/server";
import { createCategory, deleteCategory } from "./actions";

export default async function CategoriesPage() {
  const supabase = await createClient();

  const { data: categories, error } = await supabase
    .from("ingredient_categories")
    .select("id, code, name_en, name_cs, created_at")
    .order("name_en", { ascending: true });

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Ingredient Categories</h1>
        <p className="text-muted-foreground">Global list used to classify ingredients.</p>
      </div>

      <section className="rounded-lg border p-4 space-y-3">
        <h2 className="font-semibold">Create category</h2>

        <form action={createCategory} className="grid gap-3 md:grid-cols-4">
          <div className="space-y-1">
            <label className="text-sm font-medium">Code</label>
            <input
              name="code"
              placeholder="e.g. protein"
              className="w-full rounded-md border px-3 py-2 text-sm"
              required
            />
          </div>

          <div className="space-y-1">
            <label className="text-sm font-medium">Name (EN)</label>
            <input
              name="name_en"
              placeholder="Protein"
              className="w-full rounded-md border px-3 py-2 text-sm"
              required
            />
          </div>

          <div className="space-y-1">
            <label className="text-sm font-medium">Name (CS)</label>
            <input
              name="name_cs"
              placeholder="Bílkoviny"
              className="w-full rounded-md border px-3 py-2 text-sm"
              required
            />
          </div>

          <div className="flex items-end">
            <button className="rounded-md border px-3 py-2 text-sm hover:bg-accent">
              Create
            </button>
          </div>
        </form>

        <p className="text-xs text-muted-foreground">
          Pokud ti to bude házet “permission denied”, je to správně: RLS tě nepustí bez role/policy.
          (UI necháváme “tenké”, práva řídí DB.)
        </p>
      </section>

      <section className="rounded-lg border">
        <div className="border-b px-4 py-3 flex items-center justify-between">
          <h2 className="font-semibold">Existing categories</h2>
          {error ? <span className="text-sm text-red-600">{error.message}</span> : null}
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead className="bg-muted/50">
              <tr className="text-left">
                <th className="px-4 py-2">Code</th>
                <th className="px-4 py-2">EN</th>
                <th className="px-4 py-2">CS</th>
                <th className="px-4 py-2 w-24">Actions</th>
              </tr>
            </thead>
            <tbody>
              {(categories ?? []).map((c) => (
                <tr key={c.id} className="border-t">
                  <td className="px-4 py-2 font-mono">{c.code}</td>
                  <td className="px-4 py-2">{c.name_en}</td>
                  <td className="px-4 py-2">{c.name_cs}</td>
                  <td className="px-4 py-2">
                    <form action={deleteCategory}>
                      <input type="hidden" name="id" value={c.id} />
                      <button
                        className="rounded-md border px-2 py-1 text-xs hover:bg-accent"
                        title="Delete"
                      >
                        Delete
                      </button>
                    </form>
                  </td>
                </tr>
              ))}

              {categories?.length === 0 ? (
                <tr>
                  <td className="px-4 py-6 text-muted-foreground" colSpan={4}>
                    No categories yet.
                  </td>
                </tr>
              ) : null}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

function normalizeText(value: string) {
  return value.trim();
}

export async function createCategory(formData: FormData): Promise<void> {
  const code = normalizeText(String(formData.get("code") ?? ""));
  const nameEn = normalizeText(String(formData.get("name_en") ?? ""));
  const nameCs = normalizeText(String(formData.get("name_cs") ?? ""));

  if (!code || !nameEn || !nameCs) {
    redirect("/app/categories?error=All%20fields%20are%20required.");
  }

  const supabase = await createClient();

  const { error } = await supabase.from("ingredient_categories").insert({
    code,
    name_en: nameEn,
    name_cs: nameCs,
  });

  if (error) {
    redirect(`/app/categories?error=${encodeURIComponent(error.message)}`);
  }

  revalidatePath("/app/categories");
  redirect("/app/categories?success=1");
}

export async function deleteCategory(formData: FormData): Promise<void> {
  const id = String(formData.get("id") ?? "");
  if (!id) redirect("/app/categories?error=Missing%20id.");

  const supabase = await createClient();

  const { error } = await supabase
    .from("ingredient_categories")
    .delete()
    .eq("id", id);

  if (error) {
    redirect(`/app/categories?error=${encodeURIComponent(error.message)}`);
  }

  revalidatePath("/app/categories");
  redirect("/app/categories?success=1");
}
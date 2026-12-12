import type { Tables } from "@/integrations/supabase/types";

export const STORE_ADMIN_EMAIL = "adarsh662007@gmail.com";

export type StoreBook = Pick<
  Tables<"books">,
  "id" | "title" | "description" | "category" | "price_cents" | "page_count" | "cover_image_paths"
>;

export type ManagedBook = Tables<"books">;
export type StoreOrder = Tables<"orders">;
export type StoreOrderItem = Tables<"order_items">;

export function isStoreAdminEmail(email: string | null | undefined): boolean {
  return email?.trim().toLowerCase() === STORE_ADMIN_EMAIL;
}

export function formatPrice(priceCents: number): string {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 2,
  }).format(priceCents / 100);
}

export function parsePriceInput(value: string): number | null {
  const amount = Number(value);
  if (!Number.isFinite(amount) || amount < 0) return null;
  return Math.round((amount + Number.EPSILON) * 100);
}

export function publicCoverUrl(path: string | null | undefined): string | null {
  const baseUrl = import.meta.env.VITE_SUPABASE_URL;
  if (!path || !baseUrl) return null;
  const encodedPath = path.split("/").map(encodeURIComponent).join("/");
  return `${baseUrl.replace(/\/$/, "")}/storage/v1/object/public/ebook-covers/${encodedPath}`;
}
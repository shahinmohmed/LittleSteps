import { createClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
export const isSupabaseConfigured = Boolean(url && key && !url.includes("your-project"));
export const supabase = isSupabaseConfigured ? createClient(url!, key!, { auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true } }) : null;

export type Baby = { id: string; name: string; date_of_birth: string; time_of_birth?: string | null; sex?: string | null; birth_weight_kg?: number | null; birth_height_cm?: number | null; photo_path?: string | null };
export type LogType = "growth_records" | "feeding_records" | "diaper_records" | "sleep_records" | "purchases" | "health_records" | "vaccinations" | "appointments" | "milestones" | "diary_entries";

export function ageLabel(dob: string, now = new Date()) {
  const birth = new Date(`${dob}T12:00:00`);
  const days = Math.max(0, Math.floor((new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime() - new Date(birth.getFullYear(), birth.getMonth(), birth.getDate()).getTime()) / 86400000));
  const months = (now.getFullYear() - birth.getFullYear()) * 12 + now.getMonth() - birth.getMonth() - (now.getDate() < birth.getDate() ? 1 : 0);
  const years = Math.floor(Math.max(0, months) / 12); const remainder = Math.max(0, months) % 12;
  return { days, weeks: Math.floor(days / 7), months: Math.max(0, months), label: years ? `${years}y ${remainder}m` : months ? `${months} month${months === 1 ? "" : "s"}` : `${days} day${days === 1 ? "" : "s"}` };
}

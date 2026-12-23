/* LXPHERE Cloud — shared Supabase configuration
 * Browser-safe publishable key only. Never place a service_role/secret key here.
 */
(function () {
  "use strict";

  const SUPABASE_URL = "https://biidnhrdkyetgpdcohfd.supabase.co";
  const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_8DAGnSzknXfx3fzL-no5Ew_kr8uBwHx";

  if (!window.supabase || typeof window.supabase.createClient !== "function") {
    console.error("LXPHERE Cloud: Supabase JS SDK did not load.");
    return;
  }

  if (!window.lxphereSupabase) {
    window.lxphereSupabase = window.supabase.createClient(
      SUPABASE_URL,
      SUPABASE_PUBLISHABLE_KEY,
      {
        auth: {
          persistSession: true,
          autoRefreshToken: true,
          detectSessionInUrl: true
        }
      }
    );
  }

  // Backward-compatible global for pages that expect supabaseClient.
  window.supabaseClient = window.lxphereSupabase;
})();

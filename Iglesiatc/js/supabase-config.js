
const SUPABASE_URL =
    "https://oopyliantdhzvvkoxaki.supabase.co";

const SUPABASE_KEY =
    "sb_publishable_X9eJBZhZ4ZFrNhRYaLAa7A_ZNukyZiZ";

const supabaseClient = window.supabase.createClient(
    SUPABASE_URL,
    SUPABASE_KEY,
    {
        auth: {
            persistSession: true,
            autoRefreshToken: true,
            detectSessionInUrl: true
        }
    }
);

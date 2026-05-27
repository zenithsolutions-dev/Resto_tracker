// Template only. For local dev:
//   1. Copy this file to config.js (gitignored)
//   2. Replace REPLACE_ME values with your Supabase project keys
//
// For Vercel deploys, config.js is generated at build time by build.mjs
// from the SUPABASE_URL / SUPABASE_ANON_KEY / DEFAULT_RESTAURANT env vars.
window.RESTO_CONFIG = {
  SUPABASE_URL:       "REPLACE_ME",  // e.g. https://abcxyz.supabase.co
  SUPABASE_ANON_KEY:  "REPLACE_ME",  // long eyJ... string
  DEFAULT_RESTAURANT: "milano-pizzeria",  // or null to show the restaurant picker
};

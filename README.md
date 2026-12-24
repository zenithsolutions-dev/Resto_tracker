# Resto Tracker

Multi-tenant restaurant inventory PWA. One row per item with three fields:

| Have | Must have | Order |
|------|-----------|-------|
| What you counted on the shelf | Your par level / target | Auto = `must_have − have`. Editable per item. |

Categories per restaurant (default: Fridge, Freezer, Dry, Drinks, Baking, Cleaning).
Multi-device live sync via Supabase Realtime — count on one tablet, see the
update on another in under a second.

## Auth model

- **Counts** (have / must-have / order) — open. Anyone with the URL can update
  inventory counts from any tablet, no PIN needed. This is what staff do daily.
- **Add / delete items** — gated by an admin PIN (default `1234`, change it).
  Tapping **Edit** in the header prompts for the PIN; once entered it's
  cached for the browser tab. After 10 wrong PINs, every PIN is refused for up
  to 15 minutes; counting still works.

Change the PIN any time:
```sql
update app_settings set value = '5678' where key = 'admin_pin';
```
Use 8 digits: the default is public in this repo.

Counts being open is intentional (zero-friction kitchen flow). If you want
to lock everything down, enable [Vercel Deployment Protection][dp] on top.

[dp]: https://vercel.com/docs/security/deployment-protection

## Setup

### 1. Create a Supabase project (~5 min)
- https://supabase.com/dashboard → **New project**
- Region: closest to your restaurants
- Generate any DB password (you won't need it)

### 2. Run the schema
- Supabase dashboard → **SQL Editor** → New query
- Paste all of `supabase-schema.sql` → **Run**
- Creates tables, RLS policies, realtime, and seeds Milano Pizzeria with the 6 default categories

### 3. Wire the frontend

Supabase → **Settings → API**, copy:
- **Project URL** (e.g. `https://abcxyz.supabase.co`)
- **anon public** key (long `eyJ...` string)

**Local dev** — copy the template and edit:
```powershell
Copy-Item config.example.js config.js
# then open config.js and replace REPLACE_ME with your keys
```
`config.js` is gitignored — your keys never get committed.

**Vercel deploys** — keys come from env vars at build time. In the Vercel
dashboard → Project → **Settings → Environment Variables**, add:

| Name | Value |
|------|-------|
| `SUPABASE_URL` | your project URL |
| `SUPABASE_ANON_KEY` | your anon key |
| `DEFAULT_RESTAURANT` | `milano-pizzeria` (or leave unset to show the picker) |

On every deploy, `build.mjs` writes `config.js` from those env vars.

### 4. Deploy to Vercel
```powershell
vercel link
vercel --prod
```
Vercel detects `vercel.json`, runs `node build.mjs`, then deploys the
static files. If the env vars are missing the build fails loudly — no
silent broken deploys.

## Adding items

Two ways:

**Option A — Supabase Table Editor (no SQL):**
1. Dashboard → **Table Editor → items**
2. Click **+ Insert** → fill `restaurant_id`, `category_id` (pick from dropdown), `name`, optional `unit`
3. A `stock` row is auto-created by trigger

**Option B — SQL (faster for bulk):**
```sql
-- Insert by category slug (no need to look up the UUID)
with cat as (
  select id from categories
   where restaurant_id = 'milano-pizzeria' and slug = 'fridge'
)
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, name, unit, row_number() over ()
from cat,
     (values
       ('Tomato sauce', '2L'),
       ('Mozzarella',   'kg'),
       ('Pepperoni',    'kg')
     ) as v(name, unit);
```

## Adding a new restaurant

```sql
insert into restaurants (id, name) values ('als-drivein', 'Al''s Drive-In');
insert into categories (restaurant_id, slug, name, sort_order) values
  ('als-drivein', 'fridge',   'Fridge',   1),
  ('als-drivein', 'freezer',  'Freezer',  2),
  ('als-drivein', 'dry',      'Dry',      3),
  ('als-drivein', 'drinks',   'Drinks',   4),
  ('als-drivein', 'baking',   'Baking',   5),
  ('als-drivein', 'cleaning', 'Cleaning', 6);
```

Then either unset `DEFAULT_RESTAURANT` in `config.js` to show the picker,
or visit `?r=als-drivein` directly.

## Installing on a tablet

1. Open the deployed URL in Chrome on the tablet
2. Chrome ⋮ → **Install app**
3. Launch from the home-screen icon

## Repo layout

- `index.html` — single-page app: router (`?r=...&c=...`), three views, realtime
- `config.js` — Supabase URL + anon key + default restaurant
- `supabase-schema.sql` — tables, RLS, triggers, realtime, seed
- `supabase-migrate-lock-stock-and-pin.sql` — run once on a database made before it
- `test-db-rules.sql` — checks both rules on a throwaway local Postgres
- `manifest.json`, `sw.js`, `icon.svg` — PWA shell

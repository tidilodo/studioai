-- Restrict the shared astronomical calendar to signed-in application users.
-- The calendar route uses the authenticated server client; the protected content API
-- reads with service_role, which bypasses RLS.

BEGIN;

ALTER TABLE public.astro_events ENABLE ROW LEVEL SECURITY;

-- Remove policies from the older security script if it was applied in another environment.
DROP POLICY IF EXISTS "Anyone can read astro events" ON public.astro_events;
DROP POLICY IF EXISTS "Service role can manage astro events" ON public.astro_events;
DROP POLICY IF EXISTS "Service role can update astro events" ON public.astro_events;
DROP POLICY IF EXISTS "Service role can delete astro events" ON public.astro_events;
DROP POLICY IF EXISTS "astro_events_select_authenticated" ON public.astro_events;

-- RLS does not cover TRUNCATE; retain only the privileges the application needs.
REVOKE ALL PRIVILEGES ON TABLE public.astro_events FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.astro_events TO authenticated;

CREATE POLICY "astro_events_select_authenticated"
  ON public.astro_events
  FOR SELECT
  TO authenticated
  USING (true);

COMMIT;

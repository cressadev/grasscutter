
-- 002_localities_security.sql
-- Activamos seguridad para la tabla de localidades.

ALTER TABLE public.localities
ENABLE ROW LEVEL SECURITY;

-- Permitimos que cualquier visitante pueda consultar
-- las localidades disponibles.

CREATE POLICY "Anyone can read localities"
ON public.localities
FOR SELECT
TO anon, authenticated
USING (true);

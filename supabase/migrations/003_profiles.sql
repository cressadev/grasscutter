
-- 003_profiles.sql

-- 1. Roles disponibles
CREATE TYPE public.user_role AS ENUM (
  'client',
  'gardener',
  'admin'
);

-- 2. Tabla de perfiles
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role public.user_role NOT NULL DEFAULT 'client',
  full_name TEXT NOT NULL DEFAULT '',
  phone TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Activar seguridad RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 4. Permisos
REVOKE ALL ON public.profiles FROM anon, authenticated;

GRANT SELECT ON public.profiles TO authenticated;

GRANT UPDATE (full_name, phone)
ON public.profiles TO authenticated;

-- 5. Crear perfil automáticamente al registrarse
CREATE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (id, role, full_name)
  VALUES (
    NEW.id,
    'client',
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', '')
  );

  RETURN NEW;
END;
$$;

-- 6. Trigger de registro
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- 7. Cada usuario puede leer su propio perfil
CREATE POLICY "Users can read their own profile"
ON public.profiles
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = id);

-- 8. Cada usuario puede modificar su propio perfil
CREATE POLICY "Users can update their own profile"
ON public.profiles
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = id)
WITH CHECK ((SELECT auth.uid()) = id);

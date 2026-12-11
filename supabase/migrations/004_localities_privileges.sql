-- 004: privilegios mínimos en localities (también deja documentado el GRANT que hiciste a mano)
revoke all on table public.localities from anon, authenticated;
grant select on table public.localities to anon, authenticated;
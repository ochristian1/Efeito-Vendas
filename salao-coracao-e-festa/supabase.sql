-- Banco do Salão Coração e Festa (rodar uma vez no projeto Supabase: SQL Editor)
-- Cada reserva, despesa e a configuração viram uma linha. Cada conta só enxerga as próprias linhas.
create table if not exists public.registros (
  dono uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  tipo text not null check (tipo in ('reserva','despesa','cfg')),
  dados jsonb not null,
  atualizado_em timestamptz not null default now(),
  primary key (dono, id)
);
alter table public.registros enable row level security;
create policy "dono le"     on public.registros for select to authenticated using (dono = (select auth.uid()));
create policy "dono insere" on public.registros for insert to authenticated with check (dono = (select auth.uid()));
create policy "dono altera" on public.registros for update to authenticated using (dono = (select auth.uid())) with check (dono = (select auth.uid()));
create policy "dono apaga"  on public.registros for delete to authenticated using (dono = (select auth.uid()));
revoke all on public.registros from anon;
grant select, insert, update, delete on public.registros to authenticated;

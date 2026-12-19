-- شغّله مرة واحدة في Supabase ▸ SQL Editor ▸ Run (آمن: لا يمس أي بيانات موجودة)

-- 1) سداد جزئي لدفعات جداول سداد العملاء
alter table public.installments add column if not exists paid_amount numeric(14,2) not null default 0;

-- 2) حد ائتماني للناشرين (يظهر في جدول دفعات الناشرين)
alter table public.publishers add column if not exists credit_limit numeric(14,2);

-- 3) تحويلات الأموال بين النقدى / البنك / البريد
create table if not exists public.transfers (
  id            bigint generated always as identity primary key,
  transfer_date date not null,
  from_pm       text not null check (from_pm in ('نقدى','بنك','بريد')),
  to_pm         text not null check (to_pm in ('نقدى','بنك','بريد')),
  amount        numeric(14,2) not null check (amount > 0),
  note          text default '',
  created_by    uuid default auth.uid(),
  created_at    timestamptz not null default now(),
  check (from_pm <> to_pm)
);
create index if not exists idx_transfers_date on public.transfers(transfer_date);
alter table public.transfers enable row level security;
drop policy if exists p_transfers_all on public.transfers;
create policy p_transfers_all on public.transfers for all using (public.is_admin()) with check (public.is_admin());
do $$ begin
  if to_regprocedure('public.can_read_all()') is not null then
    execute 'drop policy if exists p_transfers_view on public.transfers';
    execute 'create policy p_transfers_view on public.transfers for select using (public.can_read_all())';
  end if;
  execute 'drop trigger if exists trg_audit on public.transfers';
  execute 'create trigger trg_audit after insert or update or delete on public.transfers for each row execute function public.log_change()';
  begin alter publication supabase_realtime add table public.transfers; exception when duplicate_object then null; end;
end $$;

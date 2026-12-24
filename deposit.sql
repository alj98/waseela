create or replace function public.test_deposit(cents bigint) returns void
language plpgsql security definer set search_path = '' as $$
declare me public.profiles;
begin
  if not exists (select 1 from auth.users where id = auth.uid() and lower(email) = 'aljumaa@gmx.de')
    then raise exception 'الإيداع التجريبي لصاحب المشروع فقط'; end if;
  if cents is null or cents <= 0 or cents > 100000
    then raise exception 'المبلغ بين 0.01 و 1000 دولار'; end if;
  update public.profiles set balance_cents = balance_cents + cents
    where id = auth.uid() returning * into me;
  insert into public.transfers (from_id, to_id, from_name, to_name, amount_cents)
    values (me.id, me.id, 'إيداع تجريبي', me.username, cents);
end $$;
revoke execute on function public.test_deposit(bigint) from public, anon;
grant execute on function public.test_deposit(bigint) to authenticated;

create or replace function public.test_withdraw(cents bigint) returns void
language plpgsql security definer set search_path = '' as $$
declare me public.profiles;
begin
  if not exists (select 1 from auth.users where id = auth.uid() and lower(email) = 'aljumaa@gmx.de')
    then raise exception 'السحب التجريبي لصاحب المشروع فقط'; end if;
  if cents is null or cents <= 0 then raise exception 'مبلغ غير صالح'; end if;
  update public.profiles set balance_cents = balance_cents - cents
    where id = auth.uid() and balance_cents >= cents returning * into me;
  if me.id is null then raise exception 'الرصيد لا يكفي'; end if;
  insert into public.transfers (from_id, to_id, from_name, to_name, amount_cents)
    values (me.id, me.id, 'سحب تجريبي', me.username, cents);
end $$;
revoke execute on function public.test_withdraw(bigint) from public, anon;
grant execute on function public.test_withdraw(bigint) to authenticated;

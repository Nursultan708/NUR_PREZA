-- Draft migration for a NEW Supabase project; review and test before production.
begin;
create schema if not exists nur_private;
revoke all on schema nur_private from public, anon, authenticated;
create table nur_private.admins (user_id uuid primary key references auth.users(id) on delete cascade);
create table nur_private.access (user_id uuid primary key references auth.users(id) on delete cascade, expires_at timestamptz not null);
create table nur_private.coupons (code uuid primary key default gen_random_uuid(), days int not null check(days in (7,30,90,365,36500)), remaining int not null check(remaining between 0 and 100), valid_until timestamptz not null default now()+interval '90 days', created_by uuid not null);
create table nur_private.redemptions (code uuid references nur_private.coupons(code), user_id uuid references auth.users(id) on delete cascade, redeemed_at timestamptz not null default now(), primary key(code,user_id));
create table nur_private.audit (id bigint generated always as identity primary key, actor uuid, action text not null, created_at timestamptz default now());
create function public.nur_is_admin() returns boolean language sql stable security definer set search_path='' as $$ select coalesce(auth.jwt()->>'aal'='aal2',false) and exists(select 1 from nur_private.admins where user_id=auth.uid()) $$;
create function public.nur_my_access() returns jsonb language sql stable security definer set search_path='' as $$ select jsonb_build_object('expires_at',expires_at) from nur_private.access where user_id=auth.uid() and expires_at>now() $$;
create function public.nur_create_coupon(p_days int,p_uses int) returns text language plpgsql security definer set search_path='' as $$ declare c uuid; begin if not public.nur_is_admin() then raise exception 'Forbidden'; end if; insert into nur_private.coupons(days,remaining,created_by) values(p_days,p_uses,auth.uid()) returning code into c; insert into nur_private.audit(actor,action) values(auth.uid(),'coupon_created'); return 'NUR-'||c::text; end $$;
create function public.nur_redeem(p_code text) returns jsonb language plpgsql security definer set search_path='' as $$ declare c nur_private.coupons%rowtype; u uuid:=auth.uid(); begin if u is null then raise exception 'Sign in required'; end if; if p_code !~* '^NUR-[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then raise exception 'Invalid coupon'; end if; select * into c from nur_private.coupons where code=substring(p_code from 5)::uuid for update; if not found or c.remaining<1 or c.valid_until<=now() then raise exception 'Invalid or expired coupon'; end if; insert into nur_private.redemptions(code,user_id) values(c.code,u); update nur_private.coupons set remaining=remaining-1 where code=c.code; insert into nur_private.access(user_id,expires_at) values(u,now()+make_interval(days=>c.days)) on conflict(user_id) do update set expires_at=greatest(now(),nur_private.access.expires_at)+make_interval(days=>c.days); insert into nur_private.audit(actor,action) values(u,'coupon_redeemed'); return public.nur_my_access(); end $$;
revoke all on function public.nur_is_admin(),public.nur_my_access(),public.nur_create_coupon(int,int),public.nur_redeem(text) from public,anon;
grant execute on function public.nur_is_admin(),public.nur_my_access(),public.nur_create_coupon(int,int),public.nur_redeem(text) to authenticated;
commit;
-- Owner provisioning ONLY in SQL editor after verifying the actual auth user UUID:
-- insert into nur_private.admins(user_id) values ('YOUR-VERIFIED-UUID');
-- MFA enrollment and AAL2 challenge required before creating coupons. Not implemented in client yet.
-- Beta 3 additions. Run after base migration on a test project.
begin;
create function public.nur_has_admin_role() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from nur_private.admins where user_id=auth.uid()) $$;
revoke all on function public.nur_has_admin_role() from public,anon;
grant execute on function public.nur_has_admin_role() to authenticated;
create function public.nur_delete_account() returns void language plpgsql security definer set search_path='' as $$ begin if auth.uid() is null then raise exception 'Sign in required'; end if; if exists(select 1 from nur_private.admins where user_id=auth.uid()) then raise exception 'Administrator account requires manual removal'; end if; delete from auth.users where id=auth.uid(); end $$;
revoke all on function public.nur_delete_account() from public,anon;
grant execute on function public.nur_delete_account() to authenticated;
commit;

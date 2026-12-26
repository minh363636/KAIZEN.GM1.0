-- Chạy trong Supabase SQL Editor. Tài khoản đăng ký mặc định là khách hàng.
create table public.profiles(id uuid primary key references auth.users(id) on delete cascade, name text not null default '', role text not null default 'customer' check(role in ('manager','technician','customer')));
create table public.jobs(id bigint generated always as identity primary key, title text not null check(length(title) between 3 and 500), category text not null default 'Sửa chữa, bảo hành' check(category in ('Máy móc, thiết bị','Sửa chữa, bảo hành')), description text not null default '', customer_id uuid not null references public.profiles(id), technician_id uuid references public.profiles(id), status text not null default 'new' check(status in ('new','assigned','working','review','done')), result text not null default '', created_at timestamptz not null default now());
create index on public.jobs(customer_id); create index on public.jobs(technician_id);
create function public.is_manager() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role='manager') $$;
create function public.is_technician() returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role='technician') $$;
create function public.valid_technician(uid uuid) returns boolean language sql stable security definer set search_path = '' as $$ select exists(select 1 from public.profiles where id=uid and role='technician') $$;
create function public.guard_job() returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if tg_op='INSERT' then
  if not public.is_manager() and (new.customer_id <> auth.uid() or new.technician_id is not null or new.status <> 'new' or new.result <> '') then raise exception 'Không được tạo yêu cầu thay người khác'; end if;
 elsif not public.is_manager() then
  if new.id<>old.id or new.customer_id<>old.customer_id or new.technician_id is distinct from old.technician_id or new.title<>old.title or new.category<>old.category or new.description<>old.description or new.created_at<>old.created_at then raise exception 'Không được sửa thông tin yêu cầu'; end if;
  if public.is_technician() and old.technician_id=auth.uid() and old.status in ('assigned','working') and new.status in ('working','review') then
   if new.status='review' and length(trim(new.result))=0 then raise exception 'Cần nhập kết quả'; end if;
  elsif old.customer_id=auth.uid() and old.status='review' and new.status='done' and new.result=old.result then null;
  else raise exception 'Chuyển trạng thái không hợp lệ'; end if;
 end if;
 if new.technician_id is not null and not public.valid_technician(new.technician_id) then raise exception 'Người được giao không phải kỹ thuật viên'; end if;
 return new;
end $$;
create trigger jobs_guard before insert or update on public.jobs for each row execute function public.guard_job();
create function public.make_profile() returns trigger language plpgsql security definer set search_path = '' as $$ begin insert into public.profiles(id,name,role) values(new.id,coalesce(new.raw_user_meta_data->>'name',''),'customer'); return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.make_profile();
alter table public.profiles enable row level security; alter table public.jobs enable row level security;
revoke all on public.profiles,public.jobs from anon,authenticated;
grant select on public.profiles to authenticated;
grant select,insert,update on public.jobs to authenticated;
grant usage,select on sequence public.jobs_id_seq to authenticated;
create policy profiles_read on public.profiles for select to authenticated using(id=(select auth.uid()) or public.is_manager());
create policy jobs_read on public.jobs for select to authenticated using(public.is_manager() or customer_id=(select auth.uid()) or technician_id=(select auth.uid()));
create policy jobs_insert on public.jobs for insert to authenticated with check(public.is_manager() or (customer_id=(select auth.uid()) and technician_id is null and status='new'));
create policy jobs_update on public.jobs for update to authenticated using(public.is_manager() or customer_id=(select auth.uid()) or technician_id=(select auth.uid())) with check(public.is_manager() or customer_id=(select auth.uid()) or technician_id=(select auth.uid()));
-- Chỉ chạy 1 lần nếu bảng chưa nằm trong publication:
alter publication supabase_realtime add table public.jobs;
-- Tạo tài khoản quản lý/kỹ thuật viên trong Auth, sau đó cấp vai trò BẰNG SQL Editor quản trị:
-- update public.profiles set role='manager' where id='UUID_TAI_KHOAN_QUAN_LY';
-- update public.profiles set role='technician' where id='UUID_TAI_KHOAN_KY_THUAT';

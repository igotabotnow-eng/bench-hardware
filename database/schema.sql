create schema if not exists bench_private;
revoke all on schema bench_private from public;
create table public.profiles(id uuid primary key references auth.users(id), name text not null, approved boolean not null default false, demo boolean not null default false);
create table public.acknowledgments(id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id), kind text not null check(kind in ('creator','maker')), version text not null default 'demo-v1', created_at timestamptz not null default now(), unique(user_id,kind,version));
create table public.projects(id uuid primary key default gen_random_uuid(), creator_id uuid not null references public.profiles(id), title text not null check(length(title) between 3 and 120), brief text not null, category text not null default 'Electronics + enclosure', skills text[] not null default array['3D printing','Soldering','Assembly'], package jsonb not null, status text not null default 'draft' check(status in ('draft','open','matched')), demo boolean not null default false, created_at timestamptz not null default now());
create table public.proposals(id uuid primary key default gen_random_uuid(), project_id uuid not null references public.projects(id), maker_id uuid not null references public.profiles(id), price numeric not null check(price>0 and price<100000), days integer not null check(days between 1 and 365), delivery text not null check(delivery in ('Pickup in NYC','Shipping')), approach text not null check(length(approach) between 10 and 3000), created_at timestamptz not null default now(), unique(project_id,maker_id));
create table public.matches(id uuid primary key default gen_random_uuid(), project_id uuid not null unique references public.projects(id), proposal_id uuid not null unique references public.proposals(id), creator_id uuid not null references public.profiles(id), maker_id uuid not null references public.profiles(id), target_date date not null, created_at timestamptz not null default now());
create table public.messages(id uuid primary key default gen_random_uuid(), match_id uuid not null references public.matches(id), sender_id uuid not null references public.profiles(id), body text not null check(length(body) between 1 and 2000), created_at timestamptz not null default now());
create index on public.projects(creator_id); create index on public.proposals(project_id); create index on public.proposals(maker_id); create index on public.messages(match_id,created_at);
create function bench_private.maker_access() returns boolean language sql stable security definer set search_path='' as $$ select auth.uid() is not null and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved) and exists(select 1 from public.acknowledgments a where a.user_id=auth.uid() and a.kind='maker' and a.version='demo-v1') $$;
create function bench_private.can_read_project(pid uuid) returns boolean language sql stable security definer set search_path='' as $$ select auth.uid() is not null and exists(select 1 from public.projects p where p.id=pid and (p.creator_id=auth.uid() or (p.status='open' and bench_private.maker_access() and p.demo=(select demo from public.profiles where id=auth.uid())) or exists(select 1 from public.matches m where m.project_id=p.id and m.maker_id=auth.uid()))) $$;
create function bench_private.valid_package(pkg jsonb) returns boolean language sql immutable set search_path='' as $$ select coalesce(jsonb_typeof(pkg->'bom')='array' and jsonb_array_length(pkg->'bom')>0 and length(pkg->>'assembly')>10 and length(pkg->>'transfer')>10 and not exists(select 1 from unnest(array['controller','audio','storage','enclosure'] || case when coalesce((pkg->>'portable')::boolean,true) then array['battery','charging'] else array['power'] end) r where not exists(select 1 from jsonb_array_elements(pkg->'bom') b where b->>'role'=r and length(b->>'part')>1 and (b->>'quantity')::numeric>0)),false) $$;
create function bench_private.action(action text, args jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare uid uuid := auth.uid(); p public.projects; prop public.proposals; mid uuid; pid uuid; profile public.profiles; result jsonb;
begin
 if uid is null then raise exception 'Sign in first'; end if;
 select * into profile from public.profiles where id=uid;
 if profile.id is null then insert into public.profiles(id,name) values(uid,split_part((select email from auth.users where id=uid),'@',1)) returning * into profile; end if;
 if action='init' then return jsonb_build_object('ok',true); elsif action='ack' then
 insert into public.acknowledgments(user_id,kind) values(uid,args->>'kind') on conflict do nothing; return '{"ok":true}';
 elsif action='save' then
 if length(args->>'title')<3 or length(args->>'brief')<10 then raise exception 'Add a title and project brief'; end if;
 if args->>'id' is null then
 insert into public.projects(creator_id,title,brief,package,demo) values(uid,args->>'title',args->>'brief',args->'package',profile.demo) returning id into pid;
 else
 pid:=(args->>'id')::uuid;
 update public.projects set title=args->>'title',brief=args->>'brief',package=args->'package' where id=pid and creator_id=uid and status='draft'; if not found then raise exception 'Only your drafts can be edited'; end if;
 end if; return jsonb_build_object('id',pid);
 elsif action='publish' then
 select * into p from public.projects where id=(args->>'id')::uuid and creator_id=uid for update;
 if p.id is null or p.status<>'draft' then raise exception 'Draft not found'; end if;
 if not bench_private.valid_package(p.package) then raise exception 'Resolve the blocking feasibility checks first'; end if;
 if not exists(select 1 from public.acknowledgments where user_id=uid and kind='creator' and version='demo-v1') then raise exception 'Acknowledge the confidentiality terms first'; end if;
 update public.projects set status='open' where id=p.id; return '{"ok":true}';
 elsif action='propose' then
 select * into p from public.projects where id=(args->>'project_id')::uuid for update;
 if p.id is null or p.status<>'open' or p.creator_id=uid or p.demo<>profile.demo or not bench_private.maker_access() then raise exception 'This project is not available for your proposal'; end if;
 insert into public.proposals(project_id,maker_id,price,days,delivery,approach) values(p.id,uid,(args->>'price')::numeric,(args->>'days')::integer,args->>'delivery',args->>'approach') returning to_jsonb(proposals.*) into result; return result;
 elsif action='accept' then
 select * into prop from public.proposals where id=(args->>'id')::uuid;
 select * into p from public.projects where id=prop.project_id for update;
 if p.id is null or p.creator_id<>uid or p.status<>'open' then raise exception 'Only the Creator can select a proposal on an open project'; end if;
 insert into public.matches(project_id,proposal_id,creator_id,maker_id,target_date) values(p.id,prop.id,uid,prop.maker_id,current_date+prop.days) returning id into mid;
 update public.projects set status='matched' where id=p.id; return jsonb_build_object('id',mid);
 elsif action='message' then
 mid:=(args->>'match_id')::uuid;
 if not exists(select 1 from public.matches where id=mid and uid in (creator_id,maker_id)) then raise exception 'Workspace access denied'; end if;
 insert into public.messages(match_id,sender_id,body) values(mid,uid,trim(args->>'body')); return '{"ok":true}';
 end if;
 raise exception 'Unknown action';
end $$;
revoke all on all functions in schema bench_private from public;
grant usage on schema bench_private to authenticated;
grant execute on function bench_private.maker_access(), bench_private.can_read_project(uuid), bench_private.action(text,jsonb) to authenticated;
create function public.bench_action(action text,args jsonb) returns jsonb language sql security invoker set search_path='' as $$ select bench_private.action(action,args) $$;
revoke all on function public.bench_action(text,jsonb) from public,anon;
grant execute on function public.bench_action(text,jsonb) to authenticated;
alter table public.profiles enable row level security;
alter table public.acknowledgments enable row level security;
alter table public.projects enable row level security;
alter table public.proposals enable row level security;
alter table public.matches enable row level security;
alter table public.messages enable row level security;
revoke all on public.profiles,public.acknowledgments,public.projects,public.proposals,public.matches,public.messages from anon,authenticated;
grant select on public.profiles,public.acknowledgments,public.projects,public.proposals,public.matches,public.messages to authenticated;
create policy profiles_read on public.profiles for select to authenticated using(id=auth.uid() or exists(select 1 from public.proposals q where q.maker_id=profiles.id) or exists(select 1 from public.matches m where profiles.id in (m.creator_id,m.maker_id)));
create policy acknowledgment_read on public.acknowledgments for select to authenticated using(user_id=auth.uid());
create policy project_read on public.projects for select to authenticated using(bench_private.can_read_project(id));
create policy proposal_read on public.proposals for select to authenticated using(maker_id=auth.uid() or exists(select 1 from public.projects p where p.id=project_id and p.creator_id=auth.uid()));
create policy match_read on public.matches for select to authenticated using(auth.uid() in (creator_id,maker_id));
create policy message_read on public.messages for select to authenticated using(exists(select 1 from public.matches m where m.id=match_id and auth.uid() in (m.creator_id,m.maker_id)));
insert into storage.buckets(id,name,public,file_size_limit) values('design-packages','design-packages',false,10485760);
create policy package_upload on storage.objects for insert to authenticated with check(bucket_id='design-packages' and exists(select 1 from public.projects p where p.id::text=(storage.foldername(name))[1] and p.creator_id=auth.uid() and p.status='draft'));
create policy package_read on storage.objects for select to authenticated using(bucket_id='design-packages' and bench_private.can_read_project(((storage.foldername(name))[1])::uuid));

-- =============================================================================
-- Triunfo OS — rascunho do schema (Supabase / PostgreSQL 15+)
-- Rastreabilidade campo a campo: SPEC.md §9.
-- Aplicar como migration na Fase 2 (supabase/migrations/0001_init.sql).
-- =============================================================================

create extension if not exists pgcrypto;

-- -----------------------------------------------------------------------------
-- Enums
-- -----------------------------------------------------------------------------
create type public.user_role        as enum ('admin', 'tecnico');
create type public.service_type     as enum ('preventiva', 'corretiva', 'inspecao', 'garantia');
create type public.part_cause       as enum ('desgaste', 'defeito', 'mau_uso');
create type public.equipment_status as enum ('operando', 'parado', 'em_manutencao', 'inativo');
create type public.order_status     as enum ('rascunho', 'finalizada', 'compartilhada');

-- -----------------------------------------------------------------------------
-- Equipe (sem cadastro público: o admin cria o profile de quem foi convidado)
-- -----------------------------------------------------------------------------
create table public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  full_name  text not null,
  role       public.user_role not null default 'tecnico',
  active     boolean not null default true,
  created_at timestamptz not null default now()
);

-- security definer: lê profiles sem cair na própria RLS (evita recursão)
create function public.is_staff() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.active
  );
$$;

create function public.is_admin() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.active and p.role = 'admin'
  );
$$;

-- -----------------------------------------------------------------------------
-- Clientes (Módulo 2)
-- -----------------------------------------------------------------------------
create table public.clients (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,                 -- empresa / nome fantasia
  legal_name     text,
  cnpj           text,
  address        text not null,
  district       text,                          -- bairro
  city           text not null default 'Fortaleza',
  state          char(2) not null default 'CE',
  contact_name   text not null,                 -- contato / gerente responsável
  contact_phone  text,
  contact_email  text,
  notes          text,
  created_by     uuid references public.profiles (id) default auth.uid(),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create index clients_name_idx on public.clients (lower(name));

-- -----------------------------------------------------------------------------
-- Frota / Equipamentos (Módulo 3)
-- -----------------------------------------------------------------------------
create table public.equipments (
  id                 uuid primary key default gen_random_uuid(),
  client_id          uuid not null references public.clients (id) on delete restrict,
  kind               text not null default 'Empilhadeira',  -- combustão, elétrica, transpaleteira...
  brand_model        text not null,                         -- ex.: Hyster H50FT
  manufacture_year   smallint check (manufacture_year between 1950 and 2100),
  serial_number      text,
  specs              text,                                  -- capacidade, combustível
  last_hourmeter     numeric(10,1) check (last_hourmeter >= 0),
  operational_status public.equipment_status not null default 'operando',
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  unique (client_id, serial_number)
);

create index equipments_client_idx on public.equipments (client_id);

-- -----------------------------------------------------------------------------
-- Ordens de Serviço / Relatório de Visita Técnica (Módulo 1)
-- -----------------------------------------------------------------------------
-- Talão físico parou no 0206: a primeira OS digital é 0207.
create sequence public.service_order_number_seq start with 207;

create table public.service_orders (
  id                    uuid primary key default gen_random_uuid(),
  number                integer not null unique
                          default nextval('public.service_order_number_seq'),  -- exibir lpad(number, 4, '0')
  status                public.order_status not null default 'rascunho',
  call_date             date not null default current_date,
  client_id             uuid not null references public.clients (id) on delete restrict,
  equipment_id          uuid not null references public.equipments (id) on delete restrict,
  hourmeter_reading     numeric(10,1) check (hourmeter_reading >= 0),
  service_type          public.service_type,
  problem_description   text,

  -- flags Sim/Não (null = ainda não respondido; obrigatórias ao finalizar)
  equipment_stopped     boolean,
  equipment_available   boolean,
  needs_preventive      boolean,

  services_performed    text,
  parts_change_reason   text,                 -- "Motivo da troca"
  observations          text,

  -- deslocamento e horas
  km_out                numeric(7,1) check (km_out >= 0),     -- Km ida
  km_return             numeric(7,1) check (km_return >= 0),  -- Km volta
  km_total              numeric(8,1) generated always as (coalesce(km_out, 0) + coalesce(km_return, 0)) stored,
  started_at            time,
  finished_at           time,
  -- término < início = virou a meia-noite. Cobrança mínima de 60 min é regra de exibição (SPEC §2.2).
  worked_minutes        integer generated always as (
                          case when started_at is null or finished_at is null then null
                               when finished_at >= started_at
                                 then (extract(epoch from (finished_at - started_at)) / 60)::integer
                               else (extract(epoch from (finished_at - started_at)) / 60)::integer + 1440
                          end) stored,

  -- assinaturas (caminhos no bucket "signatures")
  technician_id             uuid references public.profiles (id) default auth.uid(),
  technician_name           text,
  technician_signature_path text,
  helper_name               text,           -- ajudante (opcional)
  helper_signature_path     text,
  client_signer_name        text,           -- responsável pela manutenção (cliente)
  client_signature_path     text,

  pdf_path              text,                 -- bucket "reports"
  finalized_at          timestamptz,
  shared_at             timestamptz,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),

  -- só finaliza com tudo que o talão exige
  constraint service_orders_finalize_check check (
    status = 'rascunho' or (
          service_type is not null
      and coalesce(problem_description, '') <> ''
      and equipment_stopped is not null
      and equipment_available is not null
      and needs_preventive is not null
      and coalesce(services_performed, '') <> ''
      and started_at is not null
      and finished_at is not null
      and coalesce(technician_name, '') <> ''
      and technician_signature_path is not null
      and coalesce(client_signer_name, '') <> ''
      and client_signature_path is not null
      and finalized_at is not null
    )
  )
);

create index service_orders_client_idx    on public.service_orders (client_id);
create index service_orders_equipment_idx on public.service_orders (equipment_id, finalized_at desc);
create index service_orders_call_date_idx on public.service_orders (call_date desc);

-- Peças necessárias para a próxima manutenção
create table public.service_order_parts (
  id               uuid primary key default gen_random_uuid(),
  service_order_id uuid not null references public.service_orders (id) on delete cascade,
  position         smallint not null default 0,       -- ordem da linha na tabela
  quantity         numeric(8,2) not null check (quantity > 0),
  description      text not null check (description <> ''),
  part_code        text,                              -- Código/Número
  cause            public.part_cause                  -- Desgaste / Defeito / Mau uso
);

create index service_order_parts_order_idx on public.service_order_parts (service_order_id, position);

-- -----------------------------------------------------------------------------
-- Triggers
-- -----------------------------------------------------------------------------
create function public.touch_updated_at() returns trigger
language plpgsql set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger clients_touch        before update on public.clients        for each row execute function public.touch_updated_at();
create trigger equipments_touch     before update on public.equipments     for each row execute function public.touch_updated_at();
create trigger service_orders_touch before update on public.service_orders for each row execute function public.touch_updated_at();

-- OS finalizada: técnico só pode anexar o PDF e marcar como compartilhada; o resto só o admin.
create function public.lock_finalized_order() returns trigger
language plpgsql set search_path = ''
as $$
declare
  free_cols constant text[] := array['status', 'pdf_path', 'shared_at', 'updated_at', 'km_total', 'worked_minutes'];
begin
  if old.status <> 'rascunho' and not public.is_admin() then
    if new.status = 'rascunho'
       or (to_jsonb(new) - free_cols) is distinct from (to_jsonb(old) - free_cols) then
      raise exception 'OS % finalizada: só o admin pode alterar', lpad(old.number::text, 4, '0')
        using errcode = 'insufficient_privilege';
    end if;
  end if;
  return new;
end;
$$;

create trigger service_orders_lock
  before update on public.service_orders
  for each row execute function public.lock_finalized_order();

-- Nº editável: se alguém digitar um número à frente, o próximo automático pula para depois dele.
create function public.bump_service_order_seq() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  perform setval('public.service_order_number_seq',
                 greatest(new.number, (select last_value from public.service_order_number_seq)));
  return new;
end;
$$;

create trigger service_orders_bump_seq
  after insert or update of number on public.service_orders
  for each row execute function public.bump_service_order_seq();

-- Ao finalizar: atualiza horímetro e status operacional da máquina.
create function public.apply_finalized_order() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.status <> 'rascunho' and (tg_op = 'INSERT' or old.status = 'rascunho') then
    update public.equipments e
       set last_hourmeter     = greatest(coalesce(e.last_hourmeter, 0), coalesce(new.hourmeter_reading, 0)),
           operational_status = case when new.equipment_stopped then 'parado'::public.equipment_status
                                     else 'operando'::public.equipment_status end
     where e.id = new.equipment_id;
  end if;
  return new;
end;
$$;

create trigger service_orders_apply_finalized
  after insert or update of status on public.service_orders
  for each row execute function public.apply_finalized_order();

-- -----------------------------------------------------------------------------
-- Radar de Preventivas & Peças Pendentes (Módulo 4)
-- Última OS finalizada de cada máquina com preventiva = Sim ou peças listadas.
-- -----------------------------------------------------------------------------
create view public.preventive_radar
with (security_invoker = true)
as
with last_order as (
  select distinct on (so.equipment_id) so.*
  from public.service_orders so
  where so.status <> 'rascunho'
  order by so.equipment_id, so.finalized_at desc
)
select
  lo.id                as service_order_id,
  lo.number,
  lo.call_date,
  current_date - lo.call_date as days_since_visit,
  lo.needs_preventive,
  e.id                 as equipment_id,
  e.brand_model,
  e.serial_number,
  e.last_hourmeter,
  c.id                 as client_id,
  c.name               as client_name,
  c.contact_name,
  c.contact_phone,
  coalesce(jsonb_agg(jsonb_build_object(
             'quantity', p.quantity, 'description', p.description,
             'part_code', p.part_code, 'cause', p.cause)
           order by p.position) filter (where p.id is not null), '[]'::jsonb) as pending_parts
from last_order lo
join public.equipments e on e.id = lo.equipment_id
join public.clients    c on c.id = lo.client_id
left join public.service_order_parts p on p.service_order_id = lo.id
group by lo.id, lo.number, lo.call_date, lo.needs_preventive,
         e.id, e.brand_model, e.serial_number, e.last_hourmeter,
         c.id, c.name, c.contact_name, c.contact_phone
having lo.needs_preventive or count(p.id) > 0;

-- -----------------------------------------------------------------------------
-- RLS — só equipe ativa enxerga algo; OS finalizada só o admin altera.
-- -----------------------------------------------------------------------------
alter table public.profiles            enable row level security;
alter table public.clients             enable row level security;
alter table public.equipments          enable row level security;
alter table public.service_orders      enable row level security;
alter table public.service_order_parts enable row level security;

-- profiles
create policy "Equipe vê a equipe"       on public.profiles for select to authenticated using (public.is_staff());
create policy "Admin cadastra membro"    on public.profiles for insert to authenticated with check (public.is_admin());
create policy "Admin edita membro"       on public.profiles for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- clients
create policy "Equipe lê clientes"       on public.clients for select to authenticated using (public.is_staff());
create policy "Equipe cria clientes"     on public.clients for insert to authenticated with check (public.is_staff());
create policy "Equipe edita clientes"    on public.clients for update to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Admin exclui clientes"    on public.clients for delete to authenticated using (public.is_admin());

-- equipments
create policy "Equipe lê máquinas"       on public.equipments for select to authenticated using (public.is_staff());
create policy "Equipe cria máquinas"     on public.equipments for insert to authenticated with check (public.is_staff());
create policy "Equipe edita máquinas"    on public.equipments for update to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Admin exclui máquinas"    on public.equipments for delete to authenticated using (public.is_admin());

-- service_orders
create policy "Equipe lê OS"             on public.service_orders for select to authenticated using (public.is_staff());
create policy "Equipe cria OS"           on public.service_orders for insert to authenticated with check (public.is_staff());
-- trava de OS finalizada fica no trigger service_orders_lock (policies de UPDATE se somam com OU)
create policy "Equipe edita OS"          on public.service_orders for update to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "Admin exclui OS"          on public.service_orders for delete to authenticated using (public.is_admin());

-- service_order_parts (seguem a OS-mãe)
create policy "Equipe lê peças"          on public.service_order_parts for select to authenticated using (public.is_staff());
create policy "Equipe mexe peças de OS aberta" on public.service_order_parts for insert to authenticated
  with check (public.is_staff() and exists (
    select 1 from public.service_orders so
    where so.id = service_order_id and (so.status = 'rascunho' or public.is_admin())));
create policy "Equipe edita peças de OS aberta" on public.service_order_parts for update to authenticated
  using (public.is_staff() and exists (
    select 1 from public.service_orders so
    where so.id = service_order_id and (so.status = 'rascunho' or public.is_admin())))
  with check (public.is_staff());
create policy "Equipe remove peças de OS aberta" on public.service_order_parts for delete to authenticated
  using (public.is_staff() and exists (
    select 1 from public.service_orders so
    where so.id = service_order_id and (so.status = 'rascunho' or public.is_admin())));

-- -----------------------------------------------------------------------------
-- Storage: buckets privados (acesso por URL assinada)
--   signatures/<service_order_id>/<technician|helper|client>.png
--   reports/<service_order_id>/OS-0207-<cliente>-<data>.pdf
--   photos/<service_order_id>/<uuid>.jpg   (Fase 3)
-- -----------------------------------------------------------------------------
insert into storage.buckets (id, name, public) values
  ('signatures', 'signatures', false),
  ('reports',    'reports',    false),
  ('photos',     'photos',     false);

create policy "Equipe lê arquivos da Triunfo" on storage.objects for select to authenticated
  using (bucket_id in ('signatures', 'reports', 'photos') and public.is_staff());
create policy "Equipe envia arquivos da Triunfo" on storage.objects for insert to authenticated
  with check (bucket_id in ('signatures', 'reports', 'photos') and public.is_staff());
create policy "Equipe substitui arquivos da Triunfo" on storage.objects for update to authenticated
  using (bucket_id in ('signatures', 'reports', 'photos') and public.is_staff())
  with check (bucket_id in ('signatures', 'reports', 'photos') and public.is_staff());
create policy "Admin apaga arquivos da Triunfo" on storage.objects for delete to authenticated
  using (bucket_id in ('signatures', 'reports', 'photos') and public.is_admin());

-- CAREK Turismo — base nueva

-- Pegar completo en Supabase → SQL Editor → Run.

-- Se puede volver a ejecutar: actualiza por slug, no duplica.

begin;


create table if not exists public.destinos (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  slug text not null unique,
  descripcion text,
  imagen_url text,
  activo boolean not null default true,
  orden integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.tours (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  slug text not null unique,
  destino_id uuid references public.destinos (id) on delete set null,
  descripcion_corta text,
  descripcion_larga text,
  imagen_url text,
  imagenes jsonb not null default '[]'::jsonb,
  precio_adulto_mxn numeric(12, 2),
  precio_adulto_usd numeric(10, 2),
  precio_menor_mxn numeric(12, 2),
  precio_menor_usd numeric(10, 2),
  duracion text,
  itinerario text[] not null default '{}',
  incluye text[] not null default '{}',
  no_incluye text[] not null default '{}',
  recomendaciones text[] not null default '{}',
  importante text[] not null default '{}',
  activo boolean not null default true,
  destacado boolean not null default false,
  orden integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.circuitos (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  slug text not null unique,
  descripcion_corta text,
  descripcion_larga text,
  imagen_url text,
  imagenes jsonb not null default '[]'::jsonb,
  duracion text,
  precio_desde_mxn numeric(12, 2),
  precio_desde_usd numeric(10, 2),
  incluye text[] not null default '{}',
  itinerario text[] not null default '{}',
  activo boolean not null default true,
  destacado boolean not null default false,
  orden integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.traslados (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  zona text not null,
  titulo text not null,
  descripcion text,
  descripcion_larga text,
  imagen_url text,
  imagenes jsonb not null default '[]'::jsonb,
  precio_desde_usd numeric(10, 2),
  precio_desde_mxn numeric(12, 2),
  incluye text[] default '{}',
  valores jsonb default '[]'::jsonb,
  vehiculos jsonb default '[]'::jsonb,
  bodas_grupos text,
  precios jsonb default '[]'::jsonb,
  activo boolean not null default true,
  orden integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists tours_destino_orden_idx on public.tours (destino_id, orden);
create index if not exists traslados_activo_orden_idx on public.traslados (activo, orden);
create index if not exists traslados_zona_idx on public.traslados (zona);

create or replace function public.sync_imagen_url_from_imagenes()
returns trigger
language plpgsql
as $fn$
begin
  if new.imagenes is not null
     and jsonb_typeof(new.imagenes) = 'array'
     and jsonb_array_length(new.imagenes) > 0 then
    new.imagen_url := new.imagenes ->> 0;
  elsif new.imagenes is not null
        and jsonb_typeof(new.imagenes) = 'array'
        and jsonb_array_length(new.imagenes) = 0 then
    if new.imagen_url is null or new.imagen_url = '' then
      new.imagen_url := null;
    end if;
  end if;
  return new;
end;
$fn$;

drop trigger if exists tours_sync_imagen_url on public.tours;
create trigger tours_sync_imagen_url
  before insert or update of imagenes on public.tours
  for each row execute function public.sync_imagen_url_from_imagenes();

drop trigger if exists circuitos_sync_imagen_url on public.circuitos;
create trigger circuitos_sync_imagen_url
  before insert or update of imagenes on public.circuitos
  for each row execute function public.sync_imagen_url_from_imagenes();

drop trigger if exists traslados_sync_imagen_url on public.traslados;
create trigger traslados_sync_imagen_url
  before insert or update of imagenes on public.traslados
  for each row execute function public.sync_imagen_url_from_imagenes();

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $fn$
begin
  new.updated_at := now();
  return new;
end;
$fn$;

drop trigger if exists destinos_set_updated_at on public.destinos;
create trigger destinos_set_updated_at
  before update on public.destinos
  for each row execute function public.set_updated_at();

drop trigger if exists tours_set_updated_at on public.tours;
create trigger tours_set_updated_at
  before update on public.tours
  for each row execute function public.set_updated_at();

drop trigger if exists circuitos_set_updated_at on public.circuitos;
create trigger circuitos_set_updated_at
  before update on public.circuitos
  for each row execute function public.set_updated_at();

drop trigger if exists traslados_set_updated_at on public.traslados;
create trigger traslados_set_updated_at
  before update on public.traslados
  for each row execute function public.set_updated_at();

alter table public.destinos enable row level security;
alter table public.tours enable row level security;
alter table public.circuitos enable row level security;
alter table public.traslados enable row level security;

drop policy if exists "destinos_public_read" on public.destinos;
create policy "destinos_public_read" on public.destinos for select to anon, authenticated using (activo = true);
drop policy if exists "destinos_auth_all" on public.destinos;
create policy "destinos_auth_all" on public.destinos for all to authenticated using (true) with check (true);

drop policy if exists "tours_public_read" on public.tours;
create policy "tours_public_read" on public.tours for select to anon, authenticated using (activo = true);
drop policy if exists "tours_auth_all" on public.tours;
create policy "tours_auth_all" on public.tours for all to authenticated using (true) with check (true);

drop policy if exists "circuitos_public_read" on public.circuitos;
create policy "circuitos_public_read" on public.circuitos for select to anon, authenticated using (activo = true);
drop policy if exists "circuitos_auth_all" on public.circuitos;
create policy "circuitos_auth_all" on public.circuitos for all to authenticated using (true) with check (true);

drop policy if exists "traslados_public_read" on public.traslados;
create policy "traslados_public_read" on public.traslados for select to anon, authenticated using (activo = true);
drop policy if exists "traslados_auth_all" on public.traslados;
create policy "traslados_auth_all" on public.traslados for all to authenticated using (true) with check (true);

grant select on public.destinos, public.tours, public.circuitos, public.traslados to anon, authenticated;
grant insert, update, delete on public.destinos, public.tours, public.circuitos, public.traslados to authenticated;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Costa Maya$ck$, $ck$costa-maya$ck$, $ck$Playas vírgenes, cenotes y cultura maya en el Caribe más auténtico.$ck$, $ck$https://images.unsplash.com/photo-1559827260-dc66d52bef19?auto=format&fit=crop&w=1200&q=80$ck$, true, 0)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Chichén Itzá$ck$, $ck$chichen-itza$ck$, $ck$Chichén Itzá es conocida como una de las maravillas del Mundo Maya. Nuestros guías te llevarán por cada rincón de este bello sitio arqueológico y te transportarán a través de siglos de historia. Todos los tours a Chichén Itzá están complementados con la visita a uno de los cenotes más grandes de la Zona Maya y el pueblo mágico de Valladolid.$ck$, $ck$https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80$ck$, true, 1)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Cancún$ck$, $ck$cancun$ck$, $ck$Cancún es uno de los polos turísticos más importantes de México y el Caribe. Prepárate para redescubrir la ancestral historia de los Mayas que habitaron estas tierras. Podrás hacer un viaje al pasado y encontrarte con sus grandes edificaciones, entre ellas la zona arqueológica de “El Rey”. Los lugares turísticos de Cancún son bastantes, desde disfrutar las playas de arena blanca, tomar un tour en bote a las hermosas islas de Quintana Roo (Isla Mujeres, Cozumel, Contoy o Holbox), hasta actividades de cultura Maya y ecoturismo. Lo que necesite para vivir una experiencia placentera y feliz lo encontrará aquí con nosotros.$ck$, $ck$https://images.unsplash.com/photo-1510097467424-192d713fd8b2?auto=format&fit=crop&w=1200&q=80$ck$, true, 2)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Cozumel$ck$, $ck$cozumel$ck$, $ck$Según la leyenda Maya, Cozumel era el hogar de la diosa Ixchel, deidad del amor y de la fertilidad. La isla de Cozumel es la tercera más grande de México, vecina del segundo arrecife más grande del mundo, con playas de arena blanca y mar turquesa.$ck$, $ck$https://images.unsplash.com/photo-1544551763-46a013bb70d5?auto=format&fit=crop&w=1200&q=80$ck$, true, 3)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Mérida$ck$, $ck$merida$ck$, $ck$«La muy noble y muy leal ciudad de Mérida» combina modernidad y un rico pasado cultural: cenotes, zonas arqueológicas, arquitectura colonial y haciendas henequeneras.$ck$, $ck$/merida.jpg$ck$, true, 4)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Campeche$ck$, $ck$campeche$ck$, $ck$Ciudad amurallada frente al Golfo, ruinas mayas como Edzná y Calakmul, y una mezcla única de historia pirata, cultura y naturaleza.$ck$, $ck$https://images.unsplash.com/photo-1585464231875-d9ef1f5ad396?auto=format&fit=crop&w=1200&q=80$ck$, true, 5)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Chiapas$ck$, $ck$chiapas$ck$, $ck$El estado más enigmático de México: selva, cascadas, pueblos mágicos, cultura viva y sitios arqueológicos como Palenque.$ck$, $ck$/chiapas.jpg$ck$, true, 6)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Tabasco$ck$, $ck$tabasco$ck$, $ck$“El Edén de México”: Circuito Agua y Chocolate, cultura olmeca, cacao, Pantanos de Centla y Pueblos Mágicos.$ck$, $ck$https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80$ck$, true, 7)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.destinos (nombre, slug, descripcion, imagen_url, activo, orden)
values ($ck$Holbox$ck$, $ck$holbox$ck$, $ck$Holbox es una pequeña isla en la costa norte de Yucatán, famosa por sus aguas turquesas poco profundas y la visita del tiburón ballena en verano.$ck$, $ck$https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80$ck$, true, 8)
on conflict (slug) do update set
  nombre = excluded.nombre,
  descripcion = excluded.descripcion,
  imagen_url = excluded.imagen_url,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Bacalar y Cenote$ck$,
  $ck$bacalar-cenote$ck$,
  (select id from public.destinos where slug = $ck$costa-maya$ck$),
  $ck$Cenote Azul, paseo por la Laguna de Bacalar, Canal de los Piratas y Fuerte de San Felipe.$ck$,
  $ck$Durante este tour en Bacalar, podrá disfrutar los principales atractivos del mágico lugar, conocerá el cenote Azul (el cenote abierto más grande registrado), realizará un paseo por la Laguna de Bacalar y el Canal de los Piratas, y visitará el Fuerte de Bacalar.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1500,
  78,
  $ck$7–9 horas$ck$,
  array[$ck$Pick-up en su hotel$ck$, $ck$Visita al Cenote Azul + tiempo para nadar$ck$, $ck$Paseo en lancha por la laguna$ck$, $ck$Paseo por 3 cenotes$ck$, $ck$Visita a Isla Pájaros$ck$, $ck$Visita al Canal de los Piratas$ck$, $ck$Tiempo para almorzar frente a la laguna$ck$, $ck$Visita guiada al Museo del Fuerte de San Felipe$ck$, $ck$Visita al parque para fotografías$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo con A/A$ck$, $ck$Guía$ck$, $ck$Paseo en lancha$ck$, $ck$Visita a 3 cenotes$ck$, $ck$Canal de los Piratas$ck$, $ck$Tiempo para almorzar$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Entradas a cenotes y museo$ck$, $ck$Propinas$ck$]::text[],
  array[$ck$Ropa cómoda + traje de baño$ck$, $ck$Calzado cómodo$ck$, $ck$Muda de ropa$ck$, $ck$Toalla$ck$]::text[],
  array[$ck$Salidas martes, viernes y domingo$ck$, $ck$Duración desde Chetumal ≈ 9 hrs (pick-up 9:00)$ck$, $ck$Duración desde Bacalar ≈ 7 hrs (pick-up 9:40)$ck$, $ck$Reservar con 48 hrs de anticipación$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Mahahual Snorkel y Relajación$ck$,
  $ck$mahahual-snorkel$ck$,
  (select id from public.destinos where slug = $ck$costa-maya$ck$),
  $ck$Playas vírgenes de Mahahual, club de playa y tiempo libre frente al Mar Caribe turquesa.$ck$,
  $ck$Descubra las hermosas playas vírgenes de Mahahual, un pueblo ecoturístico de pescadores donde puede nadar, descansar y relajarse frente al Mar Caribe de color turquesa.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1300,
  70,
  $ck$9–10 horas$ck$,
  array[$ck$Pick-up en su hotel$ck$, $ck$Registro en club de playa$ck$, $ck$Tiempo libre + comida en club de playa$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo con A/A$ck$, $ck$Entrada al club de playa$ck$, $ck$Camastros$ck$, $ck$Baños$ck$, $ck$Regaderas$ck$, $ck$Tiempo para comer frente al mar$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$]::text[],
  array[$ck$Ropa cómoda + traje de baño$ck$, $ck$Calzado cómodo$ck$, $ck$Muda de ropa$ck$]::text[],
  array[$ck$Salidas martes, jueves y sábado$ck$, $ck$Duración desde Bacalar ≈ 9 hrs$ck$, $ck$Duración desde Chetumal ≈ 10 hrs$ck$, $ck$Reservar con 48 hrs de anticipación$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Aventura con Kayak en Bacalar$ck$,
  $ck$kayak-bacalar$ck$,
  (select id from public.destinos where slug = $ck$costa-maya$ck$),
  $ck$Kayak por la Laguna de Bacalar, 3 cenotes, Isla Pájaros y Canal de los Piratas.$ck$,
  $ck$Disfruta un día de aventura con kayak en la Laguna de Bacalar. Navega por aguas de distintos tonos de azul y descubre parajes ocultos que fueron utilizados por piratas hace siglos.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  650,
  35,
  $ck$2 horas$ck$,
  array[$ck$Kayak en la Laguna de Bacalar$ck$, $ck$Tiempo para bañarse$ck$, $ck$Salidas a las 9:00 AM y 3:00 PM$ck$]::text[],
  array[$ck$Chaleco salvavidas$ck$, $ck$Paseo en kayak$ck$, $ck$Visita a 3 cenotes$ck$, $ck$Isla Pájaros$ck$, $ck$Canal de los Piratas$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$]::text[],
  array[$ck$Ropa cómoda + traje de baño$ck$, $ck$Calzado de playa$ck$, $ck$Muda de ropa$ck$, $ck$Toalla$ck$]::text[],
  array[$ck$Salidas lunes, martes, jueves, sábado y domingo$ck$, $ck$Duración aproximada: 2 horas$ck$, $ck$No apto para menores de 6 años$ck$, $ck$Reservar con 48 hrs de anticipación$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Chichén Itzá Todo Incluido desde Cancún$ck$,
  $ck$chichen-itza-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$chichen-itza$ck$),
  $ck$Zona arqueológica de Chichén Itzá, cenote y pueblo mágico de Valladolid. Salidas diarias desde Cancún.$ck$,
  $ck$Este es uno de nuestros recorridos regulares a Chichén Itzá, saliendo todos los días desde Cancún. Visita la Zona Arqueológica, uno de los cenotes más bellos de la zona maya y termina con un recorrido por el pueblo mágico de Valladolid.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  3060,
  160,
  $ck$13–14 horas$ck$,
  array[$ck$Salida de Cancún a las 7:00 a.m.$ck$, $ck$Visita al cenote (comida y nado)$ck$, $ck$Visita a la zona arqueológica de Chichén Itzá$ck$, $ck$Visita al pueblo mágico de Valladolid$ck$, $ck$Regreso al hotel entre 8:00 y 9:00 p.m.$ck$]::text[],
  array[$ck$Transportación en autobús de lujo desde Cancún, Playa del Carmen y Riviera Maya$ck$, $ck$Bebidas nacionales al terminar el recorrido$ck$, $ck$Desayuno Gourmet a bordo del autobús$ck$, $ck$Guía profesional bilingüe (Español – Inglés)$ck$, $ck$Entrada a la zona arqueológica de Chichén Itzá$ck$, $ck$Entrada al cenote$ck$]::text[],
  array[$ck$Renta de chalecos ($3 USD)$ck$, $ck$Lockers ($1 USD)$ck$, $ck$Pago por uso de videocámara ($4 USD)$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Ropa fresca y zapatos cómodos para caminar$ck$, $ck$Traje de baño y toalla$ck$, $ck$Sombrero, gorra y lentes de sol$ck$, $ck$Tomar agua$ck$, $ck$Desayunar antes de salir$ck$]::text[],
  array[$ck$Infantes 0-4 años GRATIS$ck$, $ck$Niños de 5 a 11 años deben presentar CURP$ck$, $ck$No se aceptan animales$ck$, $ck$No se puede subir a las pirámides$ck$, $ck$No se permite videocámara profesional o trípode$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Barco Pirata Cancún$ck$,
  $ck$barco-pirata-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Divertido tour cargado de acción y aventura a bordo de un Barco Pirata, con cena, espectáculo y fiesta para toda la familia.$ck$,
  $ck$Vive una noche de aventura a bordo de un barco pirata en la costa de Cancún. Disfruta de cena, show en vivo, música y ambiente familiar en un recorrido por el Caribe. Ideal para niños y adultos que buscan una experiencia diferente al atardecer o en horario nocturno.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1800,
  null,
  $ck$4–5 horas$ck$,
  array[$ck$Traslado o encuentro en punto de embarque en Cancún$ck$, $ck$Embarque y bienvenida a bordo$ck$, $ck$Navegación por la costa con música y animación$ck$, $ck$Cena y espectáculo de piratas$ck$, $ck$Tiempo de baile y fiesta a bordo$ck$, $ck$Regreso a puerto y fin del tour$ck$]::text[],
  array[$ck$Embarque en barco pirata$ck$, $ck$Cena a bordo (menú del tour)$ck$, $ck$Espectáculo y animación$ck$, $ck$Bebidas según paquete (consulta al cotizar)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Propinas$ck$, $ck$Fotos y videos profesionales$ck$, $ck$Traslado hotel–puerto (según paquete)$ck$, $ck$Consumos extras no incluidos en el menú$ck$]::text[],
  array[$ck$Ropa cómoda y calzado antideslizante$ck$, $ck$Llevar identificación$ck$, $ck$Ideal con familia y grupos$ck$, $ck$Confirma horario de embarque con anticipación$ck$]::text[],
  array[$ck$Horarios sujetos a disponibilidad y condiciones del mar$ck$, $ck$Reservar con anticipación, especialmente en temporada alta$ck$, $ck$Detalles de menú y bebidas se confirman al cotizar$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Catamarán y Snorkel Isla Mujeres$ck$,
  $ck$catamaran-snorkel-isla-mujeres$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Navega por la costa de Cancún e Isla Mujeres en catamarán, surcando el mar color turquesa.$ck$,
  $ck$Navega en catamarán desde Cancún hacia Isla Mujeres por aguas turquesas del Caribe. Combina snorkel en arrecife, tiempo libre en la isla y regreso con ambiente a bordo. Una de las experiencias más populares de la zona hotelera.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1500,
  null,
  $ck$7–8 horas$ck$,
  array[$ck$Pick-up o encuentro en muelle de Cancún$ck$, $ck$Navegación en catamarán hacia zona de snorkel$ck$, $ck$Snorkel en arrecife (tiempo en agua según condiciones)$ck$, $ck$Llegada a Isla Mujeres y tiempo libre$ck$, $ck$Regreso a Cancún a bordo del catamarán$ck$]::text[],
  array[$ck$Traslado en catamarán$ck$, $ck$Equipo de snorkel (según operador)$ck$, $ck$Chaleco salvavidas$ck$, $ck$Guía / tripulación$ck$, $ck$Tiempo libre en Isla Mujeres$ck$]::text[],
  array[$ck$Alimentos y bebidas extras en la isla$ck$, $ck$Propinas$ck$, $ck$Lockers y extras de playa$ck$, $ck$Impuestos o cuotas portuarias no listadas$ck$]::text[],
  array[$ck$Traje de baño, toalla y bloqueador biodegradable$ck$, $ck$Saber nadar es recomendable para snorkel$ck$, $ck$Llevar efectivo para compras en la isla$ck$, $ck$Gorra y lentes de sol$ck$]::text[],
  array[$ck$El snorkel depende del oleaje y la visibilidad$ck$, $ck$Salidas diarias sujetas a clima$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Tulum & Xenses Todo Incluido$ck$,
  $ck$tulum-xenses-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Combina la zona arqueológica de Tulum con el parque Xenses, donde nada es lo que parece.$ck$,
  $ck$Un día completo que une historia maya y diversión sensorial: visita la zona arqueológica de Tulum frente al mar Caribe y continúa en Xenses, el parque donde la percepción se pone a prueba con actividades interactivas para toda la familia.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2800,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Salida desde Cancún / Riviera Maya$ck$, $ck$Visita a la zona arqueológica de Tulum$ck$, $ck$Traslado a Xenses$ck$, $ck$Actividades y atracciones del parque$ck$, $ck$Tiempo para comida (según paquete)$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Entrada a Tulum (según paquete)$ck$, $ck$Entrada a Xenses$ck$, $ck$Guía o asistencia en español$ck$, $ck$Actividades del parque según tarifa$ck$]::text[],
  array[$ck$Alimentos y bebidas no incluidos en el paquete$ck$, $ck$Propinas$ck$, $ck$Fotos profesionales$ck$, $ck$Souvenirs y extras opcionales$ck$]::text[],
  array[$ck$Ropa cómoda, zapatos para caminar y traje de baño$ck$, $ck$Bloqueador y repelente biodegradables$ck$, $ck$Llevar efectivo y cambio de ropa$ck$, $ck$Llegar con tiempo al punto de encuentro$ck$]::text[],
  array[$ck$Día completo: se recomienda buen estado físico$ck$, $ck$Horarios de Tulum y Xenses sujetos a operación del día$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Travesía Romántica en Cancún$ck$,
  $ck$travesia-romantica-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$El tour más romántico del Caribe Mexicano. Recorrido por la Laguna Nichupté al atardecer.$ck$,
  $ck$Recorrido en lancha o embarcación por la Laguna Nichupté al atardecer, con ambiente íntimo, música suave y vistas del skyline de Cancún. Perfecto para parejas, aniversarios y propuestas.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1200,
  null,
  $ck$2–3 horas$ck$,
  array[$ck$Encuentro en muelle o punto acordado$ck$, $ck$Embarque y salida por Laguna Nichupté$ck$, $ck$Recorrido al atardecer con paradas fotográficas$ck$, $ck$Brindis o momento especial (según paquete)$ck$, $ck$Regreso al muelle$ck$]::text[],
  array[$ck$Recorrido en embarcación$ck$, $ck$Capitán / guía$ck$, $ck$Ambiente romántico a bordo$ck$, $ck$Chalecos salvavidas$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Cena completa (salvo paquete que la incluya)$ck$, $ck$Flores, fotos o extras de propuesta (opcionales)$ck$, $ck$Propinas$ck$, $ck$Traslado hotel–muelle (según paquete)$ck$]::text[],
  array[$ck$Ropa elegante casual$ck$, $ck$Llegar 15 minutos antes del embarque$ck$, $ck$Reservar con anticipación para horarios de atardecer$ck$, $ck$Indica si es aniversario o propuesta al cotizar$ck$]::text[],
  array[$ck$Sujeto a condiciones climáticas$ck$, $ck$Cupo limitado por embarcación$ck$, $ck$Mejor experiencia en temporada de atardeceres despejados$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xcaret Plus con Transportación$ck$,
  $ck$xcaret-plus-transportacion$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$La experiencia más completa en Xcaret con Área Plus, ríos subterráneos y comida buffet.$ck$,
  $ck$Disfruta Xcaret con acceso Área Plus: ríos subterráneos, show nocturno, buffet y beneficios adicionales del paquete Plus. Incluye transportación desde Cancún y zona hotelera para un día sin preocupaciones.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  3200,
  null,
  $ck$12–14 horas$ck$,
  array[$ck$Pick-up en hotel de Cancún / Riviera Maya$ck$, $ck$Llegada a Xcaret y acceso Área Plus$ck$, $ck$Ríos subterráneos, playa y atracciones del parque$ck$, $ck$Comida buffet (según paquete)$ck$, $ck$Show nocturno de México Espectacular$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transportación redonda$ck$, $ck$Entrada Xcaret Plus (según tarifa del día)$ck$, $ck$Acceso a atracciones incluidas en Plus$ck$, $ck$Comida buffet (según paquete)$ck$, $ck$Show nocturno$ck$]::text[],
  array[$ck$Actividades opcionales con costo extra$ck$, $ck$Propinas$ck$, $ck$Fotos y recuerdos$ck$, $ck$Bebidas alcohólicas no incluidas en el paquete$ck$]::text[],
  array[$ck$Traje de baño, toalla y ropa cómoda$ck$, $ck$Zapatos acuáticos o sandalias seguras$ck$, $ck$Bloqueador biodegradable obligatorio$ck$, $ck$Llegar con tiempo; el día es largo$ck$]::text[],
  array[$ck$Operación sujeta a horarios del parque$ck$, $ck$Reservar con anticipación en temporada alta$ck$, $ck$Lleva identificación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Chichén Itzá Todo Incluido desde Cancún$ck$,
  $ck$chichen-itza-desde-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Visita Chichén Itzá, un cenote y el pueblo mágico de Valladolid. Sale todos los días.$ck$,
  $ck$Recorrido regular a Chichén Itzá saliendo todos los días desde Cancún. Incluye zona arqueológica, visita a un cenote de la zona maya y paseo por el pueblo mágico de Valladolid. Guía bilingüe y transporte en autobús de lujo.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  3060,
  null,
  $ck$13–14 horas$ck$,
  array[$ck$Salida de Cancún a las 7:00 a.m.$ck$, $ck$Visita al cenote (comida y nado)$ck$, $ck$Visita a la zona arqueológica de Chichén Itzá$ck$, $ck$Visita al pueblo mágico de Valladolid$ck$, $ck$Regreso al hotel entre 8:00 y 9:00 p.m.$ck$]::text[],
  array[$ck$Transportación en autobús de lujo$ck$, $ck$Desayuno gourmet a bordo (según operador)$ck$, $ck$Guía profesional bilingüe$ck$, $ck$Entrada a Chichén Itzá$ck$, $ck$Entrada al cenote$ck$]::text[],
  array[$ck$Renta de chalecos y lockers en cenote$ck$, $ck$Almuerzo completo (según paquete)$ck$, $ck$Propinas$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Ropa fresca y zapatos cómodos$ck$, $ck$Traje de baño y toalla$ck$, $ck$Sombrero, gorra y lentes de sol$ck$, $ck$Desayunar antes de salir o a bordo$ck$]::text[],
  array[$ck$Salidas diarias desde Cancún$ck$, $ck$No se puede subir a las pirámides$ck$, $ck$Niños 5–11 años: llevar CURP si aplica promoción$ck$, $ck$Ver también la página de Tours a Chichén Itzá$ck$]::text[],
  true,
  false,
  5
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Excursión Tulum y Cenote desde Cancún$ck$,
  $ck$tulum-cenote-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Recorrido por la zona arqueológica de Tulum y visita a un cenote sagrado.$ck$,
  $ck$Combina la magia de las ruinas de Tulum frente al Caribe con el nado en un cenote sagrado de la zona. Experiencia equilibrada entre cultura, naturaleza y tiempo para fotos, ideal para familias y viajeros de primer viaje.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1900,
  null,
  $ck$9–11 horas$ck$,
  array[$ck$Pick-up en hotel de Cancún$ck$, $ck$Visita a la zona arqueológica de Tulum$ck$, $ck$Tiempo libre para fotos y recorrido$ck$, $ck$Traslado y nado en cenote$ck$, $ck$Tiempo para almorzar (no siempre incluido)$ck$, $ck$Regreso a Cancún$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o conductor-guía$ck$, $ck$Entrada a Tulum (según paquete)$ck$, $ck$Entrada al cenote (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Lockers en cenote$ck$, $ck$Acceso a playa con costo extra en Tulum (si aplica)$ck$]::text[],
  array[$ck$Traje de baño, toalla y ropa cómoda$ck$, $ck$Zapatos para caminar en ruinas$ck$, $ck$Bloqueador biodegradable$ck$, $ck$Efectivo para compras locales$ck$]::text[],
  array[$ck$Mucho sol en Tulum: hidrátate$ck$, $ck$No se sube a las estructuras arqueológicas$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  6
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Tulum y Xel-Há Todo Incluido$ck$,
  $ck$tulum-xel-ha-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Combina Tulum con uno de los parques más emblemáticos de la Riviera Maya.$ck$,
  $ck$Por la mañana explora la zona arqueológica de Tulum y por la tarde sumérgete en Xel-Há, el enorme cenote abierto y parque natural con snorkel, ríos y actividades acuáticas todo incluido según paquete.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2900,
  null,
  $ck$11–13 horas$ck$,
  array[$ck$Salida desde Cancún$ck$, $ck$Visita a Tulum$ck$, $ck$Traslado a Xel-Há$ck$, $ck$Snorkel, nado y atracciones del parque$ck$, $ck$Comida buffet (según paquete)$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Entrada a Tulum (según paquete)$ck$, $ck$Entrada a Xel-Há todo incluido$ck$, $ck$Comida y bebidas según tarifa del parque$ck$, $ck$Guía / asistencia$ck$]::text[],
  array[$ck$Actividades opcionales con costo extra$ck$, $ck$Propinas$ck$, $ck$Fotos profesionales$ck$, $ck$Lockers premium u otros extras$ck$]::text[],
  array[$ck$Traje de baño, toalla y ropa de cambio$ck$, $ck$Zapatos acuáticos$ck$, $ck$Bloqueador biodegradable$ck$, $ck$No uses joyería valiosa en el agua$ck$]::text[],
  array[$ck$Día largo: planifica descanso al regreso$ck$, $ck$Operación sujeta a horarios de Tulum y Xel-Há$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  7
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xel-Há Todo Incluido$ck$,
  $ck$xel-ha-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Paraíso natural y acuario espectacular en la Riviera Maya.$ck$,
  $ck$Día completo en Xel-Há: snorkel en el caletón, flotación por ríos, playas y actividades acuáticas en un entorno natural. Paquete todo incluido con transportación desde Cancún para disfrutar sin preocuparte por extras básicos.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2400,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Pick-up en hotel$ck$, $ck$Llegada a Xel-Há y briefing$ck$, $ck$Snorkel, ríos y actividades del parque$ck$, $ck$Comida buffet y tiempo libre$ck$, $ck$Regreso a Cancún$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Entrada todo incluido a Xel-Há$ck$, $ck$Comida y bebidas según paquete$ck$, $ck$Equipo de snorkel básico (según parque)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Spa, nado con delfines u opcionales$ck$, $ck$Propinas$ck$, $ck$Fotos$ck$, $ck$Lockers premium$ck$]::text[],
  array[$ck$Traje de baño y toalla$ck$, $ck$Bloqueador biodegradable$ck$, $ck$Zapatos acuáticos$ck$, $ck$Repelente si eres sensible a insectos$ck$]::text[],
  array[$ck$Horarios del parque sujetos a temporada$ck$, $ck$Ideal para familias y todos los niveles de natación (con chaleco)$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  8
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xplor Todo Incluido$ck$,
  $ck$xplor-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Aventura con tirolesas, vehículos anfibios y formaciones rocosas milenarias.$ck$,
  $ck$Xplor es aventura en la selva de la Riviera Maya: tirolesas, rafts en ríos subterráneos, vehículos anfibios y cavernas. Paquete todo incluido con transportación para un día lleno de adrenalina controlada y naturaleza.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2600,
  null,
  $ck$9–11 horas$ck$,
  array[$ck$Pick-up en hotel$ck$, $ck$Llegada a Xplor e inducción de seguridad$ck$, $ck$Tirolesas, circuitos y actividades del parque$ck$, $ck$Comida buffet (según paquete)$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Entrada a Xplor todo incluido$ck$, $ck$Equipo de las actividades incluidas$ck$, $ck$Comida y bebidas según tarifa$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Fotos y videos del parque$ck$, $ck$Propinas$ck$, $ck$Actividades no incluidas en la tarifa$ck$, $ck$Lockers premium$ck$]::text[],
  array[$ck$Ropa que se pueda mojar y zapatos cerrados con buen agarre$ck$, $ck$Atar el cabello largo$ck$, $ck$No llevar objetos de valor en los circuitos$ck$, $ck$Buen estado de salud general$ck$]::text[],
  array[$ck$Restricciones de peso, altura y edad en algunas atracciones$ck$, $ck$No recomendado en embarazo o con lesiones recientes$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  9
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xplor Fuego$ck$,
  $ck$xplor-fuego$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$La versión nocturna de Xplor. Aventura cuando la selva cobra vida al caer el sol.$ck$,
  $ck$Vive Xplor de noche: tirolesas, circuitos y atmósfera de fuego y selva al atardecer. Una experiencia diferente para quienes ya conocen el parque de día o buscan adrenalina con un toque espectacular.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2500,
  null,
  $ck$6–8 horas$ck$,
  array[$ck$Pick-up por la tarde desde Cancún$ck$, $ck$Llegada a Xplor Fuego$ck$, $ck$Actividades nocturnas del parque$ck$, $ck$Cena buffet (según paquete)$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Entrada a Xplor Fuego$ck$, $ck$Equipo de actividades incluidas$ck$, $ck$Cena según tarifa$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Fotos profesionales$ck$, $ck$Propinas$ck$, $ck$Extras y souvenirs$ck$, $ck$Bebidas no incluidas en el paquete$ck$]::text[],
  array[$ck$Ropa cómoda que se pueda mojar$ck$, $ck$Zapatos cerrados con buen agarre$ck$, $ck$Llegar descansado: el circuito es activo$ck$, $ck$Revisa restricciones de salud y edad$ck$]::text[],
  array[$ck$Horario vespertino/nocturno$ck$, $ck$Restricciones de peso y altura en atracciones$ck$, $ck$Cupos limitados en temporada alta$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  10
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xenotes desde Cancún$ck$,
  $ck$xenotes-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Visita a varios cenotes con actividades de aventura en medio de la selva.$ck$,
  $ck$Circuito por distintos tipos de cenotes (abiertos, semiabiertos y de caverna) con actividades como rappel, tirolesa, kayak o nado, según el recorrido del día. Naturaleza pura cerca de Cancún, ideal para aventureros.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2200,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Pick-up en hotel de Cancún$ck$, $ck$Llegada a la zona de cenotes$ck$, $ck$Circuito por varios cenotes con actividades$ck$, $ck$Comida ligera o picnic (según paquete)$ck$, $ck$Regreso a Cancún$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Entrada a los cenotes del circuito$ck$, $ck$Equipo de las actividades incluidas$ck$, $ck$Guía de aventura$ck$, $ck$Comida según paquete$ck$]::text[],
  array[$ck$Propinas$ck$, $ck$Fotos$ck$, $ck$Bebidas alcohólicas$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Zapatos que se puedan mojar$ck$, $ck$Bloqueador y repelente biodegradables$ck$, $ck$Buen estado físico moderado$ck$]::text[],
  array[$ck$Edad y peso mínimos en rappel/tirolesa$ck$, $ck$Sujeto a condiciones climáticas$ck$, $ck$No apto para embarazadas en varias actividades$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  11
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Xoximilco Cancún$ck$,
  $ck$xoximilco-cancun$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Experiencia al estilo de la época de oro de México, ideal para grupos y celebraciones.$ck$,
  $ck$Noche al estilo trajineras con música, comida mexicana, bebidas y ambiente de fiesta en Xoximilco Cancún. Perfecto para grupos, despedidas y quienes quieren vivir la tradición de Xochimilco con un toque caribeño.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1700,
  null,
  $ck$4–5 horas$ck$,
  array[$ck$Traslado o encuentro en Xoximilco$ck$, $ck$Embarque en trajinera / experiencia del parque$ck$, $ck$Cena, música en vivo y brindis$ck$, $ck$Ambiente de fiesta y entretenimiento$ck$, $ck$Fin del recorrido y regreso$ck$]::text[],
  array[$ck$Entrada a la experiencia Xoximilco$ck$, $ck$Cena mexicana (según paquete)$ck$, $ck$Bebidas según tarifa$ck$, $ck$Música y animación$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Propinas$ck$, $ck$Consumos premium extras$ck$, $ck$Fotos profesionales$ck$, $ck$Traslado (si no va en el paquete)$ck$]::text[],
  array[$ck$Ropa cómoda o casual de noche$ck$, $ck$Ideal para grupos y celebraciones$ck$, $ck$Llegar con tiempo al punto de encuentro$ck$, $ck$Indica si es celebración especial al cotizar$ck$]::text[],
  array[$ck$Horario vespertino/nocturno$ck$, $ck$Consumo responsable de alcohol$ck$, $ck$Reservar con anticipación para grupos grandes$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  12
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Isla Mujeres Todo Incluido con Delfines$ck$,
  $ck$isla-mujeres-delfines$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Nado con delfines + club de playa en Isla Mujeres.$ck$,
  $ck$Día en Isla Mujeres con nado con delfines y acceso a club de playa todo incluido. Combina una experiencia marina inolvidable con tiempo para relajarte, nadar y disfrutar de la isla.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  3500,
  null,
  $ck$7–9 horas$ck$,
  array[$ck$Traslado o ferry hacia Isla Mujeres$ck$, $ck$Registro en programa de delfines$ck$, $ck$Nado con delfines (sesión programada)$ck$, $ck$Tiempo en club de playa / libre en la isla$ck$, $ck$Regreso a Cancún$ck$]::text[],
  array[$ck$Programa de nado con delfines$ck$, $ck$Acceso a club de playa (según paquete)$ck$, $ck$Traslado marítimo según operador$ck$, $ck$Equipo y briefing de seguridad$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Fotos y videos del nado (suelen ser extras)$ck$, $ck$Propinas$ck$, $ck$Consumos no incluidos en el club$ck$, $ck$Souvenirs$ck$]::text[],
  array[$ck$Traje de baño y toalla$ck$, $ck$No usar joyería ni cremas antes del nado$ck$, $ck$Seguir indicaciones de los entrenadores$ck$, $ck$Llevar efectivo para extras y propinas$ck$]::text[],
  array[$ck$Edad y estatura mínimas para el programa de delfines$ck$, $ck$Restricciones médicas: consulta antes de reservar$ck$, $ck$Cupos limitados por sesión$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  13
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Royal Garrafón Isla Mujeres Todo Incluido$ck$,
  $ck$royal-garrafon-isla-mujeres$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Equilibrio entre relajación y aventura: hamacas, snorkel, kayaks y más.$ck$,
  $ck$Día todo incluido en Royal Garrafón, Isla Mujeres: snorkel, kayaks, hamacas, albercas y vistas al Caribe. Ideal si buscas combinar playa, naturaleza y actividades sin un ritmo agotador.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2000,
  null,
  $ck$7–9 horas$ck$,
  array[$ck$Salida desde Cancún hacia Isla Mujeres$ck$, $ck$Llegada a Royal Garrafón$ck$, $ck$Snorkel, kayak y tiempo libre en el parque$ck$, $ck$Comida y bebidas según paquete$ck$, $ck$Regreso a Cancún$ck$]::text[],
  array[$ck$Entrada a Royal Garrafón$ck$, $ck$Actividades incluidas en el parque$ck$, $ck$Comida y bebidas según tarifa$ck$, $ck$Traslado marítimo (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Spa y actividades premium opcionales$ck$, $ck$Propinas$ck$, $ck$Fotos$ck$, $ck$Lockers premium$ck$]::text[],
  array[$ck$Traje de baño, toalla y bloqueador biodegradable$ck$, $ck$Zapatos acuáticos$ck$, $ck$Gorra y lentes de sol$ck$, $ck$Efectivo para compras en la isla$ck$]::text[],
  array[$ck$Horarios de ferry sujetos a operación del día$ck$, $ck$Reservar con anticipación en temporada alta$ck$, $ck$Ideal para familias$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  14
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Isla Mujeres en Catamarán Todo Incluido$ck$,
  $ck$isla-mujeres-catamaran-todo-incluido$ck$,
  (select id from public.destinos where slug = $ck$cancun$ck$),
  $ck$Aventura todo incluido desde Cancún a Isla Mujeres a bordo de un catamarán.$ck$,
  $ck$Salida en catamarán desde Cancún hacia Isla Mujeres con open bar o bebidas según paquete, snorkel, tiempo libre en la isla y regreso con fiesta a bordo. El clásico tour caribeño todo incluido.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1600,
  null,
  $ck$7–8 horas$ck$,
  array[$ck$Embarque en catamarán en Cancún$ck$, $ck$Navegación y snorkel en arrecife$ck$, $ck$Llegada a Isla Mujeres y tiempo libre$ck$, $ck$Regreso con música y ambiente a bordo$ck$, $ck$Desembarque en Cancún$ck$]::text[],
  array[$ck$Catamarán redondo$ck$, $ck$Snorkel y chaleco$ck$, $ck$Bebidas según paquete (open bar o similar)$ck$, $ck$Tripulación y guía$ck$, $ck$Tiempo libre en Isla Mujeres$ck$]::text[],
  array[$ck$Almuerzo en restaurantes de la isla (salvo que el paquete lo incluya)$ck$, $ck$Propinas$ck$, $ck$Lockers y extras en playa$ck$, $ck$Souvenirs$ck$]::text[],
  array[$ck$Traje de baño, toalla y cambio de ropa$ck$, $ck$Bloqueador biodegradable$ck$, $ck$No olvides efectivo para la isla$ck$, $ck$Protector solar y gorra$ck$]::text[],
  array[$ck$Consumo responsable de alcohol a bordo$ck$, $ck$Snorkel sujeto a condiciones del mar$ck$, $ck$Salidas diarias con cupo limitado$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  15
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour en Catamarán en Cozumel$ck$,
  $ck$catamaran-cozumel$ck$,
  (select id from public.destinos where slug = $ck$cozumel$ck$),
  $ck$Ir en un catamarán en Cozumel es una de las cosas más singulares que hacer en la Riviera Maya y una de las mejores maneras de ver y experimentar las impresionantes aguas turquesas del Mar Caribe.$ck$,
  $ck$Navega las aguas turquesas de Cozumel a bordo de un catamarán y descubre por qué esta isla es famosa en el mundo del mar Caribe. Disfruta de vistas al arrecife, tiempo para snorkel o baño según el paquete, y un ambiente relajado ideal para parejas, familias y viajeros que quieren vivir la isla desde el agua. Una de las formas más singulares de experimentar Cozumel y la Riviera Maya.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1400,
  null,
  $ck$4–6 horas$ck$,
  array[$ck$Encuentro en muelle o punto de embarque en Cozumel$ck$, $ck$Embarque y bienvenida a bordo del catamarán$ck$, $ck$Navegación por la costa y aguas turquesas del Caribe$ck$, $ck$Parada para snorkel o baño (según condiciones y paquete)$ck$, $ck$Tiempo libre a bordo con música y ambiente relajado$ck$, $ck$Regreso al muelle y fin del tour$ck$]::text[],
  array[$ck$Paseo en catamarán$ck$, $ck$Tripulación y asistencia a bordo$ck$, $ck$Chaleco salvavidas$ck$, $ck$Equipo de snorkel (según paquete)$ck$, $ck$Bebidas según tarifa del tour (consulta al cotizar)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Propinas$ck$, $ck$Fotos y videos profesionales$ck$, $ck$Alimentos no incluidos en el paquete$ck$, $ck$Traslado hotel–muelle (según paquete)$ck$, $ck$Extras en playa o muelle$ck$]::text[],
  array[$ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Bloqueador biodegradable (obligatorio en zona de arrecife)$ck$, $ck$Gorra, lentes de sol y calzado antideslizante$ck$, $ck$Saber nadar es recomendable para snorkel$ck$, $ck$Llevar efectivo para propinas y compras$ck$]::text[],
  array[$ck$Salidas sujetas a condiciones del mar y clima$ck$, $ck$El snorkel depende de oleaje y visibilidad del día$ck$, $ck$Respeta el arrecife: no tocar coral ni vida marina$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Uxmal y Museo del Chocolate desde Mérida$ck$,
  $ck$uxmal-museo-chocolate$ck$,
  (select id from public.destinos where slug = $ck$merida$ck$),
  $ck$Las edificaciones monumentales de la ciudad maya de Uxmal guardan secretos ancestrales. Destacan la Pirámide del Adivino, el Cuadrángulo de las Monjas y la Casa de las Palomas.$ck$,
  $ck$Descubre Uxmal, una de las ciudades mayas más impresionantes de Yucatán, con su arquitectura del estilo Puuc. Recorre la Pirámide del Adivino, el Cuadrángulo de las Monjas y la Casa de las Palomas, y complementa la experiencia con una visita al Museo del Chocolate, donde conocerás la historia y el sabor del cacao en la cultura maya.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1800,
  null,
  $ck$7–9 horas$ck$,
  array[$ck$Pick-up en hotel o punto de encuentro en Mérida$ck$, $ck$Traslado hacia la zona Puuc$ck$, $ck$Visita guiada a Uxmal (Pirámide del Adivino y principales estructuras)$ck$, $ck$Tiempo libre para fotos y recorrido$ck$, $ck$Visita al Museo del Chocolate$ck$, $ck$Regreso a Mérida$ck$]::text[],
  array[$ck$Transporte redondo desde Mérida$ck$, $ck$Guía o asistencia en español$ck$, $ck$Entrada a Uxmal (según paquete)$ck$, $ck$Entrada al Museo del Chocolate (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs y consumo en el museo$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Ropa cómoda y zapatos para caminar$ck$, $ck$Sombrero, gorra, lentes de sol y bloqueador$ck$, $ck$Llevar agua y efectivo$ck$, $ck$Llegar con tiempo al punto de encuentro$ck$]::text[],
  array[$ck$No se puede subir a las pirámides$ck$, $ck$Mucho sol en la zona arqueológica: hidrátate$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Chichén Itzá + Pueblos Mágicos$ck$,
  $ck$chichen-itza-pueblos-magicos$ck$,
  (select id from public.destinos where slug = $ck$merida$ck$),
  $ck$La perfecta combinación: zona arqueológica de Chichén Itzá, la ciudad amarilla de Izamal, Valladolid y un baño en el cenote Ik Kil.$ck$,
  $ck$Un día completo que une maravilla arqueológica y encanto colonial: Chichén Itzá, nado en el cenote Ik Kil, paseo por Valladolid y la mágica Izamal, la ciudad amarilla. Ideal si quieres ver lo mejor del oriente de Yucatán saliendo desde Mérida.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2400,
  null,
  $ck$12–14 horas$ck$,
  array[$ck$Salida temprana desde Mérida$ck$, $ck$Visita a la zona arqueológica de Chichén Itzá$ck$, $ck$Nado en el cenote Ik Kil$ck$, $ck$Paseo por el pueblo mágico de Valladolid$ck$, $ck$Visita a Izamal, la ciudad amarilla$ck$, $ck$Regreso a Mérida$ck$]::text[],
  array[$ck$Transporte redondo desde Mérida$ck$, $ck$Guía profesional (según paquete)$ck$, $ck$Entrada a Chichén Itzá (según paquete)$ck$, $ck$Entrada al cenote Ik Kil (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Lockers y renta de chalecos en el cenote$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Ropa fresca, zapatos cómodos y traje de baño$ck$, $ck$Toalla, muda de ropa y bloqueador$ck$, $ck$Sombrero y lentes de sol$ck$, $ck$Desayunar antes de salir: el día es largo$ck$]::text[],
  array[$ck$Día completo: se recomienda buen estado físico$ck$, $ck$No se puede subir a las pirámides de Chichén Itzá$ck$, $ck$Horarios sujetos a operación de cada sitio$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Río Lagartos y Las Coloradas desde Mérida$ck$,
  $ck$rio-lagartos-coloradas$ck$,
  (select id from public.destinos where slug = $ck$merida$ck$),
  $ck$Contacto con la naturaleza: paseo en lancha por la reserva de Río Lagartos (cocodrilos y aves) + los impresionantes colores de Las Coloradas.$ck$,
  $ck$Sal hacia el norte de Yucatán y vive un día de naturaleza: paseo en lancha por la Reserva de la Biosfera Ría Lagartos, avistamiento de aves y cocodrilos, y las icónicas aguas rosadas de Las Coloradas. Una de las experiencias más fotogénicas del estado.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2200,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Pick-up en Mérida$ck$, $ck$Traslado a Río Lagartos / Ría Lagartos$ck$, $ck$Paseo en lancha por la reserva (aves y fauna)$ck$, $ck$Visita a Las Coloradas y tiempo para fotos$ck$, $ck$Tiempo para comida local (no siempre incluida)$ck$, $ck$Regreso a Mérida$ck$]::text[],
  array[$ck$Transporte redondo desde Mérida$ck$, $ck$Paseo en lancha por la reserva (según paquete)$ck$, $ck$Guía o capitán local$ck$, $ck$Visita a Las Coloradas$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Entradas o cuotas locales no listadas$ck$, $ck$Extras fotográficos$ck$]::text[],
  array[$ck$Ropa cómoda, gorra y bloqueador$ck$, $ck$Repelente de insectos$ck$, $ck$Llevar agua y efectivo$ck$, $ck$Binoculares o cámara con buen zoom (opcional)$ck$]::text[],
  array[$ck$Avistamiento de fauna sujeto a temporada y condiciones$ck$, $ck$Respetar la reserva: no molestar a la fauna$ck$, $ck$Día largo con trayectos por carretera$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Cenotes Mérida y Homún$ck$,
  $ck$cenotes-merida-homun$ck$,
  (select id from public.destinos where slug = $ck$merida$ck$),
  $ck$Visita a los hermosos cenotes de Homún (Cascabel, Chaksikín y Pool Cocom) en un recorrido en truck por rieles.$ck$,
  $ck$Explora los cenotes de Homún en un recorrido típico en truck sobre rieles. Visita varios cenotes —entre ellos Cascabel, Chaksikín y Pool Cocom— para nadar en aguas cristalinas en un entorno natural y familiar, ideal para un día de frescura cerca de Mérida.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1200,
  null,
  $ck$6–8 horas$ck$,
  array[$ck$Pick-up en hotel o punto de encuentro en Mérida$ck$, $ck$Traslado a Homún$ck$, $ck$Recorrido en truck por rieles entre cenotes$ck$, $ck$Nado en cenotes Cascabel, Chaksikín y Pool Cocom (u otros del circuito)$ck$, $ck$Tiempo libre y regreso a Mérida$ck$]::text[],
  array[$ck$Transporte redondo desde Mérida (según paquete)$ck$, $ck$Recorrido en truck por rieles$ck$, $ck$Acceso a los cenotes del circuito$ck$, $ck$Chaleco salvavidas donde aplique$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Lockers y renta de equipo extra$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Calzado que se pueda mojar$ck$, $ck$Bloqueador y repelente biodegradables$ck$, $ck$No llevar objetos de valor al agua$ck$]::text[],
  array[$ck$Saber nadar es recomendable; usa chaleco si lo necesitas$ck$, $ck$Algunos cenotes son de caverna: no aptos para claustrofobia severa$ck$, $ck$Reservar con anticipación los fines de semana$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour a Celestún desde Mérida$ck$,
  $ck$celestun-desde-merida$ck$,
  (select id from public.destinos where slug = $ck$merida$ck$),
  $ck$Visita al puerto de pescadores y al estero, hogar de una gran cantidad de aves, especialmente el flamenco rosa.$ck$,
  $ck$Viaja al puerto de Celestún y navega por el estero de la Reserva de la Biosfera, hogar de miles de aves y del icónico flamenco rosa. Combina naturaleza, paisaje costero y el ambiente tranquilo de un pueblo de pescadores en la costa de Yucatán.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1600,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Pick-up en Mérida$ck$, $ck$Traslado a Celestún$ck$, $ck$Paseo en lancha por el estero (flamencos y aves)$ck$, $ck$Parada en el “ojo de agua” o manglar (según ruta del día)$ck$, $ck$Tiempo libre en el puerto / playa$ck$, $ck$Regreso a Mérida$ck$]::text[],
  array[$ck$Transporte redondo desde Mérida$ck$, $ck$Paseo en lancha por el estero (según paquete)$ck$, $ck$Guía o capitán local$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Entradas o cuotas locales no listadas$ck$, $ck$Actividades extras en playa$ck$]::text[],
  array[$ck$Ropa cómoda, gorra y bloqueador$ck$, $ck$Binoculares o cámara (opcional)$ck$, $ck$Repelente si visitas manglar$ck$, $ck$Efectivo para comida local de mariscos$ck$]::text[],
  array[$ck$Avistamiento de flamencos sujeto a temporada y marea$ck$, $ck$Respetar la fauna: no alimentar ni acosar a las aves$ck$, $ck$Condiciones climáticas pueden modificar la ruta en lancha$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Ruinas de Edzná en Campeche$ck$,
  $ck$ruinas-edzna-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Edzná significa “La casa de los Itzáes”. Fue un importante asentamiento Maya con una mezcla de estilos arquitectónicos.$ck$,
  $ck$Visita Edzná, “La casa de los Itzáes”, uno de los asentamientos mayas más importantes de Campeche. Admira su mezcla de estilos arquitectónicos, la imponente Acrópolis y el sistema hidráulico que hace de este sitio una visita esencial cerca de la capital del estado.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1200,
  null,
  $ck$5–7 horas$ck$,
  array[$ck$Pick-up en hotel o punto de encuentro en Campeche$ck$, $ck$Traslado a la zona arqueológica de Edzná$ck$, $ck$Visita guiada a las principales estructuras$ck$, $ck$Tiempo libre para fotos y recorrido$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo desde Campeche$ck$, $ck$Guía o asistencia en español$ck$, $ck$Entrada a Edzná (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Ropa cómoda y zapatos para caminar$ck$, $ck$Sombrero, bloqueador y agua$ck$, $ck$Llevar efectivo para compras locales$ck$, $ck$Llegar con tiempo al punto de encuentro$ck$]::text[],
  array[$ck$No se puede subir a todas las estructuras$ck$, $ck$Mucho sol en el sitio: hidrátate$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$City Tour por la Ciudad de Campeche$ck$,
  $ck$city-tour-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Recorrido por la ciudad amurallada, con su historia de piratas y su arquitectura colonial.$ck$,
  $ck$Recorre San Francisco de Campeche, ciudad Patrimonio de la Humanidad: murallas, baluartes, calles coloniales e historia de piratas. Un city tour ideal para conocer el centro histórico, la gastronomía local y la brisa del Golfo de México.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  800,
  null,
  $ck$3–4 horas$ck$,
  array[$ck$Encuentro en punto céntrico o hotel$ck$, $ck$Recorrido por el centro histórico amurallado$ck$, $ck$Visita a baluartes y miradores principales$ck$, $ck$Paradas fotográficas en plazas y calles coloniales$ck$, $ck$Fin del tour en zona céntrica$ck$]::text[],
  array[$ck$Guía local$ck$, $ck$Recorrido por sitios emblemáticos$ck$, $ck$Transporte interno según modalidad del tour$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Entradas a museos no listados$ck$, $ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Compras personales$ck$]::text[],
  array[$ck$Calzado cómodo para caminar$ck$, $ck$Gorra y bloqueador$ck$, $ck$Cámara o celular con buena batería$ck$, $ck$Efectivo para antojitos locales$ck$]::text[],
  array[$ck$Duración y ruta pueden variar por tráfico o eventos$ck$, $ck$Ideal como primera actividad en Campeche$ck$, $ck$Reservar con anticipación en temporada alta$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$City Tour Nocturno en Campeche$ck$,
  $ck$city-tour-nocturno-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Tour panorámico nocturno admirando la arquitectura de la ciudad y la puesta de sol desde el malecón.$ck$,
  $ck$Descubre Campeche al caer la tarde: arquitectura iluminada, ambiente del centro histórico y puesta de sol desde el malecón. Un recorrido panorámico nocturno romántico y fotogénico, perfecto para parejas y viajeros que ya recorrieron la ciudad de día.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  750,
  null,
  $ck$2–3 horas$ck$,
  array[$ck$Encuentro en punto acordado$ck$, $ck$Recorrido panorámico por la ciudad iluminada$ck$, $ck$Parada en el malecón para la puesta de sol$ck$, $ck$Vista de murallas y monumentos de noche$ck$, $ck$Regreso al punto de encuentro$ck$]::text[],
  array[$ck$Transporte panorámico (según paquete)$ck$, $ck$Guía o conductor-guía$ck$, $ck$Paradas fotográficas programadas$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Cena y bebidas$ck$, $ck$Propinas$ck$, $ck$Entradas a espectáculos o museos$ck$, $ck$Extras personales$ck$]::text[],
  array[$ck$Ropa ligera para la brisa del malecón$ck$, $ck$Llegar 10 minutos antes del horario$ck$, $ck$Ideal con cámara para fotos nocturnas$ck$, $ck$Confirma el horario de salida según la temporada$ck$]::text[],
  array[$ck$Horario sujeto a la hora de puesta de sol$ck$, $ck$Cupos limitados por vehículo$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour a Calakmul y Balamkú desde Campeche$ck$,
  $ck$calakmul-balamku-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Visita a Calakmul (uno de los centros políticos más importantes del periodo Clásico Maya) y Balamkú.$ck$,
  $ck$Día completo hacia la selva campechana para visitar Calakmul, uno de los grandes centros políticos del Clásico Maya, y Balamkú, famoso por su friso policromo. Experiencia de naturaleza, arqueología y selva en la Reserva de la Biosfera de Calakmul.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2800,
  null,
  $ck$12–14 horas$ck$,
  array[$ck$Salida muy temprana desde Campeche$ck$, $ck$Visita a Balamkú$ck$, $ck$Ingreso a la zona de Calakmul y recorrido por la selva$ck$, $ck$Subida a estructuras principales (según normativa)$ck$, $ck$Tiempo para comida (no siempre incluida)$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo desde Campeche$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a Calakmul y Balamkú (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Permisos o cuotas extras no listadas$ck$, $ck$Hospedaje$ck$]::text[],
  array[$ck$Salida muy temprana: descansa la noche anterior$ck$, $ck$Ropa cómoda, repelente y zapatos cerrados$ck$, $ck$Agua, snacks y bloqueador$ck$, $ck$Buen estado físico para caminar en selva$ck$]::text[],
  array[$ck$Día muy largo con bastantes horas de traslado$ck$, $ck$Clima y fauna silvestre: sigue las indicaciones del guía$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Laguna de Términos e Isla Aguada$ck$,
  $ck$laguna-terminos-isla-aguada$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Recorrido en embarcación por la Laguna de Términos, santuario natural con delfines y aves.$ck$,
  $ck$Navega por la Laguna de Términos, uno de los sistemas lagunares más importantes de México, con posibilidad de avistar delfines y aves. Combina naturaleza, embarcación e Isla Aguada en un día de contacto con el ecosistema costero de Campeche.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1900,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Pick-up en Campeche o punto acordado$ck$, $ck$Traslado hacia Isla Aguada / Laguna de Términos$ck$, $ck$Recorrido en embarcación por la laguna$ck$, $ck$Avistamiento de delfines y aves (sujeto a temporada)$ck$, $ck$Tiempo libre / comida local$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Paseo en embarcación$ck$, $ck$Chaleco salvavidas$ck$, $ck$Guía o capitán local$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Fotos profesionales$ck$, $ck$Actividades extras no listadas$ck$]::text[],
  array[$ck$Traje de baño, toalla y ropa cómoda$ck$, $ck$Bloqueador y gorra$ck$, $ck$Repelente si hay manglar$ck$, $ck$Cámara con protección para salpicaduras$ck$]::text[],
  array[$ck$Avistamiento de fauna sujeto a condiciones del día$ck$, $ck$Salidas sujetas a clima y estado de la laguna$ck$, $ck$Respetar la vida marina: no alimentar delfines$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Camino Real Artesanal desde Campeche$ck$,
  $ck$camino-real-artesanal$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Tour artesanal y gastronómico por el Camino Real: tejido de sombreros, bordados y gastronomía local.$ck$,
  $ck$Recorre el histórico Camino Real entre Campeche y comunidades artesanales. Conoce el tejido de sombreros de jipijapa, bordados tradicionales y la gastronomía local en un tour cultural ideal para quienes buscan experiencias auténticas lejos del turismo masivo.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1500,
  null,
  $ck$7–9 horas$ck$,
  array[$ck$Salida desde Campeche$ck$, $ck$Visita a talleres artesanales (sombreros, bordados)$ck$, $ck$Demostraciones y tiempo para compras responsables$ck$, $ck$Parada gastronómica con sabores locales$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía cultural$ck$, $ck$Visitas a talleres programados$ck$, $ck$Degustación básica (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Compras de artesanías$ck$, $ck$Comidas completas no incluidas en el paquete$ck$, $ck$Propinas$ck$, $ck$Extras personales$ck$]::text[],
  array[$ck$Interés por cultura y artesanía local$ck$, $ck$Efectivo para apoyar a artesanos$ck$, $ck$Ropa cómoda y calzado cerrado$ck$, $ck$Respeto a las comunidades visitadas$ck$]::text[],
  array[$ck$Ruta y talleres pueden variar según disponibilidad$ck$, $ck$Apoya el comercio justo local$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  5
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour de los Chenes Campeche$ck$,
  $ck$tour-chenes-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Visita a Hochob, Dzibilnocac y Santa Rosa, conocidos por su estilo arquitectónico Chenes.$ck$,
  $ck$Explora la región de los Chenes, famosa por sus fachadas zoomorfas y el estilo arquitectónico maya característico. Visita sitios como Hochob, Dzibilnocac y Santa Rosa Xtampak (según ruta del día) en un recorrido arqueológico menos masificado y muy fotogénico.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2000,
  null,
  $ck$9–11 horas$ck$,
  array[$ck$Salida desde Campeche$ck$, $ck$Visita a Hochob$ck$, $ck$Visita a Dzibilnocac$ck$, $ck$Visita a Santa Rosa (según tiempo y ruta)$ck$, $ck$Tiempo para comida y regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a zonas arqueológicas (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Zapatos cerrados para terreno irregular$ck$, $ck$Repelente, bloqueador y mucha agua$ck$, $ck$Sombrero y ropa ligera de manga larga$ck$, $ck$Buen estado físico para caminatas cortas$ck$]::text[],
  array[$ck$Sitios con menos infraestructura turística$ck$, $ck$Orden de visitas sujeto a logística del día$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  6
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Kabah y Uxmal desde Campeche$ck$,
  $ck$kabah-uxmal-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Recorrido por Edzná, Kabah y Uxmal en un solo día.$ck$,
  $ck$Un recorrido arqueológico intensivo que combina Edzná, Kabah y Uxmal en un solo día desde Campeche. Ideal para amantes de la historia maya que quieren maximizar sitios Puuc y de la región en una salida completa.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2200,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Salida temprana desde Campeche$ck$, $ck$Visita a Edzná$ck$, $ck$Visita a Kabah$ck$, $ck$Visita a Uxmal$ck$, $ck$Tiempo para comida y regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo desde Campeche$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a los sitios (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Guía especializado adicional no listado$ck$, $ck$Extras personales$ck$]::text[],
  array[$ck$Día largo: desayuna bien y lleva snacks$ck$, $ck$Ropa cómoda, bloqueador y agua$ck$, $ck$Zapatos para caminar en ruinas$ck$, $ck$Prioriza fotos en cada sitio por el tiempo limitado$ck$]::text[],
  array[$ck$Ritmo activo; no es un tour relajado$ck$, $ck$No se sube a todas las estructuras$ck$, $ck$Horarios sujetos a operación de cada zona$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  7
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour a Uxmal con dejada en Mérida desde Campeche$ck$,
  $ck$uxmal-dejada-merida$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Visita a Uxmal (sitio Premium de la región Puuc) con opción de quedarse en Mérida.$ck$,
  $ck$Sal desde Campeche hacia Uxmal, uno de los sitios premium de la región Puuc, y al finalizar el recorrido continúa hacia Mérida para quedarte allí. Ideal si tu itinerario conecta Campeche con la capital yucateca.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1800,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Pick-up en Campeche$ck$, $ck$Traslado y visita a Uxmal$ck$, $ck$Tiempo libre / comida según paquete$ck$, $ck$Continuación del viaje hacia Mérida$ck$, $ck$Dejada en hotel o punto acordado en Mérida$ck$]::text[],
  array[$ck$Transporte Campeche – Uxmal – Mérida$ck$, $ck$Entrada a Uxmal (según paquete)$ck$, $ck$Guía o asistencia$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Hospedaje en Mérida$ck$, $ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Ten listo tu equipaje si no regresas a Campeche$ck$, $ck$Confirma dirección exacta de dejada en Mérida$ck$, $ck$Ropa cómoda y bloqueador para Uxmal$ck$, $ck$Agua y snacks para el trayecto$ck$]::text[],
  array[$ck$Este tour termina en Mérida (one-way)$ck$, $ck$Coordina check-in de hotel en Mérida con anticipación$ck$, $ck$Reservar con 48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  8
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Estilo Petén y Río Bec (2 días)$ck$,
  $ck$peten-rio-bec-2-dias$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Tour de 2 días a Chicanná, Becán, Xpujil, Calakmul y Balamkú.$ck$,
  $ck$Circuito de 2 días por la región Río Bec y Petén campechano: Chicanná, Becán, Xpujil, Calakmul y Balamkú. Perfecto para viajeros que quieren profundizar en la arqueología del sur de Campeche sin prisas de un solo día.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  4500,
  null,
  $ck$2 días$ck$,
  array[$ck$Día 1: salida desde Campeche, visitas a Chicanná, Becán y Xpujil, pernocta en la zona$ck$, $ck$Día 2: Calakmul y Balamkú, regreso a Campeche$ck$, $ck$Comidas y horarios exactos se confirman al cotizar$ck$]::text[],
  array[$ck$Transporte durante el circuito$ck$, $ck$1 noche de hospedaje (según paquete)$ck$, $ck$Entradas a zonas arqueológicas (según paquete)$ck$, $ck$Guía o asistencia$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Algunas comidas no listadas en el paquete$ck$, $ck$Propinas$ck$, $ck$Gastos personales$ck$, $ck$Actividades opcionales$ck$]::text[],
  array[$ck$Equipaje ligero para 2 días$ck$, $ck$Repelente, bloqueador y ropa de selva$ck$, $ck$Buen estado físico y espíritu aventurero$ck$, $ck$Documentos de identificación$ck$]::text[],
  array[$ck$Itinerario sujeto a clima y logística local$ck$, $ck$Hospedaje en zona con servicios limitados$ck$, $ck$Reservar con varios días de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  9
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Edzná y Santa Rosa Xtampak$ck$,
  $ck$edzna-santa-rosa-xtampak$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Visita a dos grandes capitales regionales: Edzná y Santa Rosa Xtampak.$ck$,
  $ck$Combina dos grandes capitales regionales mayas: Edzná y Santa Rosa Xtampak. Un día de arqueología campechana con menos multitudes, ideal para viajeros que buscan sitios con gran valor histórico y arquitectónico.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1700,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Pick-up en Campeche$ck$, $ck$Visita a Edzná$ck$, $ck$Traslado a Santa Rosa Xtampak$ck$, $ck$Recorrido por el sitio$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a ambos sitios (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Ropa cómoda, gorra y bloqueador$ck$, $ck$Agua abundante y snacks$ck$, $ck$Zapatos cerrados para terreno irregular$ck$, $ck$Repelente recomendado$ck$]::text[],
  array[$ck$Santa Rosa Xtampak puede tener acceso más rústico$ck$, $ck$Orden de visitas sujeto a logística$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  10
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour a Palenque desde Campeche$ck$,
  $ck$palenque-desde-campeche$ck$,
  (select id from public.destinos where slug = $ck$campeche$ck$),
  $ck$Recorrido por la antigua ciudad de Palenque, una de las grandes capitales del periodo Clásico Maya.$ck$,
  $ck$Viaje de día completo desde Campeche hacia Palenque, Chiapas: una de las grandes capitales del Clásico Maya, envuelta en selva y famosa por el Templo de las Inscripciones y el Palacio. Experiencia intensa de traslado y arqueología de primer nivel.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2600,
  null,
  $ck$12–14 horas$ck$,
  array[$ck$Salida muy temprana desde Campeche$ck$, $ck$Traslado hacia Palenque, Chiapas$ck$, $ck$Visita a la zona arqueológica de Palenque$ck$, $ck$Tiempo libre / comida$ck$, $ck$Regreso a Campeche$ck$]::text[],
  array[$ck$Transporte redondo Campeche – Palenque$ck$, $ck$Guía o asistencia$ck$, $ck$Entrada a Palenque (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Museo de sitio u opcionales no listados$ck$, $ck$Hospedaje$ck$]::text[],
  array[$ck$Día muy largo: descansa bien la noche anterior$ck$, $ck$Ropa ligera, repelente y zapatos para selva$ck$, $ck$Agua, snacks y bloqueador$ck$, $ck$Documentos por cruce de estados$ck$]::text[],
  array[$ck$Muchas horas de camino de ida y vuelta$ck$, $ck$Clima húmedo y caluroso en Palenque$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  11
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Cañón del Sumidero$ck$,
  $ck$canon-del-sumidero$ck$,
  (select id from public.destinos where slug = $ck$chiapas$ck$),
  $ck$Paseo en lancha por el imponente Cañón del Sumidero, con paredes de hasta 1,000 m y fauna del río Grijalva.$ck$,
  $ck$Navega el río Grijalva entre las paredes del Cañón del Sumidero, uno de los paisajes más icónicos de Chiapas. Observa cascadas, cuevas y fauna silvestre mientras las formaciones rocosas se elevan cientos de metros. Ideal como primera experiencia al llegar a Tuxtla Gutiérrez o Chiapa de Corzo.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  900,
  null,
  $ck$4–6 horas$ck$,
  array[$ck$Pick-up en hotel o punto de encuentro (Tuxtla / Chiapa de Corzo)$ck$, $ck$Embarque en el muelle de Chiapa de Corzo$ck$, $ck$Paseo en lancha por el Cañón del Sumidero$ck$, $ck$Paradas fotográficas y avistamiento de fauna$ck$, $ck$Regreso al muelle y traslado de regreso$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Paseo en lancha por el cañón$ck$, $ck$Chaleco salvavidas$ck$, $ck$Guía o asistencia$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Entradas a miradores no listados$ck$, $ck$Fotos profesionales$ck$]::text[],
  array[$ck$Ropa cómoda y calzado cerrado$ck$, $ck$Bloqueador, gorra y lentes de sol$ck$, $ck$Llevar agua y efectivo$ck$, $ck$Cámara con buena batería$ck$]::text[],
  array[$ck$Salidas sujetas a nivel del río y clima$ck$, $ck$El paseo en lancha puede mojar: protege electrónicos$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Cascadas de Agua Azul y Misol-Ha$ck$,
  $ck$agua-azul-misol-ha$ck$,
  (select id from public.destinos where slug = $ck$chiapas$ck$),
  $ck$Cascadas turquesas de Agua Azul y la imponente caída de Misol-Ha en un día de naturaleza chiapaneca.$ck$,
  $ck$Descubre dos de las cascadas más famosas de Chiapas: Agua Azul, con sus pozas de color turquesa, y Misol-Ha, una caída de agua que forma una cortina perfecta para fotos. Un día completo de naturaleza, nado (cuando las condiciones lo permiten) y paisaje de selva.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1600,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Salida matutina desde hotel o punto de encuentro$ck$, $ck$Visita a las cascadas de Agua Azul$ck$, $ck$Tiempo para caminar, fotos y nado (si es seguro)$ck$, $ck$Visita a Misol-Ha$ck$, $ck$Tiempo libre / comida y regreso$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o conductor-guía$ck$, $ck$Entradas a cascadas (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Lockers y extras en los parques$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Zapatos antideslizantes para rocas mojadas$ck$, $ck$Bloqueador y repelente biodegradables$ck$, $ck$Efectivo para comida local$ck$]::text[],
  array[$ck$El color y caudal de Agua Azul varían con la temporada de lluvias$ck$, $ck$Nado sujeto a seguridad y normativa del día$ck$, $ck$Camina con precaución en zonas resbalosas$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Zona Arqueológica de Palenque$ck$,
  $ck$palenque-chiapas$ck$,
  (select id from public.destinos where slug = $ck$chiapas$ck$),
  $ck$Recorre la antigua ciudad maya de Palenque, una de las grandes capitales del periodo Clásico, envuelta en selva.$ck$,
  $ck$Explora Palenque, una de las joyas del Clásico Maya: el Templo de las Inscripciones, el Palacio y las estructuras envueltas en vegetación. Combina historia, arquitectura y selva en una experiencia imprescindible del norte de Chiapas.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1100,
  null,
  $ck$4–6 horas$ck$,
  array[$ck$Pick-up en hotel de Palenque o punto de encuentro$ck$, $ck$Ingreso a la zona arqueológica$ck$, $ck$Recorrido por templos y plazas principales$ck$, $ck$Tiempo libre para fotos$ck$, $ck$Opcional: museo de sitio (según paquete)$ck$, $ck$Regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Entrada a la zona arqueológica (según paquete)$ck$, $ck$Guía o asistencia$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Entrada al museo de sitio (si no va en el paquete)$ck$, $ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$]::text[],
  array[$ck$Ropa ligera, repelente y zapatos cerrados$ck$, $ck$Bloqueador, gorra y mucha agua$ck$, $ck$Buen estado físico para subidas y escalones$ck$, $ck$Llevar efectivo$ck$]::text[],
  array[$ck$Clima cálido y húmedo: hidrátate$ck$, $ck$No se puede subir a todas las estructuras$ck$, $ck$Horarios sujetos a operación del INAH$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour San Cristóbal de las Casas + Chamula$ck$,
  $ck$san-cristobal-chamula$ck$,
  (select id from public.destinos where slug = $ck$chiapas$ck$),
  $ck$Pueblos mágicos y cultura viva: San Cristóbal de las Casas y la comunidad indígena de San Juan Chamula.$ck$,
  $ck$Conoce San Cristóbal de las Casas, pueblo mágico de calles empedradas y ambiente colonial en los Altos de Chiapas, y visita San Juan Chamula, donde la cosmovisión maya se vive en rituales y tradiciones únicas. Cultura, artesanía y montaña en un solo recorrido.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1200,
  null,
  $ck$6–8 horas$ck$,
  array[$ck$Encuentro en San Cristóbal de las Casas$ck$, $ck$Recorrido por el centro histórico$ck$, $ck$Visita a San Juan Chamula$ck$, $ck$Tiempo para artesanías y fotos permitidas$ck$, $ck$Regreso a San Cristóbal$ck$]::text[],
  array[$ck$Transporte a comunidades (según paquete)$ck$, $ck$Guía cultural$ck$, $ck$Visitas programadas$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Compras de artesanías$ck$, $ck$Entradas no listadas$ck$]::text[],
  array[$ck$Ropa cómoda y chamarra ligera (clima de montaña)$ck$, $ck$Respeto absoluto en iglesias y ceremonias$ck$, $ck$Pregunta antes de fotografiar personas o templos$ck$, $ck$Efectivo para mercado y artesanos$ck$]::text[],
  array[$ck$En Chamula suele estar prohibido fotografiar el interior del templo$ck$, $ck$Sigue siempre las indicaciones del guía local$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Selva Lacandona$ck$,
  $ck$selva-lacandona$ck$,
  (select id from public.destinos where slug = $ck$chiapas$ck$),
  $ck$Inmersión en la Selva Lacandona: biodiversidad, cultura lacandona y uno de los pulmones verdes más importantes de México.$ck$,
  $ck$Adéntrate en la Selva Lacandona, hogar de una enorme biodiversidad y de comunidades lacandonas. Caminatas, ríos, cascadas o sitios cercanos según el paquete del día. Una experiencia de naturaleza profunda para viajeros que buscan el Chiapas más salvaje y auténtico.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2400,
  null,
  $ck$10–12 horas$ck$,
  array[$ck$Salida temprana desde punto acordado$ck$, $ck$Traslado hacia la zona lacandona$ck$, $ck$Caminata o actividades en selva (según paquete)$ck$, $ck$Encuentro cultural / tiempo en comunidad (si aplica)$ck$, $ck$Visita a cascada o río cercano$ck$, $ck$Regreso$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Guía local de selva$ck$, $ck$Actividades programadas del tour$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Algunas comidas no listadas$ck$, $ck$Propinas$ck$, $ck$Hospedaje (salvo paquete multi-día)$ck$, $ck$Equipo personal de camping o hiking$ck$]::text[],
  array[$ck$Ropa de manga larga, zapatos de trekking y repelente$ck$, $ck$Bloqueador, agua y snacks$ck$, $ck$Mochila ligera y bolsa impermeable$ck$, $ck$Buen estado físico moderado$ck$]::text[],
  array[$ck$Rutas sujetas a clima y permisos locales$ck$, $ck$Respetar la flora, fauna y comunidades$ck$, $ck$No apto para movilidad reducida severa sin aviso previo$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Clásico a Tres Islas Holbox$ck$,
  $ck$clasico-tres-islas-holbox$ck$,
  (select id from public.destinos where slug = $ck$holbox$ck$),
  $ck$Visita a la Isla Pájaros (más de 140 especies de aves), Isla Pasión (marco romántico perfecto) y el ojo de agua Yalahau.$ck$,
  $ck$El clásico de Holbox: recorre en lancha la Isla Pájaros, santuario con más de 140 especies de aves; Isla Pasión, un rincón ideal para fotos y romance; y el ojo de agua Yalahau, manantial de agua dulce en medio de la naturaleza. Una forma perfecta de conocer los alrededores de la isla en un solo día.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1200,
  null,
  $ck$4–6 horas$ck$,
  array[$ck$Encuentro en muelle o punto de embarque en Holbox$ck$, $ck$Embarque y salida en lancha$ck$, $ck$Visita a Isla Pájaros (avistamiento de aves)$ck$, $ck$Parada en Isla Pasión$ck$, $ck$Visita al ojo de agua Yalahau$ck$, $ck$Tiempo para baño / fotos y regreso a Holbox$ck$]::text[],
  array[$ck$Paseo en lancha$ck$, $ck$Capitán / guía local$ck$, $ck$Chaleco salvavidas$ck$, $ck$Visitas a Isla Pájaros, Isla Pasión y Yalahau$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Fotos profesionales$ck$, $ck$Traslado hotel–muelle (según paquete)$ck$]::text[],
  array[$ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Bloqueador biodegradable, gorra y lentes de sol$ck$, $ck$Repelente si eres sensible a insectos$ck$, $ck$Efectivo para propinas y consumos$ck$]::text[],
  array[$ck$Salidas sujetas a clima y estado del mar$ck$, $ck$Respetar la fauna: no molestar aves ni hábitats$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Tiburón Ballena Holbox$ck$,
  $ck$tiburon-ballena-holbox$ck$,
  (select id from public.destinos where slug = $ck$holbox$ck$),
  $ck$Temporada: 17 de mayo al 17 de septiembre. Experiencia llena de emoción en busca de estos gentiles gigantes marinos en las cálidas aguas turquesa de Holbox.$ck$,
  $ck$Vive una de las experiencias más emocionantes del Caribe mexicano: la búsqueda del tiburón ballena en las cálidas aguas turquesas de Holbox. Temporada del 17 de mayo al 17 de septiembre. Nado responsable junto a estos gentiles gigantes marinos, con briefing de seguridad y respeto a la normativa ambiental.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2200,
  null,
  $ck$5–7 horas$ck$,
  array[$ck$Encuentro matutino en Holbox o punto acordado$ck$, $ck$Traslado en embarcación hacia zona de avistamiento$ck$, $ck$Briefing de seguridad y reglas de nado responsable$ck$, $ck$Búsqueda y nado con tiburón ballena (según avistamiento del día)$ck$, $ck$Tiempo a bordo y regreso a Holbox$ck$]::text[],
  array[$ck$Embarcación y tripulación$ck$, $ck$Chaleco salvavidas y equipo básico según operador$ck$, $ck$Guía / briefing de snorkel y seguridad$ck$, $ck$Permisos según paquete$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas no listados$ck$, $ck$Propinas$ck$, $ck$Fotos y videos profesionales$ck$, $ck$Equipo de snorkel premium (si no va incluido)$ck$]::text[],
  array[$ck$Saber nadar es indispensable$ck$, $ck$Traje de baño, toalla y bloqueador biodegradable$ck$, $ck$No usar cremas grasosas antes del nado$ck$, $ck$Llevar efectivo y documento de identificación$ck$]::text[],
  array[$ck$Solo en temporada: 17 de mayo al 17 de septiembre$ck$, $ck$Avistamiento no garantizado al 100% (naturaleza viva)$ck$, $ck$Se debe respetar distancia y reglas de nado con la especie$ck$, $ck$Cupos limitados; reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$La Ruta El Edén – Villahermosa$ck$,
  $ck$ruta-eden-villahermosa$ck$,
  (select id from public.destinos where slug = $ck$tabasco$ck$),
  $ck$Recorrido por las riquezas de Tabasco. Incluye visita al Parque Museo La Venta (cultura Olmeca) y el zoológico con especies de la región como el jaguar y el cocodrilo.$ck$,
  $ck$Descubre por qué Tabasco es “El Edén de México” con un recorrido por Villahermosa centrado en el Parque Museo La Venta, museo al aire libre con los principales vestigios de la cultura olmeca, y el zoológico con especies de la región como el jaguar y el cocodrilo. Ideal para una primera aproximación a la capital tabasqueña.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  900,
  null,
  $ck$4–6 horas$ck$,
  array[$ck$Pick-up en hotel o punto de encuentro en Villahermosa$ck$, $ck$Visita al Parque Museo La Venta (cultura olmeca)$ck$, $ck$Recorrido por las cabezas colosales y estelas$ck$, $ck$Visita al zoológico / área de fauna regional$ck$, $ck$Tiempo libre y regreso al hotel$ck$]::text[],
  array[$ck$Transporte redondo en Villahermosa (según paquete)$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a La Venta y zoológico (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Ropa cómoda y zapatos para caminar$ck$, $ck$Bloqueador, gorra y agua (clima cálido y húmedo)$ck$, $ck$Repelente ligero$ck$, $ck$Efectivo para consumos$ck$]::text[],
  array[$ck$Horarios sujetos a operación de museos y parques$ck$, $ck$Mucho sol y humedad: hidrátate$ck$, $ck$Reservar con 24–48 hrs de anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$La Ruta del Cacao en Villahermosa$ck$,
  $ck$ruta-cacao-villahermosa$ck$,
  (select id from public.destinos where slug = $ck$tabasco$ck$),
  $ck$Visita a Mazateupa (artesanías), iglesia de Cupilco (Virgen de la Asunción) y experiencia relacionada con el cacao.$ck$,
  $ck$Parte del Circuito Agua y Chocolate: visita Mazateupa para conocer artesanías locales, la icónica iglesia de Cupilco dedicada a la Virgen de la Asunción, y una experiencia en torno al cacao, producto emblema de Tabasco. Cultura, fe y chocolate en un mismo recorrido.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1400,
  null,
  $ck$6–8 horas$ck$,
  array[$ck$Salida desde Villahermosa$ck$, $ck$Visita a Mazateupa (artesanías)$ck$, $ck$Parada en la iglesia de Cupilco$ck$, $ck$Experiencia / visita relacionada con el cacao$ck$, $ck$Tiempo para degustación o compras y regreso$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o asistencia$ck$, $ck$Visitas programadas de la ruta$ck$, $ck$Degustación básica de cacao (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Comidas completas no listadas$ck$, $ck$Propinas$ck$, $ck$Compras de artesanías y chocolate$ck$, $ck$Extras personales$ck$]::text[],
  array[$ck$Ropa cómoda y calzado cerrado$ck$, $ck$Interés por gastronomía y cultura local$ck$, $ck$Efectivo para apoyar artesanos$ck$, $ck$Bloqueador y agua$ck$]::text[],
  array[$ck$Orden de paradas sujeto a logística del día$ck$, $ck$Algunas experiencias de cacao requieren reserva previa$ck$, $ck$Reservar con anticipación$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Pantanos de Centla$ck$,
  $ck$pantanos-de-centla$ck$,
  (select id from public.destinos where slug = $ck$tabasco$ck$),
  $ck$Paseo por el humedal más importante del Continente Americano: la Reserva de la Biósfera Pantanos de Centla, ideal para avistamiento de aves.$ck$,
  $ck$Navega por la Reserva de la Biósfera Pantanos de Centla, uno de los humedales más importantes del continente americano. Ideal para amantes de la naturaleza y el avistamiento de aves, con paisajes de ríos, manglares y biodiversidad tabasqueña en estado puro.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1600,
  null,
  $ck$7–9 horas$ck$,
  array[$ck$Pick-up en Villahermosa o punto acordado$ck$, $ck$Traslado hacia la zona de los Pantanos de Centla$ck$, $ck$Embarque y recorrido por el humedal$ck$, $ck$Avistamiento de aves y fauna (sujeto a temporada)$ck$, $ck$Tiempo para comida local y regreso$ck$]::text[],
  array[$ck$Transporte redondo (según paquete)$ck$, $ck$Paseo en embarcación$ck$, $ck$Chaleco salvavidas$ck$, $ck$Guía o capitán local$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Binoculares de renta (si aplica)$ck$, $ck$Extras no listados$ck$]::text[],
  array[$ck$Ropa cómoda de colores neutros para avistamiento$ck$, $ck$Repelente, bloqueador y gorra$ck$, $ck$Binoculares o cámara con zoom (opcional)$ck$, $ck$Calzado que se pueda mojar$ck$]::text[],
  array[$ck$Avistamiento de fauna no garantizado al 100%$ck$, $ck$Salidas sujetas a clima y nivel del agua$ck$, $ck$Respetar la reserva: no molestar a la fauna$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Ruinas de Palenque + Cascadas Misol-Ha y Agua Azul$ck$,
  $ck$palenque-misolha-agua-azul-tabasco$ck$,
  (select id from public.destinos where slug = $ck$tabasco$ck$),
  $ck$Visita a la zona arqueológica de Palenque, Cascada de Misol-Ha y Cascadas de Agua Azul (desde Villahermosa).$ck$,
  $ck$Día completo desde Villahermosa hacia Chiapas: zona arqueológica de Palenque, la imponente Cascada de Misol-Ha y las pozas turquesas de Agua Azul. Cultura maya y naturaleza en un solo recorrido, ideal para viajeros con ganas de un día intenso y memorable.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  2400,
  null,
  $ck$12–14 horas$ck$,
  array[$ck$Salida muy temprana desde Villahermosa$ck$, $ck$Visita a la zona arqueológica de Palenque$ck$, $ck$Parada en Cascada de Misol-Ha$ck$, $ck$Visita a Cascadas de Agua Azul$ck$, $ck$Tiempo para comida / nado (si es seguro) y regreso$ck$]::text[],
  array[$ck$Transporte redondo desde Villahermosa$ck$, $ck$Guía o conductor-guía$ck$, $ck$Entradas a sitios (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Almuerzo y bebidas$ck$, $ck$Propinas$ck$, $ck$Lockers y extras en cascadas$ck$, $ck$Toallas$ck$]::text[],
  array[$ck$Día muy largo: descansa la noche anterior$ck$, $ck$Traje de baño, toalla y muda de ropa$ck$, $ck$Repelente, bloqueador y zapatos antideslizantes$ck$, $ck$Agua y snacks para el trayecto$ck$]::text[],
  array[$ck$Muchas horas de camino de ida y vuelta$ck$, $ck$Color y caudal de Agua Azul varían con la temporada$ck$, $ck$Nado sujeto a seguridad y normativa del día$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.tours (
  titulo, slug, destino_id, descripcion_corta, descripcion_larga, imagenes,
  precio_adulto_mxn, precio_adulto_usd, duracion, itinerario, incluye, no_incluye,
  recomendaciones, importante, activo, destacado, orden
) values (
  $ck$Tour Grutas y Pueblo Mágico$ck$,
  $ck$grutas-pueblo-magico-tabasco$ck$,
  (select id from public.destinos where slug = $ck$tabasco$ck$),
  $ck$Grutas de Coconá, Cascadas de Villa Luz y el Pueblo Mágico de Tapijulapa (calles adoquinadas y gastronomía).$ck$,
  $ck$Combina naturaleza y pueblo mágico: explora las Grutas de Coconá, visita las Cascadas de Villa Luz y pasea por Tapijulapa, con sus calles adoquinadas, ambiente serrano y gastronomía local. Una de las rutas más completas del sur de Tabasco.$ck$,
  $ck$["/placeholder-tour.svg"]$ck$::jsonb,
  1700,
  null,
  $ck$8–10 horas$ck$,
  array[$ck$Salida desde Villahermosa$ck$, $ck$Visita a las Grutas de Coconá$ck$, $ck$Cascadas de Villa Luz$ck$, $ck$Paseo por el Pueblo Mágico de Tapijulapa$ck$, $ck$Tiempo para gastronomía local y regreso$ck$]::text[],
  array[$ck$Transporte redondo$ck$, $ck$Guía o asistencia$ck$, $ck$Entradas a grutas y sitios (según paquete)$ck$, $ck$Asistencia CAREK$ck$]::text[],
  array[$ck$Alimentos y bebidas$ck$, $ck$Propinas$ck$, $ck$Souvenirs$ck$, $ck$Actividades extras no listadas$ck$]::text[],
  array[$ck$Ropa cómoda y zapatos con buen agarre (grutas y cascadas)$ck$, $ck$Linterna pequeña opcional para grutas$ck$, $ck$Bloqueador, repelente y agua$ck$, $ck$Efectivo para antojitos en Tapijulapa$ck$]::text[],
  array[$ck$Terreno irregular en grutas y cascadas: precaución$ck$, $ck$Orden de visitas sujeto a logística$ck$, $ck$Reservar con anticipación los fines de semana$ck$, $ck$Información de ejemplo; se actualizará con datos oficiales$ck$]::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  destino_id = excluded.destino_id,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  precio_adulto_mxn = excluded.precio_adulto_mxn,
  precio_adulto_usd = excluded.precio_adulto_usd,
  duracion = excluded.duracion,
  itinerario = excluded.itinerario,
  incluye = excluded.incluye,
  no_incluye = excluded.no_incluye,
  recomendaciones = excluded.recomendaciones,
  importante = excluded.importante,
  activo = excluded.activo,
  destacado = excluded.destacado,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Viajes a Chiapas$ck$,
  $ck$viajes-chiapas$ck$,
  $ck$Recorridos clásicos por San Cristóbal, Cañón del Sumidero, cascadas y la zona arqueológica de Palenque.$ck$,
  $ck$Nuestros viajes a Chiapas combinan naturaleza, cultura viva y sitios arqueológicos en un solo itinerario. Desde los Altos chiapanecos hasta la Selva Lacandona, diseñamos paquetes flexibles para que conozcas lo esencial del estado con logística resuelta, guías locales y hospedaje seleccionado.$ck$,
  $ck$["https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$4–7 días$ck$,
  array[$ck$Hospedaje en hoteles seleccionados$ck$, $ck$Desayunos según itinerario$ck$, $ck$Transportación terrestre en vehículo turístico$ck$, $ck$Guía de turismo certificado$ck$, $ck$Entradas a zonas arqueológicas y atractivos programados$ck$, $ck$Asistencia durante todo el recorrido$ck$]::text[],
  '{}'::text[],
  true,
  false,
  0
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Paquetes a Chiapas Económicos$ck$,
  $ck$paquetes-chiapas-economicos$ck$,
  $ck$Opciones accesibles para descubrir lo mejor de Chiapas sin renunciar a lo esencial del viaje.$ck$,
  $ck$Paquetes pensados para viajeros que buscan una experiencia completa a un precio más accesible. Incluyen los atractivos imprescindibles de Chiapas con hospedaje cómodo, traslados grupales y un itinerario optimizado para aprovechar al máximo cada día.$ck$,
  $ck$["https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$3–5 días$ck$,
  array[$ck$Hospedaje en categoría turística$ck$, $ck$Desayunos$ck$, $ck$Traslados en grupo$ck$, $ck$Visitas a atractivos principales del itinerario$ck$, $ck$Guía de turismo$ck$, $ck$Coordinación y asistencia CAREK$ck$]::text[],
  '{}'::text[],
  true,
  false,
  1
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Viajes a Chiapas iniciando en Villahermosa y terminando en Tuxtla Gutiérrez$ck$,
  $ck$chiapas-villahermosa-tuxtla$ck$,
  $ck$Itinerario lineal ideal si llegas por Tabasco y sales por Tuxtla: Palenque, selva, Altos y Cañón del Sumidero.$ck$,
  $ck$Circuito diseñado para quien llega a Villahermosa (Tabasco) y finaliza en Tuxtla Gutiérrez. El recorrido avanza de este a oeste: zona de Palenque y cascadas, Selva Lacandona o Bonampak según versión, San Cristóbal de las Casas y cierre con el imponente Cañón del Sumidero en Tuxtla. Menos tramos de regreso y más tiempo disfrutando.$ck$,
  $ck$["https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$5–6 días$ck$,
  array[$ck$Recogida en Villahermosa (aeropuerto o hotel)$ck$, $ck$Hospedaje en las noches del itinerario$ck$, $ck$Desayunos$ck$, $ck$Transportación terrestre durante el circuito$ck$, $ck$Guía de turismo$ck$, $ck$Entradas programadas (Palenque, Sumidero y más según plan)$ck$, $ck$Entrega en Tuxtla Gutiérrez al finalizar$ck$]::text[],
  '{}'::text[],
  true,
  false,
  2
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Viajes a Chiapas iniciando y terminando en Tuxtla Gutiérrez$ck$,
  $ck$chiapas-tuxtla-tuxtla$ck$,
  $ck$Circuito redondo desde la capital de Chiapas: Sumidero, San Cristóbal, cascadas y opción a Palenque.$ck$,
  $ck$Perfecto si vuelas o llegas a Tuxtla Gutiérrez. Inicias y terminas en la misma ciudad para simplificar vuelos y traslados. Combina el Cañón del Sumidero, Chiapa de Corzo, San Cristóbal de las Casas, pueblos indígenas y, en versiones extendidas, Agua Azul, Misol-Ha y Palenque.$ck$,
  $ck$["https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$4–6 días$ck$,
  array[$ck$Inicio y fin en Tuxtla Gutiérrez$ck$, $ck$Hospedaje según número de noches$ck$, $ck$Desayunos$ck$, $ck$Transportación terrestre$ck$, $ck$Guía de turismo certificado$ck$, $ck$Entradas a atractivos del itinerario$ck$, $ck$Asistencia CAREK durante el viaje$ck$]::text[],
  '{}'::text[],
  true,
  false,
  3
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Viajes a Campeche$ck$,
  $ck$viajes-campeche$ck$,
  $ck$Campeche colonial, Edzná o Calakmul, y la mezcla de historia, mar y selva del sureste.$ck$,
  $ck$Descubre la ciudad amurallada Patrimonio de la Humanidad, sus baluartes y el malecón al atardecer. Los circuitos por Campeche pueden incluir Edzná, la Reserva de la Biósfera de Calakmul, cenotes y pueblos con sabor peninsular. Ideal como destino único o como puente entre Chiapas y la Riviera Maya.$ck$,
  $ck$["https://images.unsplash.com/photo-1585464231875-d9ef1f5ad396?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$3–5 días$ck$,
  array[$ck$Hospedaje en Campeche o zona según itinerario$ck$, $ck$Desayunos$ck$, $ck$Traslados y transportación del circuito$ck$, $ck$Visita guiada a la ciudad amurallada$ck$, $ck$Entradas a sitios programados$ck$, $ck$Guía de turismo$ck$]::text[],
  '{}'::text[],
  true,
  false,
  4
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Palenque, Flores, Tikal, Yaxchilán y Bonampak$ck$,
  $ck$palenque-flores-tikal$ck$,
  $ck$Selva Lacandona, ruinas en la frontera y la majestuosidad de Tikal en un circuito intenso de 3 días.$ck$,
  $ck$Un viaje inolvidable por el corazón del mundo maya. Combina Palenque con Yaxchilán y Bonampak en la Selva Lacandona, cruce hacia Guatemala para conocer Flores (isla en el lago Petén Itzá) y la imponente zona arqueológica de Tikal. Ideal para viajeros que buscan historia, selva y una experiencia binacional en poco tiempo.$ck$,
  $ck$["https://images.unsplash.com/photo-1518638150340-f706e86654de?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$3 días$ck$,
  array[$ck$2 noches de hospedaje (según plan)$ck$, $ck$Desayunos$ck$, $ck$Transportación terrestre y fluvial según itinerario$ck$, $ck$Cruce fronterizo asistido (documentación a cargo del pasajero)$ck$, $ck$Visitas a Palenque, Yaxchilán, Bonampak y Tikal$ck$, $ck$Guía de turismo$ck$, $ck$Entradas a zonas arqueológicas programadas$ck$]::text[],
  '{}'::text[],
  true,
  false,
  5
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Viajes por Chiapas, Campeche, Mérida y Cancún$ck$,
  $ck$chiapas-campeche-merida-cancun$ck$,
  $ck$De la selva chiapaneca al Caribe: un gran recorrido por el sureste mexicano en una semana.$ck$,
  $ck$El circuito completo del sureste: Chiapas (cultura y naturaleza), Campeche amurallado, Mérida y la zona de cenotes o Chichén Itzá, y cierre en Cancún o la Riviera Maya. Siete noches de hospedaje, traslados entre destinos y un ritmo pensado para disfrutar sin prisas extremas. Perfecto para quien visita México por primera vez y quiere verlo todo.$ck$,
  $ck$["https://images.unsplash.com/photo-1510097467424-192d713fd8b2?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1585464231875-d9ef1f5ad396?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$8 días 7 noches$ck$,
  array[$ck$7 noches de hospedaje en hoteles seleccionados$ck$, $ck$Desayunos diarios$ck$, $ck$Transportación terrestre entre destinos$ck$, $ck$Visitas y tours programados en cada ciudad$ck$, $ck$Guía de turismo en trayectos y visitas clave$ck$, $ck$Entradas a atractivos del itinerario base$ck$, $ck$Asistencia CAREK de principio a fin$ck$]::text[],
  '{}'::text[],
  true,
  false,
  6
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Paquete Playa del Carmen + Holbox + Bacalar + Mahahual$ck$,
  $ck$pdc-holbox-bacalar-mahahual$ck$,
  $ck$Riviera Maya, isla de Holbox, Laguna de los Siete Colores y Costa Maya en un solo paquete.$ck$,
  $ck$Ocho días para vivir el Caribe en todas sus versiones: vida y playa en Playa del Carmen, la calma de Holbox, los tonos de Bacalar y el ambiente relajado de Mahahual. Ideal para parejas y grupos que quieren combinar descanso, snorkel, pueblo mágico y playa sin armar la logística por su cuenta.$ck$,
  $ck$["https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1559827260-dc66d52bef19?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1510097467424-192d713fd8b2?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$8 días 7 noches$ck$,
  array[$ck$7 noches de hospedaje (distribuidas en los destinos del itinerario)$ck$, $ck$Desayunos$ck$, $ck$Traslados entre Playa del Carmen, Holbox, Bacalar y Mahahual$ck$, $ck$Ferry o traslados marítimos a Holbox según plan$ck$, $ck$Actividades base en cada destino (consulta al cotizar)$ck$, $ck$Coordinación y asistencia CAREK$ck$]::text[],
  '{}'::text[],
  true,
  false,
  7
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.circuitos (
  titulo, slug, descripcion_corta, descripcion_larga, imagenes, duracion, incluye, itinerario, activo, destacado, orden
) values (
  $ck$Bacalar y Mahahual$ck$,
  $ck$bacalar-mahahual$ck$,
  $ck$Laguna de Bacalar y las playas de la Costa Maya: descanso, kayak y atardeceres caribeños.$ck$,
  $ck$Escápate al sur de Quintana Roo. Bacalar te ofrece la Laguna de los Siete Colores, cenotes y ambiente de pueblo mágico; Mahahual suma playa abierta, arrecife y un malecón ideal para caminar al atardecer. Un circuito corto y relajado, perfecto como extensión de Cancún o como mini-luna de miel.$ck$,
  $ck$["https://images.unsplash.com/photo-1559827260-dc66d52bef19?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80","https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?auto=format&fit=crop&w=1200&q=80"]$ck$::jsonb,
  $ck$3–4 días$ck$,
  array[$ck$Hospedaje en Bacalar y/o Mahahual según noches$ck$, $ck$Desayunos$ck$, $ck$Traslado entre Bacalar y Mahahual$ck$, $ck$Paseo o actividad en la laguna (según paquete)$ck$, $ck$Tiempo libre en playa de Mahahual$ck$, $ck$Asistencia CAREK$ck$]::text[],
  '{}'::text[],
  true,
  false,
  8
)
on conflict (slug) do update set
  titulo = excluded.titulo,
  descripcion_corta = excluded.descripcion_corta,
  descripcion_larga = excluded.descripcion_larga,
  imagenes = excluded.imagenes,
  duracion = excluded.duracion,
  incluye = excluded.incluye,
  activo = excluded.activo,
  orden = excluded.orden;

insert into public.traslados (
  slug,
  zona,
  titulo,
  descripcion,
  descripcion_larga,
  imagen_url,
  precio_desde_usd,
  precio_desde_mxn,
  incluye,
  valores,
  vehiculos,
  bodas_grupos,
  precios,
  activo,
  orden
) values
(
  'cancun-aeropuerto-hotel',
  'Cancún',
  'Aeropuerto Cancún → Hotel / Zona Hotelera',
  'Traslado privado desde el Aeropuerto Internacional de Cancún (CUN) hasta tu hotel en zona hotelera o centro.',
  E'Bienvenido a Cancún. Nuestro servicio es privado y directo: solo tú y tu grupo viajan en el vehículo (de 1 a 10 pasajeros, incluidos bebés).\n\nAl salir de migración y aduana, nuestro representante te espera con un cartel nominativo en el área de andenes. Te recomendamos ignorar vendedores de tiempo compartido y seguir las instrucciones de tu confirmación.\n\nIdeal para llegadas de madrugada o con familia: sin filas de taxi y con monitores de vuelo para ajustarnos a retrasos.',
  'https://images.unsplash.com/photo-1510097467424-192d713fd8b2?auto=format&fit=crop&w=1400&q=80',
  45,
  850,
  array[
    'Seguro de viaje',
    'Rastreo por GPS',
    'Monitoreo de vuelo',
    'Operadores calificados',
    'Recepción con cartel nominativo',
    'Asientos para bebé sin costo adicional',
    'Agua a bordo'
  ],
  '[
    {"titulo":"Puntualidad","descripcion":"Estamos a tiempo, con monitoreo de vuelo para retrasos."},
    {"titulo":"Seguridad","descripcion":"Viajas asegurado en unidades de modelo reciente."},
    {"titulo":"Privacidad","descripcion":"Solo tu grupo en el vehículo: sin paradas de terceros."},
    {"titulo":"Respeto","descripcion":"Trato amable desde el aeropuerto hasta el lobby del hotel."}
  ]'::jsonb,
  '[
    {"nombre":"Van","descripcion":"Privado estándar para familias y grupos.","capacidad":"Hasta 10 pax","imagen":"https://images.unsplash.com/photo-1464219789935-c2d9d9aba644?auto=format&fit=crop&w=900&q=80"},
    {"nombre":"Suburban","descripcion":"Privado VIP con más espacio y confort.","capacidad":"Hasta 5 pax VIP","imagen":"https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=900&q=80"},
    {"nombre":"Limusina","descripcion":"Llegadas especiales y celebraciones.","capacidad":"Según unidad","imagen":"https://images.unsplash.com/photo-1563720223185-11003d516935?auto=format&fit=crop&w=900&q=80"},
    {"nombre":"Bus","descripcion":"Grupos grandes e incentivos.","capacidad":"Grupos","imagen":"https://images.unsplash.com/photo-1544620341-11cb2cd7c626?auto=format&fit=crop&w=900&q=80"}
  ]'::jsonb,
  'Para bodas y grupos en Cancún ofrecemos flota Van, Suburban, Limusina y Bus. Servicio Privado Estándar (sin filas, directo al hotel) o Privado VIP en Suburban. Opcional: bienvenida personalizada VIP con champagne (costo adicional). Cotiza por WhatsApp con fecha, hotel y número de invitados.',
  '[
    {"concepto":"Privado Estándar (Van)","detalle":"Aeropuerto CUN – zona hotelera / centro","desde_usd":45,"desde_mxn":850},
    {"concepto":"Privado VIP (Suburban)","detalle":"Mayor espacio y confort, hasta 5 pax","desde_usd":75,"desde_mxn":1400},
    {"concepto":"Bienvenida VIP + champagne","detalle":"Recepción personalizada de alto nivel","desde_usd":null,"desde_mxn":null}
  ]'::jsonb,
  true,
  1
),
(
  'riviera-maya-aeropuerto',
  'Riviera Maya',
  'Aeropuerto Cancún → Riviera Maya',
  'Playa del Carmen, Puerto Morelos, Tulum y hoteles de la Riviera Maya con traslado privado puerta a puerta.',
  E'Traslado privado desde el Aeropuerto Internacional de Cancún hacia hoteles y residencias en Puerto Morelos, Playa del Carmen, Akumal, Tulum y puntos de la Riviera Maya.\n\nServicio directo sin escalas de terceros. Perfecto para viajeros que prefieren no esperar shuttles compartidos tras un vuelo largo. Unidades Van o Suburban según el tamaño del grupo y el equipaje.',
  'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1400&q=80',
  65,
  1200,
  array[
    'Seguro de viaje',
    'Rastreo por GPS',
    'Monitoreo de vuelo',
    'Operadores calificados',
    'Recepción en aeropuerto',
    'Parada técnica si el trayecto lo requiere'
  ],
  '[]'::jsonb,
  '[]'::jsonb,
  'Grupos de boda o despedidas con varios hoteles en la Riviera: coordinamos flota y horarios. Escríbenos con la lista de huéspedes y hoteles.',
  '[
    {"concepto":"CUN → Puerto Morelos / Playa del Carmen","detalle":"Privado Van","desde_usd":65,"desde_mxn":1200},
    {"concepto":"CUN → Tulum / Akumal","detalle":"Privado Van","desde_usd":95,"desde_mxn":1800},
    {"concepto":"Suburban VIP","detalle":"Cotización según destino","desde_usd":null,"desde_mxn":null}
  ]'::jsonb,
  true,
  2
),
(
  'holbox-chiquila',
  'Holbox',
  'Traslado a Holbox (vía Chiquilá)',
  'Traslado terrestre a Chiquilá y coordinación de ferry hacia Isla Holbox, con opciones puerta a puerta.',
  E'Traslado terrestre privado hacia el muelle de Chiquilá y apoyo para la conexión en ferry hacia Holbox.\n\nDiseñado para viajeros que llegan a Cancún o salen de la zona hotelera con destino a la isla. Podemos ajustar horarios al ferry y al check-in de tu hotel en Holbox. Indica si viajas con mucho equipaje o silla de bebé.',
  'https://images.unsplash.com/photo-1559827260-dc66d52bef19?auto=format&fit=crop&w=1400&q=80',
  110,
  2100,
  array[
    'Transporte terrestre privado a Chiquilá',
    'Operador calificado',
    'Seguro de viaje',
    'Coordinación de horarios de ferry',
    'Asientos para bebé bajo solicitud'
  ],
  '[]'::jsonb,
  '[]'::jsonb,
  'Grupos grandes hacia Holbox: cotizamos Van o Mini Bus + logística de ferry. Ideal para retiros y viajes de amigos.',
  '[
    {"concepto":"Cancún / zona hotelera → Chiquilá","detalle":"Privado Van (ferry no incluido salvo paquete)","desde_usd":110,"desde_mxn":2100},
    {"concepto":"Paquete con ferry","detalle":"Sujeto a tarifas del operador marítimo","desde_usd":null,"desde_mxn":null}
  ]'::jsonb,
  true,
  3
),
(
  'merida-aeropuerto-hotel',
  'Mérida',
  'Aeropuerto Mérida → Hoteles y Centro',
  'Traslados al aeropuerto de Mérida (MID), centro histórico, hoteles boutique y conexiones a cenotes o sitios cercanos.',
  E'Servicio privado en Mérida: aeropuerto MID, centro histórico, Paseo de Montejo y hoteles boutique.\n\nTambién coordinamos trayectos hacia cenotes, haciendas o conexiones con tours. Ideal para viajeros de cultura y gastronomía que valoran un conductor puntual y local.',
  'https://images.unsplash.com/photo-1587595431973-160d0d94add1?auto=format&fit=crop&w=1400&q=80',
  35,
  650,
  array[
    'Recepción en aeropuerto MID',
    'Operadores locales de confianza',
    'Seguro de viaje',
    'Unidades climatizadas',
    'Asientos para bebé bajo solicitud'
  ],
  '[]'::jsonb,
  '[]'::jsonb,
  'Grupos de boda o convenciones en Mérida: flota adaptable y horarios escalonados entre hoteles y venues.',
  '[
    {"concepto":"MID → Centro / hoteles céntricos","detalle":"Privado","desde_usd":35,"desde_mxn":650},
    {"concepto":"Traslados a cenotes / haciendas","detalle":"Cotización por ruta","desde_usd":null,"desde_mxn":null}
  ]'::jsonb,
  true,
  4
),
(
  'chetumal-bacalar',
  'Chetumal',
  'Chetumal, Bacalar y Costa Maya',
  'Servicio privado en Chetumal: aeropuerto, terminal, hoteles y enlaces hacia Bacalar o la frontera.',
  E'Traslados privados en el sur de Quintana Roo: aeropuerto de Chetumal, hoteles de la capital, Bacalar (Laguna de los Siete Colores) y conexiones hacia Costa Maya / Mahahual.\n\nPerfecto para cruceros, viajeros de frontera o quienes combinan Bacalar con la costa. Cotizamos trayectos largos con paradas si lo necesitas.',
  'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1400&q=80',
  55,
  1000,
  array[
    'Operadores calificados',
    'Seguro de viaje',
    'Unidades para trayectos largos',
    'Flexibilidad de horarios',
    'Cotización clara por ruta'
  ],
  '[]'::jsonb,
  '[]'::jsonb,
  'Grupos hacia Bacalar o Mahahual: Van o Mini Bus según pasajeros. Ideal para bodas en laguna o retiros.',
  '[
    {"concepto":"Aeropuerto / ciudad Chetumal → hotel local","detalle":"Privado","desde_usd":55,"desde_mxn":1000},
    {"concepto":"Chetumal → Bacalar","detalle":"Privado Van","desde_usd":80,"desde_mxn":1500},
    {"concepto":"Chetumal → Mahahual / Costa Maya","detalle":"Cotización según horario","desde_usd":null,"desde_mxn":null}
  ]'::jsonb,
  true,
  5
)
on conflict (slug) do update set
  zona = excluded.zona,
  titulo = excluded.titulo,
  descripcion = excluded.descripcion,
  descripcion_larga = excluded.descripcion_larga,
  imagen_url = excluded.imagen_url,
  precio_desde_usd = excluded.precio_desde_usd,
  precio_desde_mxn = excluded.precio_desde_mxn,
  incluye = excluded.incluye,
  valores = excluded.valores,
  vehiculos = excluded.vehiculos,
  bodas_grupos = excluded.bodas_grupos,
  precios = excluded.precios,
  activo = excluded.activo,
  orden = excluded.orden,
  updated_at = now();


update public.traslados
set imagenes = jsonb_build_array(imagen_url)
where imagen_url is not null
  and imagen_url <> ''
  and (imagenes is null or imagenes = '[]'::jsonb);


commit;

insert into storage.buckets (id, name, public)
values ('imagenes', 'imagenes', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "imagenes_public_read" on storage.objects;
create policy "imagenes_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'imagenes');
drop policy if exists "imagenes_auth_insert" on storage.objects;
create policy "imagenes_auth_insert" on storage.objects for insert to authenticated with check (bucket_id = 'imagenes');
drop policy if exists "imagenes_auth_update" on storage.objects;
create policy "imagenes_auth_update" on storage.objects for update to authenticated using (bucket_id = 'imagenes') with check (bucket_id = 'imagenes');
drop policy if exists "imagenes_auth_delete" on storage.objects;
create policy "imagenes_auth_delete" on storage.objects for delete to authenticated using (bucket_id = 'imagenes');
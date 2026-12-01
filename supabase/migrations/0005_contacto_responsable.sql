-- Contacto responsable del equipo dentro del cliente (ej.: la persona de compras de Biotrust que lo mandó).
-- Es dato interno: la ficha pública del QR no lo muestra.
-- Solo agrega columnas y reemplaza la función de la hoja de vida; se puede correr dos veces.

alter table equipment add column if not exists contact_name text;
alter table equipment add column if not exists contact_phone text;
alter table equipment add column if not exists contact_email text;

-- Hoja de vida: un cambio de contacto queda anotado como "Datos editados: contacto"
create or replace function log_equipment() returns trigger
language plpgsql security definer set search_path = public as $$
declare changed text[] := '{}';
begin
  if tg_op = 'INSERT' then
    insert into history_entries (equipment_id, type, summary, created_by, created_by_name)
    values (new.id, 'alta', 'Alta de ' || new.equipment_type || coalesce(' ' || new.brand, '') || coalesce(' ' || new.model, ''),
            auth.uid(), current_signature());
    return new;
  end if;
  if new.status is distinct from old.status and coalesce(current_setting('nyb.auto_status', true), '') <> '1' then
    insert into history_entries (equipment_id, type, summary, data, visible_on_qr, created_by, created_by_name)
    values (new.id, case when new.status = 'baja' then 'baja' else 'estado' end,
            'Estado: ' || status_label('equipment', old.status) || ' → ' || status_label('equipment', new.status) || coalesce(' (' || new.status_reason || ')', ''),
            jsonb_build_object('from', old.status, 'to', new.status, 'reason', new.status_reason),
            true, auth.uid(), current_signature());
  end if;
  if new.site_id is distinct from old.site_id or new.sector is distinct from old.sector or new.client_id is distinct from old.client_id then
    insert into history_entries (equipment_id, type, summary, data, created_by, created_by_name)
    values (new.id, 'ubicacion', 'Cambio de ubicación',
            jsonb_build_object('from', jsonb_build_object('client', old.client_id, 'site', old.site_id, 'sector', old.sector),
                               'to',   jsonb_build_object('client', new.client_id, 'site', new.site_id, 'sector', new.sector)),
            auth.uid(), current_signature());
  end if;
  if new.equipment_type is distinct from old.equipment_type then changed := array_append(changed, 'tipo'); end if;
  if new.brand is distinct from old.brand then changed := array_append(changed, 'marca'); end if;
  if new.model is distinct from old.model then changed := array_append(changed, 'modelo'); end if;
  if new.serial is distinct from old.serial then changed := array_append(changed, 'serial'); end if;
  if new.asset_number is distinct from old.asset_number then changed := array_append(changed, 'patrimonio'); end if;
  if new.umdns_code is distinct from old.umdns_code then changed := array_append(changed, 'UMDNS'); end if;
  if new.condition is distinct from old.condition then changed := array_append(changed, 'condición'); end if;
  if new.classification is distinct from old.classification then changed := array_append(changed, 'clasificación'); end if;
  if new.manufactured_on is distinct from old.manufactured_on then changed := array_append(changed, 'fecha de fabricación'); end if;
  if new.purchased_on is distinct from old.purchased_on then changed := array_append(changed, 'fecha de compra'); end if;
  if new.warranty_until is distinct from old.warranty_until then changed := array_append(changed, 'garantía'); end if;
  if new.notes is distinct from old.notes then changed := array_append(changed, 'notas'); end if;
  if new.contact_name is distinct from old.contact_name
     or new.contact_phone is distinct from old.contact_phone
     or new.contact_email is distinct from old.contact_email then changed := array_append(changed, 'contacto'); end if;
  if array_length(changed, 1) > 0 then
    insert into history_entries (equipment_id, type, summary, data, created_by, created_by_name)
    values (new.id, 'edicion', 'Datos editados: ' || array_to_string(changed, ', '),
            jsonb_build_object('fields', changed), auth.uid(), current_signature());
  end if;
  return new;
end $$;

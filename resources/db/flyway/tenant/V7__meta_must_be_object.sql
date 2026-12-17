update territory
set meta = (meta #>> '{}')::jsonb
where jsonb_typeof(meta) = 'string';

alter table territory
    add constraint meta_is_object check ( jsonb_typeof(meta) = 'object' );

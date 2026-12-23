alter table public.cloud_resource_events
  drop constraint if exists cloud_resource_events_event_type_check;

alter table public.cloud_resource_events
  add constraint cloud_resource_events_event_type_check
  check (event_type = any (array[
    'requested','reviewed','cancelled','provider_attached',
    'provisioning_started','activated','failed'
  ]::text[]));

comment on constraint cloud_resource_events_event_type_check on public.cloud_resource_events
  is 'Lifecycle event types, including administrative review; review does not mean infrastructure is provisioned.';

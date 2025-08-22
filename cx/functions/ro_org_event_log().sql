CREATE FUNCTION cx.ro_org_event_log() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_event_log'::TEXT); END; $$;
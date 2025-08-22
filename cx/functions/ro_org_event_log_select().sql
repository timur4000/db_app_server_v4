CREATE FUNCTION cx.ro_org_event_log_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_event_log_select'::TEXT); END; $$;
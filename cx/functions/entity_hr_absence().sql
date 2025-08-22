CREATE FUNCTION cx.entity_hr_absence() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'hr_absence'; END; $$;
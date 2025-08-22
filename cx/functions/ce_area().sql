CREATE FUNCTION cx.ce_area() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'area'; END; $$;
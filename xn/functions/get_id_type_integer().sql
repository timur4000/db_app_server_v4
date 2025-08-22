CREATE FUNCTION xn.get_id_type_integer() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN 1; END; $$;
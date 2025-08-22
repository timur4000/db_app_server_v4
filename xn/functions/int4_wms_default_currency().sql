CREATE FUNCTION xn.int4_wms_default_currency() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_DEFAULT_CURRENCY', null); END; $$;
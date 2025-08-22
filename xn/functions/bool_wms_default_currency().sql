CREATE FUNCTION xn.bool_wms_default_currency() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_DEFAULT_CURRENCY', null); END; $$;
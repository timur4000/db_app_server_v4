CREATE FUNCTION xn.text_wms_default_currency() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_DEFAULT_CURRENCY', null); END; $$;
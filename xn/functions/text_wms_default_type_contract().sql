CREATE FUNCTION xn.text_wms_default_type_contract() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_DEFAULT_TYPE_CONTRACT', null); END; $$;
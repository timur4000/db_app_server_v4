CREATE FUNCTION xn.text_wms_add_postfix() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_ADD_POSTFIX_TO_INV_NUMBER', null); END; $$;
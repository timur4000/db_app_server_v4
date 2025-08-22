CREATE FUNCTION xn.text_wms_allow_empty_price() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_ALLOW_EMPTY_PRICE', null); END; $$;
CREATE FUNCTION xn.text_wms_default_book() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_DEFAULT_BOOK', null); END; $$;
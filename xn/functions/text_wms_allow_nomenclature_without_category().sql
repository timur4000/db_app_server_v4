CREATE FUNCTION xn.text_wms_allow_nomenclature_without_category() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_ALLOW_NOMENCLATURE_WITHOUT_CATEGORY', null); END; $$;
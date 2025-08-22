CREATE FUNCTION xn.int8_wms_allow_nomenclature_without_category() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ALLOW_NOMENCLATURE_WITHOUT_CATEGORY', null); END; $$;
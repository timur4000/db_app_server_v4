CREATE FUNCTION xn.int4_wms_allow_nomenclature_without_category() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_ALLOW_NOMENCLATURE_WITHOUT_CATEGORY', null); END; $$;
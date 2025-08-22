CREATE FUNCTION xn.bool_wms_allow_nomenclature_without_category() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_ALLOW_NOMENCLATURE_WITHOUT_CATEGORY', null); END; $$;
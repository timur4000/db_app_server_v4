CREATE FUNCTION wms.f_check_asset_separable(v_id_asset integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (v_id_asset = xn.int4_wms_asset_separable_int() OR v_id_asset = xn.int4_wms_asset_separable_real());
END;
$$;
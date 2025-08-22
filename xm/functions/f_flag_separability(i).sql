CREATE FUNCTION xm.f_flag_separability(v_id_asset integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_result INTEGER := "cn"."flag_asset_non_sep"();

BEGIN ---- 0 - не есть разделяемый предмет;  1 - разделяемый предмет (кол-во целое число); 2 - разделяемый предмет (кол-во вещественное число);

  IF (v_id_asset = xn.int4_wms_asset_separable_int())
  THEN
    x_result := "cn"."flag_asset_sep_int"();
    RETURN x_result;
  END IF;

  IF (v_id_asset = xn.int4_wms_asset_separable_real())
  THEN
    x_result := "cn"."flag_asset_sep_real"();
  END IF;

  RETURN x_result;

END;

$$;
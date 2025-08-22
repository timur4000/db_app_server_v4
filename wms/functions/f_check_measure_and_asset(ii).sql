CREATE FUNCTION wms.f_check_measure_and_asset(v_id_measure integer, v_id_asset integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_result BOOLEAN = TRUE;

BEGIN ---- Проверить соответствие единицы измерения и тип имущества ----

  IF (v_id_asset = xn.int4_wms_asset_separable_real())
  THEN

    x_result := EXISTS (
                        SELECT
                          *
                        FROM xm.k_measure_sep
                        WHERE id_measure = v_id_measure
                        );

  END IF;

  RETURN (x_result);
END;
$$;
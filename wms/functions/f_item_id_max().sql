CREATE FUNCTION wms.f_item_id_max() RETURNS bigint
    LANGUAGE plpgsql
    AS $$

DECLARE x BIGINT;

BEGIN

  SELECT MAX(id_item) INTO x FROM wms.w_item;
  RETURN COALESCE(x, 0);

END;

$$;
CREATE FUNCTION wms.f_item_quantity_current(v_id_item bigint) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
  
DECLARE  
  v_result NUMERIC(19,4); 
BEGIN   
 
  SELECT qty_current INTO v_result FROM wms.w_item WHERE id_item = v_id_item AND flag_arrival > 0;
  RETURN COALESCE(v_result, 0);
  
END
$$;
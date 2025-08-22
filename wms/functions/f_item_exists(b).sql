CREATE FUNCTION wms.f_item_exists(v_id_item bigint) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN   

  RETURN EXISTS ( SELECT * from wms.v_item_real where id_item = v_id_item );
  
END
$$;
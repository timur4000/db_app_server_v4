CREATE FUNCTION wms.rs_item_qty_from_json(v_json_data text) RETURNS TABLE(id_item bigint, qty_item numeric)
    LANGUAGE plpgsql
    AS $$
BEGIN


    RETURN QUERY
    SELECT 
        (item->>'IdItem')::BIGINT     AS id_item,
        (item->>'Qty')::DECIMAL(19,4) AS qty_item
    FROM 
        jsonb_array_elements(v_json_data::JSONB) AS item;

END;
$$;
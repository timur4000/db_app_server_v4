CREATE FUNCTION wms.js_nomen_agg(v_id_location integer, v_id_cat integer DEFAULT 0, v_id_nomen integer DEFAULT 0) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE 

 v_result_as_json TEXT := cx.empty_json_collection() ;

BEGIN   ---- Список идентификаторов номенклатуры (плюс числовые показатели по имеющимся предметам) по конкретному складу и категории ----


 IF v_id_location <= 0 THEN
    RETURN v_result_as_json;
 END IF;

 IF v_id_nomen > 0 THEN
    v_id_cat := 0;
 END IF;


---- Получим список идентификаторов номенклатуры, с категориями и агрегированными данными по предметам ----
v_result_as_json = json_agg(query1) FROM 
(
SELECT 

    a.id_nomen     as "IdNomen", 
    
    b.id_cat       as "IdCategory", 
    
    c."LineParent" as "ParentCategory", 
    
    SUM(a.unit_price * a.qty_current)::NUMERIC(19,2)  as "Price2",  ---- Общая стоимость товара
    
    SUM(a.qty_current)::NUMERIC(19,4)                 as "Qty2",    ---- Количество товара
    
    COUNT(*)                                          as "Rec2"     ---- Число записей 

FROM wms.v_item_real a 
INNER JOIN (SELECT id_nomen,   id_cat                     FROM wms.w_nomen WHERE (v_id_nomen = 0) OR (id_nomen   = v_id_nomen))  b  ON a.id_nomen = b.id_nomen
INNER JOIN (SELECT "IdObject", "LineParent", "PathObject" FROM xm.v_cat_c1 WHERE (v_id_cat   = 0) OR ("IdObject" = v_id_cat  ))  c  ON b.id_cat   = c."IdObject"

WHERE a.id_location = v_id_location

GROUP BY c."PathObject", a.id_nomen, b.id_cat, c."LineParent"
ORDER BY c."PathObject", a.id_nomen
) query1;


v_result_as_json := fx.check_collection_is_not_null(v_result_as_json); 
 
RETURN  v_result_as_json;
 
END
$$;
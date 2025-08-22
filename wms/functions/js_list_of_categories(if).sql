CREATE FUNCTION wms.js_list_of_categories(v_id_location integer, v_direct_only boolean DEFAULT false) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE 

 v_result_comma_separated_numbers TEXT := ''::TEXT;

BEGIN   ---- Список идентификаторов категорий, разделённых запятыми по конкретному складу ----


 IF v_id_location <= 0 THEN
    RETURN v_result_comma_separated_numbers;
 END IF;


  IF v_direct_only THEN
  
        SELECT string_agg(f.id_cat::TEXT, ',') INTO v_result_comma_separated_numbers FROM
        (
          ---- В этом варианте получим только непосредственно те категории (без учёта категорий-предков), к которым принадлежат предметы ----
          SELECT  DISTINCT  b.id_cat as id_cat
              FROM (select distinct id_nomen from wms.v_item_real where id_location = v_id_location) a 
                  INNER JOIN wms.w_nomen b on 
                      a.id_nomen = b.id_nomen
        ) f;
  
  ELSE
         
        SELECT string_agg(f.id_cat::TEXT, ',') INTO v_result_comma_separated_numbers FROM
        (
          ---- В этом варианте получим все категории, с учётом прямых восходящих предков, к которым принадлежат предметы ----
          SELECT  DISTINCT  d.id_object as id_cat
              FROM (select distinct id_nomen from wms.v_item_real where id_location = v_id_location) a 
                  INNER JOIN wms.w_nomen b on a.id_nomen = b.id_nomen
                  INNER JOIN xm.v_cat_c1 c ON c."IdObject" = b.id_cat
                  INNER JOIN xm.c_cat    d ON c."LineParent" LIKE ( '%;' || d.id_object::TEXT || ';%'  )
        ) f;
  
  END IF;



  RETURN COALESCE(v_result_comma_separated_numbers, ''::TEXT);

END
$$;
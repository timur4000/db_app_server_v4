CREATE PROCEDURE xc.p_classifier_update_one_cell_check(INOUT o_res text, INOUT o_error integer, IN vi_object integer, IN vx_entity text, IN vx_column_name text, IN vx_prop_name text, IN vx_note text, IN vx_req text, IN vx_pak text, IN vx_com text)
    LANGUAGE plpgsql
    AS $$
DECLARE 

  x_empty   TEXT := '';
  x_error   TEXT := 'This object property is locked for changes by the database settings';
  b_error   BOOLEAN;
  b_stop    BOOLEAN;
  
  x1 TEXT; x2 TEXT; x3 TEXT; x4 TEXT;
  
BEGIN ---- Процедура проверит доступность классификатора для изменений ----

   o_error := 0;
   o_res   :=  xm.f_return_code(o_error);

   vx_column_name := fx.not_null(vx_column_name); 
   vx_prop_name   := fx.not_null(vx_prop_name);

   b_stop := ( vx_prop_name = x_empty ) AND ( vx_column_name = x_empty );
  
   IF b_stop THEN RETURN; END IF;
  
   x1 := '%,' || vx_column_name || ',%';
   x2 := '%;' || vx_column_name || ';%';
   x3 := '%,' || vx_prop_name   || ',%';
   x4 := '%;' || vx_prop_name   || ';%';

   ---- Проверим, упоминается ли данный столбец в списке заблокированных для изменения (обрамлять имя столбца или даже свойства можно как запятыми так и точкой с запятой) ----
   b_error := 
EXISTS
(
SELECT * from xm.a_entity 
WHERE
f_code = vx_entity
AND
( (f_read_only ilike x1) OR (f_read_only ilike x2) OR (f_read_only ilike x3) OR (f_read_only ilike x4) )
);
  
   IF b_error THEN
     o_error  := 60059; 
     o_res    := xm.f_return_code(o_error, vi_object, 0, x_error, vx_note, vx_req, vx_pak, vx_com);
   RETURN; END IF;

END;
$$;
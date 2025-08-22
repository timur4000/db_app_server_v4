CREATE PROCEDURE xc.p_classifier_update_one_cell_check(INOUT o_res text, INOUT o_error integer, IN vi_row_count bigint, IN vi_object integer, IN vi_lang integer, IN vx_entity text, IN vx_error text, IN vx_msg text, IN vx_note text, IN vx_req text, IN vx_pak text, IN vx_com text)
    LANGUAGE plpgsql
    AS $$
DECLARE 
  
  x_error   TEXT := 'An error occurred while trying to make changes to the object data';

BEGIN ---- Процедура проверяет что в ходе обновления была затронута ровно одна строка таблицы ----
  
   vx_error := COALESCE(vx_error, x_error);
 
   IF vi_row_count = 1 THEN ---- Обновлена ровно одна строка ----
     o_error  := 0;
     o_res    := xm.f_return_code(o_error, vi_object, 0, vx_msg, vx_note, vx_req, vx_pak, vx_com);
   RETURN; END IF;

   IF vi_row_count = 0 THEN ---- Строка не была обновлена ----
     o_error  := 60058;
     o_res    := xm.f_return_code(o_error, vi_object, 0, vx_msg, vx_note, vx_req, vx_pak, vx_com);
   RETURN; END IF;

   ---- Обновлено более одной строки ---- 
   RAISE EXCEPTION '%', vx_error;
 
END;
$$;
CREATE PROCEDURE wms.p_wh_browse_items(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'wms.p_wh_browse_items'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_mov            BIGINT;
 z_id_nomen          INTEGER;
 z_id_location       INTEGER;

 z_id_type           INTEGER;   ---- Type of movement ----
 z_date_of_sampling  TIMESTAMP;

 z_id_request        TEXT; ---- Unique code of this procedure call ----

 z_group_items       TEXT := 'Items of the selected product nomenclature';
  
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access, z_id_request); IF b_access = false THEN RETURN; END IF;

b_access :=

    ro.is_w_chief              (i_invoker)  OR
    ro.is_w_manager            (i_invoker)  OR
    ro.is_w_operator           (i_invoker)  OR
    ro.is_w_inspector          (i_invoker)  OR

    ro.is_auditor              (i_invoker)  OR
    ro.is_sec_admin            (i_invoker)  OR
    ro.is_admin_or_deputy      (i_invoker)  ;




IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have the authority to receive the requested data';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


z_id_mov         := xm.f_json_nn_int8  ('IdMov',       v_req);
z_id_nomen       := xm.f_json_nn_int4  ('IdNomen',     v_req);
z_id_location    := xm.f_json_nn_int4  ('IdLocation',  v_req);

z_date_of_sampling := d_current;



IF NOT EXISTS(select * from xc.c_location where id_object > 0 and id_object = z_id_location) THEN
  o_error  := 60019;
  x_msg    := 'Incorrect location ID';
  x_note   := 'Failed to find a location with ID = ' || COALESCE ( z_id_location::TEXT, 'NULL' );
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF NOT EXISTS(select * from wms.w_nomen where id_nomen > 0 and id_nomen = z_id_nomen) THEN
  o_error  := 60019;
  x_msg    := 'Incorrect nomenclature ID';
  x_note   := 'Failed to find a nomenclature with ID = ' || COALESCE ( z_id_nomen::TEXT, 'NULL' );
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF NOT EXISTS(select * from wms.w_item where qty_current > 0 AND id_location = z_id_location AND id_nomen = z_id_nomen) THEN
  x_pak    :=  cx.empty_json_collection();
  x_note   := 'No items found';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  o_res    := xm.f_return_code_add (o_res, x_pak, 1, 1, 0, z_group_items, z_group_items, z_group_items);
RETURN; END IF;


















/*

В данной процедуре имеется необязательный параметр IdMov.

Если данный параметр пользователь не указал, тогда список предметов выводится с применением значения даты выборки z_date_of_sampling = текущая дата.
Если же пользователь указал параметр, тогда список предметов выводится с применением значения даты выборки z_date_of_sampling = дата относящаяся к указанному IdMov.

*/


IF z_id_mov > 0 THEN
  SELECT d_mov, id_type INTO z_date_of_sampling, z_id_type FROM wms.mv_main WHERE id_mov = z_id_mov;
  z_date_of_sampling := COALESCE ( z_date_of_sampling, d_current );
END IF;



CREATE TEMPORARY TABLE IF NOT EXISTS temp_browse_items
(
  id_item    BIGINT        NOT NULL,
  qty_minus  DECIMAL(19,4) NOT NULL,
  id_request TEXT          NOT NULL,
  CONSTRAINT uk_for_temp_browse_items UNIQUE (id_item, id_request)
) ON COMMIT DROP;

DELETE FROM temp_browse_items WHERE id_request = z_id_request;

IF z_id_type = wms.f_mv_type_consumption() THEN

  INSERT INTO temp_browse_items
  (id_item, qty_minus, id_request)
  SELECT
    id_item,  qty_minus, z_id_request
  FROM wms.mvcx WHERE id_mov = z_id_mov;

END IF;





---------------------------------------------------------------------------------------------------------------------------------------------------------



/*

FlagVoc = Violation Of Chronology

Пример нарушения хронологии.
Предмет поступил на 1-й склад 2024-01-25
Затем предмет был перенесён на 2-й склад 2024-03-29
Затем предмет был перенесён на 3-й склад 2024-04-17

Представьте ситуацию в которой пользователь видит этот предмет на 3-м складе (пока всё верно, так и должно быть)
и хочет записать этот предмет на перемещение на 4-й склад.
Но сам документ "Перемещение на 4-й склад" датирован 2024-04-16 и при попытке добавления этого предмета
в список на перемещение будет хронологическая ошибка, ведь предмет на 3-й склад поступил только 2024-04-17
значит он никак не может быть добавлен в список на перемещение (или расходование) если дата этого
перемещения (или расходования) предшествует дате 2024-04-17, ведь тогда этого предмета просто не было на 3-м складе.

Поэтому при просмотре списка предметов с целью записать их на перемещение или расходование,
поле FlagVoc подскажет, что предметы, у которых значение FlagVoc = 1 трогать нельзя,
так как эти предметы хоть и имеются на складе на ТЕКУЩИЙ МОМЕНТ ВРЕМЕНИ,
но на момент актуальности перемещения или расходования (на которое мы хотели бы записать предмет)
данного предмета на складе ещё не было.

*/



x_pak = json_agg(query1) FROM ---- Список предметов, находящихся на указанном складе z_id_location и имеющих тип z_id_nomen ----
(
  SELECT

    a.*,

    COALESCE(b.qty_minus, 0)             as "QtySelect", ---- Если речь идёт о выборке предметов на расход, то здесь появятся ранее выбранные величины ----

    1 - SIGN( COALESCE(b.id_item, 0) )   as "FlagQty",   ---- Если = 0 то значит, что кол-во на расход уже указано в wms.mvcx, если = 1 то данных по расходу нет ----

    CASE WHEN a."DateItem" < z_date_of_sampling THEN 0 ELSE 1 END as "FlagVoc" ---- Есть ли нарушение хронологии (=1) ли нет (=0) ----


  FROM wms.rs_item_v2(i_lang) a 

  LEFT JOIN (select * from temp_browse_items where id_request = z_id_request) b ON a."IdItem" = b.id_item

  WHERE a."Qty2" > 0 AND a."FlagArrival" = 1 AND a."IdLocation" = z_id_location AND a."IdNomen" = z_id_nomen

  ORDER BY a."Rank"

) query1;

o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
o_res    := xm.f_return_code_add (o_res, x_pak, 1, 1, 0, wms.gc_main_item(), z_group_items, z_group_items);


DELETE FROM temp_browse_items WHERE id_request = z_id_request;




/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
  v_id_lang   => 0,
  v_id_msg    => o_error,

  v_id_log_level => cn.log_level_error(),
  v_id_entity    => 0,
  v_id_object    => 0,
  v_id_reg       => 0,

  v_code_entity  => x_empty,
  v_code_object  => x_empty,
  v_code_lang    => x_empty,
  v_name_object  => x_empty,
  v_desc_object  => x_empty,
  v_prop_object  => x_empty,
  v_text_event   => x_msg,
  v_note_event   => x_empty,
  v_code_request => v_code,

  v_request      => v_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;
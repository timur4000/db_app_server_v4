CREATE PROCEDURE wms.p_mvcx_insert_one_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_item bigint, IN vn_qty numeric, IN vx_inv text, IN vx_rfid text, IN vx_code text, IN vx_barcode text, IN vb_exec_immediately boolean, IN vb_throw_exc boolean)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event         BIGINT       := 0;
 x_proc             TEXT         := 'wms.p_mvcx_insert_one_inner';  b_access  BOOLEAN  := FALSE;
 d_current          TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_location      INTEGER := 0; ---- Текущая локация предмета ----

 x_flag_action      INTEGER := 0;

 x_id_mov           BIGINT  := 0;

 x_item_time           TIMESTAMP(0);
 x_date_mov            wms.mv_main.d_mov%TYPE;

 x_rows_affected       BIGINT;
 x_exec_immediately    BIGINT := fn.bool_to_int(vb_exec_immediately);

BEGIN

/* =================================================================================================================================================== */

/*
   Для поддержания логической целостности данных и хронологического порядка, должно выполняться правило:

   При добавлении предмета на ПЕРЕМЕЩЕНИЕ или РАСХОДОВАНИЯ в рамках определённого значения id_mov
   (относящегося к ПЕРЕМЕЩЕНИЮ или РАСХОДОВАНИЮ), это самое ПЕРЕМЕЩЕНИЕ или РАСХОДОВАНИЕ должно быть
   по времени самым поздним, по отношению ко всем другим ПЕРЕМЕЩЕНИЯМ или РАСХОДОВАНИЯМ,
   в которых участвовал данный предмет.
 */


IF vn_qty <= 0 THEN
  o_error  := 60041;
  x_msg    := 'Incorrect quantity';
  x_note   := vn_qty::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


vx_inv     := fx.not_null(vx_inv);
vx_rfid    := fx.not_null(vx_rfid);  
vx_code    := fx.not_null(vx_code);
vx_barcode := fx.not_null(vx_barcode);

vi_mov     := fn.non_negative(vi_mov);
vi_item    := fn.non_negative(vi_item);

IF vi_item <= 0 AND vx_rfid != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_rfid = vx_rfid;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_code != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_code = vx_code;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_inv != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_inv_num = vx_inv;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_barcode != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_bar = vx_barcode;
  vi_item := COALESCE(vi_item, 0);
END IF;


IF vi_item <= 0 THEN
  o_error  := 60019;
  x_msg    := 'Could not find the item using the information you provided';
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF wms.f_item_exists(vi_item) = FALSE  THEN
  o_error  := 60019;
  x_msg    := 'The item you specified does not exist';
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


SELECT id_location,   d_mov  INTO x_id_location, x_date_mov  FROM wms.mv_main  WHERE id_mov = vi_mov;


IF x_id_location IS NULL THEN
  o_error  := 60041;
  x_msg    := 'Incorrect ID of a consumption object';
  x_note   := 'ID = ' || vi_mov::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


---- Предмет доступен для действий с ним начиная с этого момента времени ----
x_item_time := wms.f_item_history_last_time(vi_item);

IF x_item_time >= x_date_mov  THEN
  o_error  := 60041;
  x_msg    := 'The item you specified is not available at the time you specified';
  x_note   :=  fx.date_to_string_seconds(x_item_time);
  x_com    := 'The item you specified may be available for consumption beginning ' || fx.date_to_string_seconds(x_item_time);

  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



IF NOT EXISTS( SELECT * FROM xc.c_location WHERE id_object > 0 AND id_object = x_id_location ) THEN
  o_error  := 60041;
  x_msg    := 'No warehouse found';
  x_note   := 'ID = ' || x_id_location::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF NOT EXISTS( SELECT * FROM wms.v_item_real WHERE id_item = vi_item AND id_location = x_id_location) THEN
  o_error  := 60041;
  x_msg    := 'The item is not found at the location you specified';
  x_note   := '';
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



IF EXISTS(select * from wms.mvcx where id_item = vi_item and id_mov = vi_mov) THEN
  o_error  := 60052;
  x_msg    := 'This item is already on the specified list for consumption';
  x_note   := 'ID = '   || vi_item::TEXT;
  x_com    := vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



IF EXISTS(select * from wms.mvcx where id_item = vi_item and id_mov != vi_mov AND flag_action = 0) THEN
  o_error  := 60052;
  x_msg    := 'This item has been recorded for consumption on another list but the consumption has not yet been completed';
  x_note   := 'ID = '   || vi_item::TEXT;
  x_com    := vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF EXISTS(select * from wms.mvtx where id_item = vi_item and id_mov != vi_mov AND flag_action = 0) THEN
  o_error  := 60052;
  x_msg    := 'This item has been recorded for transfer but the transfer has not yet been completed';
  x_note   := 'ID = '   || vi_item::TEXT;
  x_com    := vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;






IF vb_exec_immediately AND x_date_mov >= d_current THEN
  o_error  := 60052;
  x_msg    := 'The time you specified has not yet arrived';
  x_note   := 'ID = '   || vi_mov::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


INSERT INTO wms.mvcx
(
  id_mov,
  id_item,
  qty_before,
  qty_minus,
  qty_after,
  flag_action,
  flag_sep
)

SELECT

  vi_mov,
  vi_item,
  qty_current,
  vn_qty,
  qty_current - vn_qty,
  x_flag_action,
  SIGN(ABS(sep_real) + ABS(sep_int))

FROM  wms.v_item_real WHERE id_item = vi_item AND id_location = x_id_location AND qty_current >= vn_qty;

GET DIAGNOSTICS x_rows_affected = ROW_COUNT;

IF x_rows_affected != 1 THEN
  o_error  := 60015;
  x_msg    := 'An error occurred while trying to add an item to the consumption list';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


INSERT INTO wms.h_item
(
  id_mov,
  id_type,
  id_item,
  flag_action,
  d_mov,
  qty_item
)

SELECT

  vi_mov,
  wms.f_mv_type_consumption(),
  vi_item,
  x_flag_action,
  x_date_mov,
  vn_qty

FROM wms.v_item_real WHERE id_item = vi_item AND id_location = x_id_location AND qty_current >= vn_qty;

GET DIAGNOSTICS x_rows_affected = ROW_COUNT;

IF x_rows_affected != 1 THEN
  o_error  := 60015;
  x_msg    := 'An error occurred while trying to add an item to the consumption list';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;









IF vb_exec_immediately THEN ---- В запросе пользователя указано, что необходимо немедленно осуществить расходование предмета ----

  call wms.p_mvcx_exec_inner
  (
      o_list       := x_pak,
      o_res        := o_res,
      o_error      := o_error,
      v_info       := v_info,
      i_invoker    := i_invoker,
      i_lang       := i_lang,
      v_lang       := v_lang,
      v_key        := v_key,
      v_req        := v_req,
      v_code       := v_code,

      vi_mov           := vi_mov,
      vi_item          := vi_item,
      vx_array_items   := x_empty,
      vb_together_only := vb_throw_exc,
      vb_cancel        := false
  );

END IF;




call wms.p_item_update_history
(
    i_invoker         := i_invoker,
    v_code_req        := v_code,
    v_client_req      := v_req,
    v_id_item         := vi_item,
    v_throw_exception := vb_throw_exc,
    v_id_mov          := x_id_mov
);



IF x_id_mov != vi_mov THEN
  o_error  := 60015;
  x_msg    := 'An error occurred while trying to add an item to the consumption list';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



x_note   := vi_mov::TEXT;
x_msg    := vi_item::TEXT;

o_res    := xm.f_return_code(0, x_exec_immediately, 0, x_msg, x_note, v_req, x_pak, x_com);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person    => i_invoker,
  v_id_lang      => 0,
  v_id_msg       => o_error,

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

IF xm.f_return_code_error(o_res, true) = FALSE THEN ---- Если в o_res ошибки нет, то сформируем значение o_res с кодом ошибки ----
  o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_empty, x_com);
END IF;

END;
$$;
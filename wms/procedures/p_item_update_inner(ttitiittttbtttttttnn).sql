CREATE PROCEDURE wms.p_item_update_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_item bigint, IN vx_inv text, IN vx_code text, IN vx_cell text, IN vx_rfid text, IN vx_bar text, IN vx_name text, IN vx_note text, IN vn_price numeric, IN vn_qty numeric)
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

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_item_update_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 b_code        BOOLEAN := FALSE; ---- Необходимо установить уникальный код               предмета ----
 b_inv         BOOLEAN := FALSE; ---- Необходимо установить уникальный инвентарный номер предмета ----

 x_id_asset    INTEGER := 0;
 x_sep_int     INTEGER := 0;
 x_sep_real    INTEGER := 0;
 x_id_nomen    INTEGER := 0;

 x_id_mov_first     BIGINT  := 0;
 x_id_mov_temp      BIGINT  := 0;

 x_qty           NUMERIC(19, 4);
 x_price         NUMERIC(19, 4);

 x_count_qty       INTEGER := 0;
 x_count_price     INTEGER := 0;

 x_price_or_qty_changed INTEGER := 0;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

  ro.is_w_chief              (i_invoker)  OR
  ro.is_w_manager            (i_invoker)  OR
  ro.is_w_operator           (i_invoker)  OR
  ro.is_w_inspector          (i_invoker)  OR
  ro.is_admin_or_deputy      (i_invoker) ;


IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to change properties of an item';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

SELECT id_mov, id_nomen, unit_price, qty_start INTO x_id_mov_first, x_id_nomen, x_price, x_qty FROM wms.w_item WHERE id_item = vi_item;

IF x_id_mov_first IS NULL OR x_id_nomen IS NULL THEN
  o_error  := 60019;
  x_msg    := 'The item you specified was not found';
  x_note   := 'ID = ' || vi_item::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;




SELECT id_asset INTO x_id_asset FROM wms.w_nomen WHERE id_nomen = x_id_nomen;

IF x_id_asset IS NULL THEN
  o_error  := 60041;
  x_msg    := 'Incorrect nomenclature ID';
  x_note   := 'ID = ' || x_id_nomen::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF x_id_asset = xn.int4_wms_asset_separable_int() THEN
  x_sep_int := 1;
END IF;

IF x_id_asset =xn.int4_wms_asset_separable_real() THEN
  x_sep_real := 1;
END IF;

IF x_sep_int = 0 AND x_sep_real = 0 AND vn_qty != 1 THEN
  o_error  := 60041;
  x_msg    := 'For an item of this type, the quantity must be equal to one';
  x_note   := 'Nomenclature ID = ' || x_id_nomen::TEXT;
  o_res    := xm.f_return_code(o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;


vx_rfid  := fx.not_null(vx_rfid);
vx_name  := fx.not_null(vx_name);
vx_note  := fx.not_null(vx_note);

vx_bar   := fx.not_null(vx_bar);
vx_inv   := fx.not_null(vx_inv);
vx_code  := fx.not_null(vx_code);
vx_cell  := fx.not_null(vx_cell);

-------------------------------------------------------------------------------------------------------------------------------------
IF  (vn_price < 0) OR (vn_price = 0 AND ( xn.bool_wms_allow_empty_price() = FALSE ) ) THEN
  o_error  := 60041;
  x_msg    := 'You have specified an incorrect price for the item';
  x_note   := COALESCE( vn_price::TEXT , 'NULL' );
  o_res    := xm.f_return_code(o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;
-------------------------------------------------------------------------------------------------------------------------------------
IF  (vn_qty <= 0) OR (vn_qty IS NULL) THEN
  o_error  := 60041;
  x_msg    := 'You have specified an incorrect quantity for the item';
  x_note   := COALESCE( vn_qty::TEXT, 'NULL');
  o_res    := xm.f_return_code(o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;
-------------------------------------------------------------------------------------------------------------------------------------

---- Цену и количество товара можно менять только в том случае, если данный товар не участвовал в перемещении или расходовании ----

Select id_mov INTO x_id_mov_temp From wms.mvtx WHERE id_item = vi_item ORDER BY id_row DESC LIMIT 1;

x_id_mov_temp := COALESCE( x_id_mov_temp, 0 );

IF (x_id_mov_temp > 0) AND ( (vn_qty != x_qty) OR (vn_price != x_price) ) THEN
  ---- Данный предмет найден в "перемещении" и стало быть нельзя менять количество или цену ----
  o_error  := 60052;
  x_msg    := 'You cannot change the quantity or price of the item because this item has already been recorded for transfer';
  x_note   := wms.txt_mvt_by_id (i_lang, x_id_mov_temp);
  x_com    := wms.js_mvt_by_id  (i_lang, x_id_mov_temp);
  o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;

-------------------------------------------------------------------------------------------------------------------------------------

Select id_mov INTO x_id_mov_temp From wms.mvcx WHERE id_item = vi_item ORDER BY id_row DESC LIMIT 1;

x_id_mov_temp := COALESCE( x_id_mov_temp, 0 );

IF (x_id_mov_temp > 0) AND ( (vn_qty != x_qty) OR (vn_price != x_price) ) THEN
  ---- Данный предмет найден в "расходовании" и стало быть нельзя менять количество или цену ----
  o_error  := 60052;
  x_msg    := 'You cannot change the quantity or price of the item because this item has already been recorded for consumption';
  x_note   := wms.txt_mvc_by_id (i_lang, x_id_mov_temp);
  x_com    := wms.js_mvc_by_id  (i_lang, x_id_mov_temp);
  o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
RETURN; END IF;

-------------------------------------------------------------------------------------------------------------------------------------

IF LENGTH(vx_code) = 0 THEN ---- Пользователь задал пустой код предмета ----

  b_code := TRUE;
  vx_code:= (vi_item)::TEXT || '-' || /* fx.day_code() || '-' || */ fx.random_code(4);
  IF EXISTS( select * from wms.w_item WHERE f_code = vx_code ) THEN
    vx_code:= (vi_item)::TEXT || '-' || /* fx.day_code() || '-' || */ fx.random_code(8);
  END IF;

ELSE ---- Пользователь изменил код предмета, но указал уже существующий код другого предмета ----

  IF EXISTS(select * from wms.w_item where id_item != vi_item AND f_code = vx_code) THEN
    o_error  := 60043;
    x_msg    := 'The item code you specified is already in use by another item';
    x_note   := vx_code;
    o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
  RETURN; END IF;

END IF;

-------------------------------------------------------------------------------------------------------------------------------------

IF LENGTH(vx_inv) = 0 THEN ---- Пользователь задал пустой инвентарный код предмета ----

  b_inv     := TRUE;
  vx_inv    := (vi_item)::TEXT || '-' || fx.random_code(4);
  IF EXISTS( select * from wms.w_item WHERE f_inv_num = vx_inv ) THEN
    vx_inv := (vi_item)::TEXT || '-' || fx.random_code(8);
  END IF;

ELSE  ---- Пользователь изменил инвентарный номер, но указал уже существующий номер другого предмета ----

  IF EXISTS(select * from wms.w_item where id_item != vi_item AND f_inv_num = vx_inv) THEN
    o_error  := 60043;
    x_msg    := 'The inventory number of the item you specified is already in use by another item';
    x_note   := vx_inv;
    o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
  RETURN; END IF;

END IF;

-------------------------------------------------------------------------------------------------------------------------------------

IF ( LENGTH(vx_rfid) > 0 ) THEN
  IF EXISTS(select * from wms.w_item where id_item != vi_item AND f_rfid = vx_rfid) THEN
    o_error  := 60043;
    x_msg    := 'The RFID code of the item you specified is already in use by another item';
    x_note   := vx_rfid;
    o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
  RETURN; END IF;
END IF;

IF ( LENGTH(vx_bar) > 0 ) THEN
  IF EXISTS(select * from wms.w_item where id_item != vi_item AND f_bar = vx_bar) THEN
    o_error  := 60043;
    x_msg    := 'The barcode of the item you specified is already in use by another item';
    x_note   := vx_bar;
    o_res    := xm.f_return_code  (o_error, vi_item, 0,x_msg, x_note, v_req);
  RETURN; END IF;
END IF;

-------------------------------------------------------------------------------------------------------------------------------------

UPDATE wms.w_item   SET   f_inv_num = vx_inv     WHERE id_item = vi_item AND f_inv_num   != vx_inv;
UPDATE wms.w_item   SET   f_code    = vx_code    WHERE id_item = vi_item AND f_code      != vx_code;
UPDATE wms.w_item   SET   f_cell    = vx_cell    WHERE id_item = vi_item AND f_cell      != vx_cell;
UPDATE wms.w_item   SET   f_rfid    = vx_rfid    WHERE id_item = vi_item AND f_rfid      != vx_rfid;
UPDATE wms.w_item   SET   f_bar     = vx_bar     WHERE id_item = vi_item AND f_bar       != vx_bar;

INSERT INTO wms.w_item_txt (id_item, id_lang, f_name, f_note)
  VALUES (vi_item, i_lang, vx_name, vx_note)
    ON CONFLICT DO NOTHING;

UPDATE wms.w_item_txt SET f_name = vx_name, f_note = vx_note WHERE id_item = vi_item and id_lang = i_lang;

UPDATE wms.w_item   SET   unit_price = vn_price            WHERE id_item = vi_item AND unit_price != vn_price;
get diagnostics     x_count_price = row_count;

UPDATE wms.w_item   SET   qty_start = vn_qty, qty_current = vn_qty  WHERE id_item = vi_item AND qty_start != vn_qty;
get diagnostics     x_count_qty   = row_count;

IF (x_count_price > 0) OR (x_count_qty > 0) THEN

  x_price_or_qty_changed := 1;

  ---- Если менялась цена предмета или количество, тогда делаем перерасчёт суммарных данных в объекте "Поступление" ----
  CALL wms.p_mva_calculate_inner ( vi_mov => x_id_mov_first );

END IF;




/* Далее идёт блок вывода результирующих данных */

o_res   := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_pak, x_com);

x_pak   := wms.js_item_by_id_v2(i_lang, vi_item);
o_res   := xm.f_return_code_add ( o_res, x_pak, 1, 1, o_error, wms.gc_main_item());

x_pak   := wms.js_mva_by_id(i_lang, vi_item);
o_res   := xm.f_return_code_add ( o_res, x_pak, 2, 2, o_error, wms.gc_mv_arrival());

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

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;
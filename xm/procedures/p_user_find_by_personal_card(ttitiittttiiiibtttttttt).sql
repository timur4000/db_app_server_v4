CREATE PROCEDURE xm.p_user_find_by_personal_card(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_limit integer, IN vi_offset integer, IN vi_count integer, IN vi_person integer, IN vi_reg bigint, IN vx_person_code text, IN vx_rfid_tag text, IN vx_barcode text, IN vx_login text, IN vx_passport text, IN vx_person_fn text, IN vx_person_sn text, IN vx_person_pn text)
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
 x_proc        TEXT     := 'xm.p_user_find_by_personal_card'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

BEGIN
  
/* =================================================================================================================================================== */

o_list := cx.empty_json_collection();

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

  vi_reg         := fn.non_negative(vi_reg);
  vi_person      := fn.non_negative(vi_person);
  
  vx_person_code := fx.not_null(vx_person_code);
  vx_rfid_tag    := fx.not_null(vx_rfid_tag);
  vx_barcode     := fx.not_null(vx_barcode);

  vx_login       := fx.not_null(vx_login);
  vx_passport    := fx.not_null(vx_passport);
  
  vx_person_fn   := fx.not_null(vx_person_fn);
  vx_person_sn   := fx.not_null(vx_person_sn);
  vx_person_pn   := fx.not_null(vx_person_pn);

b_access := FALSE 
  OR ro.is_hr_chief(i_invoker)     OR ro.is_hr_officer(i_invoker)   OR ro.is_w_operator(i_invoker)
  OR ro.is_w_inspector(i_invoker)  OR ro.is_w_manager(i_invoker)    OR ro.is_w_chief(i_invoker)
  OR ro.is_hr_manager(i_invoker)   OR ro.is_hr_registrar(i_invoker) OR ro.is_hr_report_attendance(i_invoker)
  OR ro.is_hr_spectator(i_invoker) OR ro.is_admin_or_deputy(i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select data about persons';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

--------------------------------------------------------------------------------------------------------------------------------------------------------

call xm.p_get_limit_and_offset ( v_req := v_req, v_limit_default := 100000, o_limit := vi_limit, o_offset := vi_offset,  o_count_only := vi_count  );

--------------------------------------------------------------------------------------------------------------------------------------------------------

IF vi_reg > 0 THEN ---- Попробуем найти пользователя по ID REG ----

  SELECT id_person INTO vi_person FROM xm.h_person WHERE id_reg = vi_reg;
  vi_person := fn.non_negative(vi_person);

  IF vi_person < 1 THEN ---- Клиенту не будет возвращена ошибка, но сообщение и примечание он получит ----
    x_msg   := 'Could not find a person by Registration ID'; x_note := 'Registration ID = ' || vi_reg::TEXT;
    o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  RETURN; END IF;

END IF;

--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vi_person > 0)  THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang, vi_person) ) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_person_code != x_empty) THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang) WHERE "UserCode" ilike vx_person_code ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_rfid_tag != x_empty) THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang) WHERE "UserRfid" ilike vx_rfid_tag ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_barcode != x_empty) THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang) WHERE "UserBarcode" ilike vx_barcode ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_passport != x_empty) THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang) WHERE "UserPassport" ilike vx_passport ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_login != x_empty) THEN
  o_list := json_agg(query1) FROM (SELECT * from xm.rs_person_v1(i_lang) WHERE "UserLogin" ilike vx_login ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------
IF (vx_person_sn != x_empty) OR (vx_person_fn != x_empty) OR (vx_person_pn != x_empty) THEN ---- Поиск по Фамилии, Имени, Отчеству ----
  o_list := json_agg(query1)
  FROM
    (
    SELECT * from xm.rs_person_v1(i_lang)
    WHERE ( "SurName" ILIKE vx_person_sn ) OR ( "FirstName" ILIKE vx_person_fn ) OR ( "Patronymic" ILIKE vx_person_pn )
    ORDER BY "UserRank" LIMIT vi_limit OFFSET vi_offset
   ) query1;
  o_list := fx.check_collection_is_not_null(o_list);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------------------------

o_error := 60001;
x_msg   := 'You have not provided any information to search for data';
o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);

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
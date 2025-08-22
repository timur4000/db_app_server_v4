CREATE PROCEDURE xm.p_user_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer, IN vi_status integer, IN vi_gen integer, IN vi_cat integer, IN vi_pos integer, IN vi_unit integer, IN vi_role integer, IN vi_age_min integer, IN vi_age_max integer, IN vi_has_login integer, IN vi_person_acc integer, IN vi_service_acc integer, IN vi_count integer, IN vi_offset integer, IN vi_limit integer, IN vx_login text, IN vx_person_sn text, IN vx_person_fn text, IN vx_person_code text, IN vx_person_bar text, IN vx_person_rfid text)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	         TEXT := '';
  x_exc		       TEXT := '';
  x_pak          TEXT := '';
  x_com          TEXT := '';
  x_note		     TEXT := '';
  x_table	       TEXT := '';
  x_state        TEXT := '';
  x_empty        TEXT := '';
  x_id_event     BIGINT   := 0;
  x_proc         TEXT     := 'xm.p_user_select_inner'; b_access BOOLEAN;
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  z_id_status     INTEGER  := vi_status;
  z_id_person     INTEGER  := vi_person;

  z_id_gen        INTEGER  := vi_gen;
  z_id_cat        INTEGER  := vi_cat;
  z_id_pos        INTEGER  := vi_pos;
  z_id_unit       INTEGER  := vi_unit;
  z_id_role       INTEGER  := vi_role;
  z_age_min       INTEGER  := vi_age_min;
  z_age_max       INTEGER  := vi_age_max;
  z_has_login     INTEGER  := vi_has_login;

  z_person_acc    INTEGER  := fn.non_negative(vi_person_acc  );
  z_service_acc   INTEGER  := fn.non_negative(vi_service_acc );

  z_person_sn      TEXT := vx_person_sn;
  z_person_fn      TEXT := vx_person_fn;
  z_person_rfid    TEXT := vx_person_rfid;
  z_person_code    TEXT := vx_person_code;
  z_person_barcode TEXT := vx_person_bar;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := 
  ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_deputy (i_invoker) OR 
  ro.account_hr(i_invoker) OR ro.account_wms(i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of user accounts';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF ro.is_sec_admin(i_invoker) = FALSE AND ro.is_auditor(i_invoker) = FALSE THEN
  ---- Служебные учётные записи может видеть только администратор, security administrator и аудитор ----
  z_person_acc := 1; z_service_acc = 0;
END IF;

IF (z_person_acc = 0) AND (z_service_acc = 0) THEN
   z_person_acc := 1; z_service_acc = 1; 
END IF;


CALL xm.p_get_limit_and_offset ( v_limit_default := 100000, o_limit := vi_limit, o_offset := vi_offset, o_count_only := vi_count );


z_person_sn := fx.not_null(z_person_sn);
IF z_person_sn != x_empty THEN
  z_person_sn := '%' || z_person_sn || '%';
END IF;

z_person_fn := fx.not_null(z_person_fn);
IF z_person_fn != x_empty THEN
  z_person_fn := '%' || z_person_fn || '%';
END IF;


o_list := json_agg(query1) FROM ---- Основной источник данных - табличная функция xm.rs_person_v1 ----
(
SELECT 
  
  a1.* 

FROM xm.rs_person_v1(i_lang, z_id_person)  a1

LEFT JOIN (select * from xm.k_role_person where id_role = z_id_role) a2 ON a1."IdPerson" = a2.id_person

WHERE

---- ---- ---- xm.f_where( a1."IdPerson", z_id_person) AND

    (  
      (z_id_status > 0 AND a1."IdStatus" = z_id_status)
      OR 
      (z_id_status = 0 AND a1."IdStatus" != cn.status_deleted() )
    )
    
    AND
    xm.f_where(a1."IdGender", z_id_gen)
    AND
    xm.f_where(a1."IdCategory", z_id_cat)
    AND
    xm.f_where(a1."IdPosition", z_id_pos)
    AND
    xm.f_where(a2.id_role, z_id_role)
    AND
    xm.f_line_parent(z_id_unit, a1."LineUnit")
    AND
    ( (a1."UserAge" <= z_age_max AND a1."UserAge" >= z_age_min) OR (z_age_max < z_age_min) OR (z_age_max < 1))
    AND
    ( a1."HasLogin" = z_has_login OR z_has_login < 1)
    AND 
  
      (
        (a1."FlagHr" = z_person_acc)         OR          (a1."FlagSa" = z_service_acc)
      )

    AND
  
    xm.f_like(a1."UserLogin", vx_login)
    AND
    xm.f_like (a1."UserCode", z_person_code)
    AND
    xm.f_like (a1."UserBarcode", z_person_barcode)
    AND
    xm.f_like (a1."UserRfid", z_person_rfid)
    AND
    xm.f_like (COALESCE(a1."SurName", x_empty), z_person_sn)
    AND
    xm.f_like (COALESCE(a1."FirstName", x_empty), z_person_fn)

ORDER BY  a1."UserRank" LIMIT vi_limit OFFSET vi_offset
)  query1;

o_list := fx.check_collection_is_not_null(o_list);

IF vi_count > 0 THEN

  vi_count   	:= 	JSON_ARRAY_LENGTH(o_list::JSON);
  x_msg       := 	vi_count::TEXT;
  o_res       := 	xm.f_return_code(0, vi_count, 0, x_msg, x_note, v_req, x_pak, x_com);
  o_list      := 	cx.empty_json_collection();

RETURN; END IF;

x_msg  := xm.f_message_for_return_code(o_list, vi_count);
o_res  := xm.f_return_code(0, vi_count, 0, x_msg, x_note, v_req, x_pak, x_com);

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
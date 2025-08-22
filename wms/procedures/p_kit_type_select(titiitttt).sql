CREATE PROCEDURE wms.p_kit_type_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_kit_type_select';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_limit        INTEGER := 10000;
 z_offset       INTEGER := 0;
 z_count        INTEGER := 0;

 z_id_object    INTEGER;
 z_id_entity    INTEGER;
 z_code_ent     TEXT := cx.ce_kit(); ---- Сущность "Тип комплекта" ----

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_object  := xm.f_json_nn_int4  ('IdTypeKit', v_req);

z_limit      := xm.f_json_nn_int4  ('Limit',     v_req);
z_offset     := xm.f_json_nn_int4  ('Offset',    v_req);
z_count      := xm.f_json_nn_int4  ('Count',     v_req);

b_access :=

    ro.account_wms    (i_invoker)  OR
    ro.is_hr_chief    (i_invoker)  OR
    ro.is_auditor     (i_invoker)  OR
    ro.is_sec_admin   (i_invoker)  OR
    ro.is_deputy      (i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of kit types';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

CALL xm.p_get_limit_and_offset (   v_limit_default := 100000, o_limit := z_limit, o_offset := z_offset, o_count_only := z_count );


z_id_entity := xm.f_get_id_entity( z_code_ent, true );


x_pak := json_agg(query1)

FROM
(
  SELECT

    a1.*,

    COALESCE(n1.f_name,  a1."CodeTypeKit" || ' (' || a1."IdTypeKit"::TEXT || ')' ) AS "NameTypeKit",

    COALESCE(n1.f_note,  ''::TEXT) AS "NoteTypeKit"

  FROM wms.v_kit_type_v1 a1

  LEFT JOIN ( SELECT * FROM xc.t_classifier WHERE id_entity = z_id_entity AND id_lang = i_lang ) n1 ON a1."IdTypeKit" = n1.id_object

  WHERE       xm.f_where("IdTypeKit", z_id_object)
  
  ORDER BY a1."PathObject" LIMIT z_limit OFFSET z_offset

) query1;

x_pak := fx.check_collection_is_not_null(x_pak);

IF z_count > 0 THEN
  z_count   	:= 	JSON_ARRAY_LENGTH(x_pak::JSON);
  x_msg       := 	z_count::TEXT;
  o_res       := 	xm.f_return_code(0, z_count, 0, x_msg, x_note, v_req, x_pak, x_com);
  x_pak       := 	cx.empty_json_collection();
RETURN; END IF;

o_res   := xm.f_return_code     (0, 0, 0, x_msg, x_note, v_req, x_empty, x_com);

o_res   := xm.f_return_code_add (o_res, x_pak, 1,1, o_error,  z_code_ent);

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
 
END
$$;
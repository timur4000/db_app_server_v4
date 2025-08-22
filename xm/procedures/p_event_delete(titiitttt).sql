CREATE PROCEDURE xm.p_event_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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

 x_proc        TEXT     := 'xm.p_event_delete'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 zd_start      TIMESTAMP; zd_end TIMESTAMP; x_rows BIGINT; b_access BOOLEAN := false;

 vx_list_of_id  TEXT := x_empty; ---- List of id's comma separated.  Example:   5897,5898,5899,12034,12067 

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check ( i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access ); IF b_access = false THEN RETURN; END IF;


zd_start      := xm.f_json_timestamp ('DateStart', '19010101'::DATE, v_req);
zd_end        := xm.f_json_timestamp ('DateEnd',   '19010101'::DATE, v_req);
vx_list_of_id := xm.f_json_text      ( 'ListOfId',   v_req ) ;

vx_list_of_id = REPLACE(vx_list_of_id, ' ', '');
vx_list_of_id = REPLACE(vx_list_of_id, '[', '');
vx_list_of_id = REPLACE(vx_list_of_id, ']', '');



b_access :=  ro.is_sec_admin(i_invoker)     OR     ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to delete entries from the event log';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



IF zd_start >= zd_end THEN
  o_error := 60041; x_msg := 'The start date of the period must precede the end date of the period'; x_note := 'Incorrect data in the request from the client';
  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




if (vx_list_of_id = x_empty) THEN

  DELETE FROM xm.h_event WHERE d_event >= zd_start AND d_event < zd_end;
  GET DIAGNOSTICS x_rows = ROW_COUNT;

ELSE

  WITH deleted_rows AS
  (
   DELETE FROM xm.h_event
     WHERE
       d_event >= zd_start AND d_event < zd_end
       AND
       id_event::TEXT IN (SELECT DISTINCT (x) FROM UNNEST(STRING_TO_ARRAY(vx_list_of_id, ',')) x)
     RETURNING id_event
  )
  SELECT count(*),  json_agg(deleted_rows.id_event) INTO x_rows, x_pak FROM deleted_rows;

END IF;

x_msg := 'Records deleted: ' || x_rows::TEXT;


IF x_rows = 0 THEN
  o_error := 60001; x_msg := 'No records were deleted';
  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


o_res := xm.f_return_code(o_error, x_rows, 0, x_msg, x_note, v_req, x_pak, x_com);
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, o_error, 'IdEvent');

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
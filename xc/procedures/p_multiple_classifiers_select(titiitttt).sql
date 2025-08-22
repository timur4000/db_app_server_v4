CREATE PROCEDURE xc.p_multiple_classifiers_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xc.p_multiple_classifiers_select'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_comma       CHAR(1) := ','; b_access BOOLEAN;

 x_id_reg       INT8;
 x_id_object    INT4;

 x_code_entity   TEXT := '';
 x_include_list  TEXT := '';
 x_exclude_list  TEXT := '';
 x_return_code   TEXT := '';
  
 x_iterator      INT4 := 0; 

 r_rec      record;
 r_cursor   cursor ( v_list_ex TEXT, v_list_in TEXT )

   FOR
   SELECT
     a.f_code
   FROM
     (select f_code, (x_comma || f_code || x_comma) as f_code_comma from xc.v_list_of_classifiers) a
   WHERE 
     ( (v_list_in = x_empty) OR ( v_list_in != x_empty AND POSITION( f_code_comma IN x_include_list ) > 0 ) )
     AND
     ( (v_list_ex = x_empty) OR ( v_list_ex != x_empty AND POSITION( f_code_comma IN v_list_ex )      = 0 ) );

BEGIN ---- Эта процедура вернёт все строки одного или нескольких классификаторов (в зависимости от запроса клиента) ---- 
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_include_list := xm.f_json_string_trim ('IncludeList', x_empty, v_req); ---- Список сущностей через запятую ----
x_exclude_list := xm.f_json_string_trim ('ExcludeList', x_empty, v_req); ---- Список сущностей через запятую ----

-----------------------------------------------------------------------------------------------------------------------------

x_include_list := REPLACE(x_include_list, ' ', x_empty);
x_exclude_list := REPLACE(x_exclude_list, ' ', x_empty);

IF x_include_list != x_empty THEN
  x_include_list := x_comma || x_include_list || x_comma;
END IF;

IF x_exclude_list != x_empty THEN
  x_exclude_list := x_comma || x_exclude_list || x_comma;
END IF;

o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

open r_cursor(x_exclude_list, x_include_list);
loop

  fetch r_cursor into r_rec; exit when not found;

  x_iterator := x_iterator + 1;
  
  x_code_entity := r_rec.f_code;

  call xc.p_classifier_select_inner
  (
      o_list    => x_pak,
      o_res     => x_return_code,
      o_error   => o_error,
      v_info    => v_info,
      i_invoker => i_invoker,
      i_lang    => i_lang,
      v_lang    => v_lang,
      v_key     => v_key,
      v_req     => x_req,
      v_code    => v_code,
    
      vi_entity => 0,
      vx_entity => x_code_entity,
      vi_object => x_id_object,
      vi_reg    => x_id_reg
    );

   o_res := xm.f_add_collection_if_no_error(o_error, o_res, x_pak, x_iterator, x_iterator, x_code_entity, x_code_entity,  x_code_entity, v_lang );

end loop;
close r_cursor;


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
CREATE PROCEDURE xm.p_translation_dictionary_select_v1(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_proc		  TEXT := 'xm.p_translation_dictionary_select';
 x_msg	    TEXT := '';
 x_exc		  TEXT := '';
 x_pak      TEXT := '';
 x_com      TEXT := '';
 x_note		  TEXT := '';
 x_table	  TEXT := '';
 x_state    TEXT := '';
 x_empty    TEXT := '';
 x_id_msg   INT4 :=  0;
 x_id_event INT8 :=  0;

 d_current  TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 
 
 x_id_lang_eng   INTEGER := xm.f_get_id_lang_eng(); b_access BOOLEAN;

BEGIN
 
/*============================================================================================================================*/

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

/*============================================================================================================================*/

x_pak := json_agg(record_set) FROM 
(
SELECT

  dic.f_code          as "CodeMsg",
  eng_language.f_msg  as "TextEng",
  COALESCE(user_language.f_msg, eng_language.f_msg) as "TextMsg"

  FROM xm.a_dic dic
   
  inner JOIN
  (SELECT id_msg, f_msg FROM xm.a_dic_txt where id_lang = x_id_lang_eng ) eng_language  ON dic.id_msg = eng_language.id_msg        
  LEFT JOIN 
  (SELECT id_msg, f_msg FROM xm.a_dic_txt where id_lang = i_lang        ) user_language ON dic.id_msg = user_language.id_msg

  UNION
  
  SELECT
   msg.f_code as "CodeMsg",
   t1.f_msg   as "TextEng",
   COALESCE(t2.f_msg, t1.f_msg) as "TextMsg"
  FROM 
    (select a1.id_msg, a1.f_code from xm.a_message a1 left join (select f_code from xm.a_dic) a2 on a1.f_code = a2.f_code WHERE a2.f_code IS NULL) msg
  inner join
  (select id_msg, f_msg  FROM xm.a_message_txt where id_lang = x_id_lang_eng) t1 ON t1.id_msg = msg.id_msg
  left join
  (select id_msg, f_msg  FROM xm.a_message_txt where id_lang = i_lang       ) t2 ON t2.id_msg = msg.id_msg
  
  ORDER BY 1
  
) record_set;


x_com   := v_lang;
o_error := 0;
o_res   := xm.f_return_code    (o_error, 0, 0, x_empty, x_empty, v_req, x_empty, x_com);
o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, o_error, 'Dictionary','Dictionary', 'A dictionary for translations');


EXCEPTION WHEN OTHERS THEN GET STACKED DIAGNOSTICS x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL, x_e3 = PG_EXCEPTION_CONTEXT, x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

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
    v_code_request => x_empty,

    v_request      => v_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
  );

o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_exc, v_req, x_pak, x_com);

END;
$$;
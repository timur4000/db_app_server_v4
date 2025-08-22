CREATE PROCEDURE wms.p_batch_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_contract integer, IN vi_batch integer, IN vi_man integer, IN vd_start timestamp without time zone, IN vd_end timestamp without time zone, IN vx_code text, IN vx_name text, IN vi_count integer, IN vi_limit integer, IN vi_offset integer)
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
 x_proc        TEXT         := 'wms.p_batch_select_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_batch_id_default INTEGER;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

    ro.account_wms             (i_invoker)  OR
    ro.is_auditor              (i_invoker)  OR
    ro.is_sec_admin            (i_invoker)  OR
    ro.is_admin_or_deputy      (i_invoker)  ;


IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of consignments';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

CALL xm.p_get_limit_and_offset (   v_limit_default := 100000, o_limit := vi_limit, o_offset := vi_offset, o_count_only := vi_count );

  vi_man      := fn.non_negative (vi_man);
  vi_batch    := fn.non_negative (vi_batch);
  vi_contract := fn.non_negative (vi_contract);

  vx_code     := fx.not_null(vx_code);
  vx_name     := fx.not_null(vx_name);


 IF vi_batch > 0 THEN
  
     vi_contract := 0;
     vi_man      := 0;
     vd_start    := null;
     vd_end      := null;
     vx_code     := x_empty;
     vx_name     := x_empty;
  
  END IF;


  vd_start       := COALESCE (vd_start, CURRENT_DATE - INTERVAL '100 years');
  vd_end         := COALESCE (vd_end,   CURRENT_DATE + INTERVAL '100 years');




  IF vi_contract < 1 THEN ---- Если указан контракт по умолчанию то хотя бы одна его партия по умолчанию должна быть в выборке ----

     SELECT id_batch INTO x_batch_id_default FROM wms.w_batch WHERE id_contract = vi_contract;

  END IF;



o_list := json_agg(query1)

FROM
(

   SELECT a.* FROM wms.rs_batch_v1 ( i_lang, vi_contract ) a
	 
	 INNER JOIN xc.v_manufacturer_s2 b on a."IdMan" = b.id_object

	 WHERE
	 
   (

     1=1

     AND xm.f_where ( a."IdBatch",    vi_batch )

     AND xm.f_where_parent_object ( b.line_parent, vi_man, a."IdMan" )

     AND xm.f_where ( a."DateStart", vd_start, vd_end )

     AND xm.f_like  ( a."CodeContract", vx_code )

     AND xm.f_like  ( a."NameContract", vx_name )

     AND ( (vi_contract > 0) OR (vi_batch > 0) ) ---- Хотя бы одно значение: ID контракта или ID партии должно быть больше нуля ----

   )
   
   OR

   ( 
   x_batch_id_default > 0 AND a."IdBatch" = x_batch_id_default
   )
      
   ORDER BY a."DateStart", a."CodeContract", a."CodeBatch", a."IdContract", a."IdBatch", a."Rank"
	 	 
LIMIT vi_limit OFFSET vi_offset

) query1;



o_list := fx.check_collection_is_not_null(o_list);


IF vi_count > 0 THEN

  vi_count   	:= 	JSON_ARRAY_LENGTH(o_list::JSON);
  x_msg       := 	vi_count::TEXT;
  o_res       := 	xm.f_return_code(0, vi_count, 0, x_msg, x_note, v_req, x_pak, x_com);
  o_list      := 	cx.empty_json_collection();

RETURN; END IF;


x_msg  := xm.f_message_for_return_code(o_list, vi_count);
o_res  := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_empty, x_com);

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
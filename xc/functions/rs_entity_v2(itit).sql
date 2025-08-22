CREATE FUNCTION xc.rs_entity_v2(v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_entity integer DEFAULT 0, v_code_entity text DEFAULT ''::text) RETURNS TABLE("IdEntity" integer, "MaxNestingLevel" integer, "RankEntity" text, "CodeEntity" text, "GroupEntity" text, "SectionEntity" text, "NameTable" text, "TagEntity" text, "ReadOnlyColumns" text, "ServiceInfo" text, "FlagInsert" integer, "FlagUpdate" integer, "FlagDelete" integer, "FlagClassifier" integer, "NameEntity" text, "NoteEntity" text, "DescEntity" text)
    LANGUAGE plpgsql
    AS $$

BEGIN

v_id_lang   := xm.f_get_id_lang(v_id_lang, v_code_lang);
v_id_entity := xm.f_get_id_entity(v_id_entity, v_code_entity);


RETURN QUERY

SELECT  

t1.*,
 
COALESCE(t2.f_name,  ''::TEXT) AS "NameEntity", 
COALESCE(t2.f_note,  ''::TEXT) AS "NoteEntity",  
COALESCE(t2.f_desc,  ''::TEXT) AS "DescEntity"  

FROM

  xc.v_entity_v1 t1

LEFT JOIN 

  ( SELECT * FROM xm.a_entity_txt WHERE id_lang = v_id_lang )  t2

  ON t1."IdEntity" = t2.id_entity

WHERE t1."IdEntity" = v_id_entity OR v_id_entity < 1

ORDER BY t1."GroupEntity", t1."SectionEntity", t1."RankEntity", t1."CodeEntity";

END; $$;
CREATE FUNCTION xc.f_get_object_names_as_json(vx_entity text, vi_object integer) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE
 
 x_json TEXT;

BEGIN 

x_json := json_agg(x) FROM 
(     
SELECT "IdObject", "CodeLanguage", "NameObject" FROM xc.rs_object_names(null, vi_object, null, vx_entity) 
) x;

x_json := COALESCE(x_json, '[]');

return x_json;
 
END;

$$;
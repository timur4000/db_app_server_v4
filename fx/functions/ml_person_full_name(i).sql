CREATE FUNCTION fx.ml_person_full_name(v_id_person integer) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN 

RETURN
(
SELECT STRING_AGG(a1.f_code || cx.separator1() || fx.person_name(a2.person_sn, a2.person_fn, a2.person_pn), cx.separator2()) AS localized_person_full_name 
FROM xm.a_lang a1
LEFT JOIN (SELECT * FROM xm.h_person_txt WHERE id_person = v_id_person) a2
ON a1.id_object = a2.id_lang 
WHERE a1.id_object > 0
);

END;
$$;
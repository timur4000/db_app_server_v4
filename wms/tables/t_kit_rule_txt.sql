CREATE TABLE wms.t_kit_rule_txt (
    id_rule integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.t_kit_rule_txt
    ADD CONSTRAINT uk_ml_kit_rule_txt UNIQUE (id_rule, id_lang);
 
ALTER TABLE ONLY wms.t_kit_rule_txt
    ADD CONSTRAINT t_kit_rule_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_rule_txt
    ADD CONSTRAINT t_kit_rule_txt_id_rule_fkey FOREIGN KEY (id_rule) REFERENCES wms.t_kit_rule(id_rule) ON DELETE CASCADE;
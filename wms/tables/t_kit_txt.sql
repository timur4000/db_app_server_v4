CREATE TABLE wms.t_kit_txt (
    id_kit bigint NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.t_kit_txt
    ADD CONSTRAINT uk_ml_kit_txt UNIQUE (id_kit, id_lang);
 
CREATE INDEX index_wms_kit_rule_txt_lang ON wms.t_kit_txt USING btree (id_lang);
 
CREATE INDEX index_wms_kit_rule_txt_name ON wms.t_kit_txt USING btree (f_name);
 
CREATE INDEX index_wms_kit_rule_txt_note ON wms.t_kit_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.t_kit_txt
    ADD CONSTRAINT t_kit_txt_id_kit_fkey FOREIGN KEY (id_kit) REFERENCES wms.t_kit(id_kit) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_txt
    ADD CONSTRAINT t_kit_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
CREATE TABLE xm.t_text_prop_txt (
    id_prop bigint NOT NULL,
    id_lang integer NOT NULL,
    f_value text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL,
    f_desc text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.t_text_prop_txt
    ADD CONSTRAINT uk_multilanguage_text_properties PRIMARY KEY (id_prop, id_lang);
 
CREATE INDEX index_text_properties_id_lang ON xm.t_text_prop_txt USING btree (id_lang);
 
ALTER TABLE ONLY xm.t_text_prop_txt
    ADD CONSTRAINT t_text_prop_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_text_prop_txt
    ADD CONSTRAINT t_text_prop_txt_id_prop_fkey FOREIGN KEY (id_prop) REFERENCES xm.t_text_prop(id_prop) ON DELETE CASCADE;
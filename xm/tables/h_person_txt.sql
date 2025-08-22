CREATE TABLE xm.h_person_txt (
    id_person integer NOT NULL,
    id_lang integer NOT NULL,
    person_sn text DEFAULT ''::text NOT NULL,
    person_fn text DEFAULT ''::text NOT NULL,
    person_pn text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL,
    f_service text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.h_person_txt
    ADD CONSTRAINT uk_ml_person_name UNIQUE (id_person, id_lang);
 
CREATE INDEX index_user_firstname ON xm.h_person_txt USING btree (person_fn);
 
CREATE INDEX index_user_id_lang ON xm.h_person_txt USING btree (id_lang);
 
CREATE INDEX index_user_id_person ON xm.h_person_txt USING btree (id_person);
 
CREATE INDEX index_user_surname ON xm.h_person_txt USING btree (person_sn);
 
ALTER TABLE ONLY xm.h_person_txt
    ADD CONSTRAINT h_person_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.h_person_txt
    ADD CONSTRAINT h_person_txt_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;
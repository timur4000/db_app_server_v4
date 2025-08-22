CREATE TABLE xm.a_status_txt (
    id_object integer NOT NULL,
    id_lang integer NOT NULL,
    f_short text DEFAULT ''::text NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_status_txt
    ADD CONSTRAINT pk_a_status_txt PRIMARY KEY (id_object, id_lang);
 
ALTER TABLE ONLY xm.a_status_txt
    ADD CONSTRAINT a_status_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object);
 
ALTER TABLE ONLY xm.a_status_txt
    ADD CONSTRAINT a_status_txt_id_object_fkey FOREIGN KEY (id_object) REFERENCES xm.a_status(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
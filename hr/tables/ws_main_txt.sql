CREATE TABLE hr.ws_main_txt (
    id_work_shift integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY hr.ws_main_txt
    ADD CONSTRAINT pk_ws_main_txt PRIMARY KEY (id_work_shift, id_lang);
 
ALTER TABLE ONLY hr.ws_main_txt
    ADD CONSTRAINT ws_main_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY hr.ws_main_txt
    ADD CONSTRAINT ws_main_id_object_fkey FOREIGN KEY (id_work_shift) REFERENCES hr.ws_main(id_work_shift) ON UPDATE CASCADE ON DELETE CASCADE;
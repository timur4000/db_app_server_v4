CREATE TABLE xm.h_absence_txt (
    id_row bigint NOT NULL,
    id_lang integer NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.h_absence_txt
    ADD CONSTRAINT uk_person_absence_txt PRIMARY KEY (id_row, id_lang);
 
ALTER TABLE ONLY xm.h_absence_txt
    ADD CONSTRAINT h_absence_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.h_absence_txt
    ADD CONSTRAINT h_absence_txt_id_row_fkey FOREIGN KEY (id_row) REFERENCES xm.h_absence(id_row) ON DELETE CASCADE;
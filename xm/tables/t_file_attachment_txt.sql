CREATE TABLE xm.t_file_attachment_txt (
    id_attachment bigint NOT NULL,
    id_lang integer NOT NULL,
    f_group text DEFAULT ''::text NOT NULL,
    f_desc text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.t_file_attachment_txt
    ADD CONSTRAINT pk_t_file_attachment_txt PRIMARY KEY (id_attachment, id_lang);
 
CREATE INDEX idx_file_attachment_txt_1 ON xm.t_file_attachment_txt USING hash (id_attachment);
 
CREATE INDEX idx_file_attachment_txt_2 ON xm.t_file_attachment_txt USING hash (id_lang);
 
CREATE INDEX idx_file_attachment_txt_3 ON xm.t_file_attachment_txt USING hash (f_group);
 
CREATE INDEX idx_file_attachment_txt_4 ON xm.t_file_attachment_txt USING hash (f_desc);
 
CREATE INDEX idx_file_attachment_txt_5 ON xm.t_file_attachment_txt USING hash (f_note);
 
ALTER TABLE ONLY xm.t_file_attachment_txt
    ADD CONSTRAINT t_file_attachment_txt_id_attachment_fkey FOREIGN KEY (id_attachment) REFERENCES xm.t_file_attachment(id_attachment) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_file_attachment_txt
    ADD CONSTRAINT t_file_attachment_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object);
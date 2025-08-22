CREATE TABLE xm.r_main (
    id_rfid_tag bigint NOT NULL,
    d_first timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_last timestamp(3) without time zone DEFAULT '2001-01-01'::date NOT NULL,
    code_antenna integer DEFAULT '-1'::integer NOT NULL,
    id_user_invoker integer DEFAULT 0 NOT NULL,
    f_count1 bigint DEFAULT 0 NOT NULL,
    f_count2 bigint DEFAULT 0 NOT NULL,
    rfid_tag text NOT NULL,
    CONSTRAINT r_main_rfid_tag_check CHECK ((rfid_tag <> ''::text))
);
 
ALTER TABLE xm.r_main ALTER COLUMN id_rfid_tag ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.r_main_id_rfid_tag_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.r_main
    ADD CONSTRAINT r_main_pkey PRIMARY KEY (id_rfid_tag);
 
ALTER TABLE ONLY xm.r_main
    ADD CONSTRAINT r_main_rfid_tag_key UNIQUE (rfid_tag);
 
CREATE INDEX idx_r_main_d_first ON xm.r_main USING btree (d_first);
 
CREATE INDEX idx_r_main_d_last ON xm.r_main USING btree (d_last);
 
CREATE INDEX idx_r_main_text ON xm.r_main USING btree (rfid_tag);
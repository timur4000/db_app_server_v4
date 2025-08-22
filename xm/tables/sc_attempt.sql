CREATE TABLE xm.sc_attempt (
    id_row bigint NOT NULL,
    failure_count integer DEFAULT 0 NOT NULL,
    ban_count integer DEFAULT 0 NOT NULL,
    is_banned integer DEFAULT 0 NOT NULL,
    d_last_attempt timestamp(0) without time zone DEFAULT now() NOT NULL,
    d_remove_ban timestamp(0) without time zone DEFAULT now() NOT NULL,
    f_server text NOT NULL,
    f_client text NOT NULL
);
 
ALTER TABLE xm.sc_attempt ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.sc_attempt_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.sc_attempt
    ADD CONSTRAINT sc_attempt_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY xm.sc_attempt
    ADD CONSTRAINT uk_attempt UNIQUE (f_server, f_client);
 
CREATE INDEX index_security_attempt_client ON xm.sc_attempt USING btree (f_client);
 
CREATE INDEX index_security_attempt_server ON xm.sc_attempt USING btree (f_server);
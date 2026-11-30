-- Run once as the migration owner. Bootstrap API and worker logins separately
-- and grant each only its matching runtime group.
BEGIN;

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;
CREATE ROLE clicks_api_runtime NOLOGIN NOBYPASSRLS;
CREATE ROLE clicks_worker_runtime NOLOGIN NOBYPASSRLS;
CREATE SCHEMA clicks;
REVOKE ALL ON SCHEMA clicks FROM PUBLIC;
GRANT USAGE ON SCHEMA clicks TO clicks_api_runtime, clicks_worker_runtime;

CREATE TABLE clicks.model_versions (
    id text PRIMARY KEY,
    manifest jsonb NOT NULL,
    dimensions integer NOT NULL CHECK (dimensions = 512),
    inserted_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE clicks.owner_index_state (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    model_id text NOT NULL REFERENCES clicks.model_versions (id),
    visibility_revision bigint NOT NULL DEFAULT 0 CHECK (visibility_revision >= 0),
    PRIMARY KEY (tenant_id, user_id)
);

CREATE TABLE clicks.sources (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    id uuid NOT NULL,
    active boolean NOT NULL DEFAULT true,
    PRIMARY KEY (tenant_id, user_id, id),
    FOREIGN KEY (tenant_id, user_id) REFERENCES clicks.owner_index_state (tenant_id, user_id)
);

CREATE TABLE clicks.images (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    id uuid NOT NULL,
    sha256 bytea NOT NULL CHECK (octet_length(sha256) = 32),
    PRIMARY KEY (tenant_id, user_id, id),
    UNIQUE (tenant_id, user_id, sha256),
    FOREIGN KEY (tenant_id, user_id) REFERENCES clicks.owner_index_state (tenant_id, user_id)
);

CREATE TABLE clicks.image_locations (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    source_id uuid NOT NULL,
    external_asset_id text NOT NULL,
    image_id uuid NOT NULL,
    active boolean NOT NULL DEFAULT true,
    PRIMARY KEY (tenant_id, user_id, source_id, external_asset_id),
    FOREIGN KEY (tenant_id, user_id, source_id) REFERENCES clicks.sources (tenant_id, user_id, id),
    FOREIGN KEY (tenant_id, user_id, image_id) REFERENCES clicks.images (tenant_id, user_id, id)
);

CREATE INDEX clicks_active_location_image ON clicks.image_locations (tenant_id, user_id, image_id, source_id)
WHERE active;

CREATE TABLE clicks.image_embeddings (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    image_id uuid NOT NULL,
    model_id text NOT NULL REFERENCES clicks.model_versions (id),
    embedding public.vector(512) NOT NULL,
    PRIMARY KEY (tenant_id, user_id, image_id, model_id),
    FOREIGN KEY (tenant_id, user_id, image_id) REFERENCES clicks.images (tenant_id, user_id, id),
    CHECK (abs(public.vector_norm(embedding) - 1.0) <= 0.001)
);

DO $$
DECLARE
    relation text;
BEGIN
    FOREACH relation IN ARRAY ARRAY['owner_index_state', 'sources', 'images', 'image_locations', 'image_embeddings']
    LOOP
        EXECUTE format('ALTER TABLE clicks.%I ENABLE ROW LEVEL SECURITY', relation);
        EXECUTE format('ALTER TABLE clicks.%I FORCE ROW LEVEL SECURITY', relation);
        EXECUTE format(
            'CREATE POLICY owner_scope ON clicks.%I USING (
                tenant_id = NULLIF(current_setting(''clicks.tenant_id'', true), '''')::uuid
                AND user_id = NULLIF(current_setting(''clicks.user_id'', true), '''')::uuid
            )', relation
        );
    END LOOP;
END $$;

GRANT SELECT ON ALL TABLES IN SCHEMA clicks TO clicks_api_runtime, clicks_worker_runtime;
GRANT INSERT ON clicks.images, clicks.image_locations, clicks.image_embeddings TO clicks_worker_runtime;
GRANT UPDATE ON clicks.image_locations, clicks.image_embeddings TO clicks_worker_runtime;
GRANT UPDATE (visibility_revision) ON clicks.owner_index_state TO clicks_worker_runtime;

COMMIT;

BEGIN;
CREATE TABLE IF NOT EXISTS videos (
 id text PRIMARY KEY, original_filename text NOT NULL, stored_path text NOT NULL,
 size_bytes bigint NOT NULL, content_sha256 text, thumbnail_path text,
 uploaded_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS processing_jobs (
 id text PRIMARY KEY, video_id text NOT NULL REFERENCES videos(id),
 status varchar(20) NOT NULL CHECK (status IN ('pending','running','completed','failed')),
 queued_at timestamptz NOT NULL DEFAULT now(), started_at timestamptz,
 finished_at timestamptz, duration_ms bigint, error_message text
);
CREATE TABLE IF NOT EXISTS analysis_results (
 job_id text PRIMARY KEY REFERENCES processing_jobs(id), people_count integer NOT NULL,
 total_actions integer NOT NULL, analysis_json jsonb NOT NULL
);
CREATE TABLE IF NOT EXISTS resource_samples (
 id bigserial PRIMARY KEY, job_id text NOT NULL REFERENCES processing_jobs(id),
 sampled_at timestamptz NOT NULL DEFAULT now(), system_cpu_percent double precision,
 system_ram_percent double precision, system_ram_used_mb double precision,
 process_working_set_mb double precision, disk_percent double precision, disk_used_gb double precision
);
CREATE TABLE IF NOT EXISTS video_resource_samples (
 id bigserial PRIMARY KEY, job_id text NOT NULL REFERENCES processing_jobs(id),
 sampled_at timestamptz NOT NULL DEFAULT now(), backend_cpu_percent double precision,
 backend_ram_percent double precision, backend_ram_mb double precision,
 process_io_read_mb double precision, process_io_write_mb double precision,
 video_thread_cpu_percent double precision, video_ram_delta_mb double precision
);
CREATE INDEX IF NOT EXISTS idx_resources_time ON resource_samples(sampled_at);
CREATE INDEX IF NOT EXISTS idx_resources_job ON resource_samples(job_id, sampled_at);
CREATE INDEX IF NOT EXISTS idx_video_resources_job ON video_resource_samples(job_id, sampled_at);
COMMIT;

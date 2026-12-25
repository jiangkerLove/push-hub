-- One-time: align _sqlx_migrations checksum with current 20250301000000_initial_schema.sql
-- (repository state; if 20250301000000_initial_schema.sql ever changes, recompute SHA-384 with openssl dgst).
--
-- Safe to run multiple times: only updates when checksum differs.

UPDATE _sqlx_migrations
SET checksum = decode(
    '2b6060f33b84be66e7d5967e46ccf3398efcdf60e05d74e0535cdb55798c132f4a5537b96c02f5c2dc70b17747c618be',
    'hex'
)
WHERE version = 20250301000000
  AND encode(checksum, 'hex') IS DISTINCT FROM
      '2b6060f33b84be66e7d5967e46ccf3398efcdf60e05d74e0535cdb55798c132f4a5537b96c02f5c2dc70b17747c618be';
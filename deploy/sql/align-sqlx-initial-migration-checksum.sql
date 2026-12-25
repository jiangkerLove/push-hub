-- One-time: align _sqlx_migrations checksum with current 20250301000000_initial_schema.sql
-- (repository state; if 20250301000000_initial_schema.sql ever changes, recompute SHA-384 with openssl dgst).
--
-- Safe to run multiple times: only updates when checksum differs.

UPDATE _sqlx_migrations
SET checksum = decode(
    '8427dd5eddfce1e13e730126489379ceb8e32ac8c86375344ae2e43eac1de388bdcc81dcd5eef323ad2d475cddcdd54e',
    'hex'
)
WHERE version = 20250301000000
  AND encode(checksum, 'hex') IS DISTINCT FROM
      '8427dd5eddfce1e13e730126489379ceb8e32ac8c86375344ae2e43eac1de388bdcc81dcd5eef323ad2d475cddcdd54e';
# Database Inspection

The RDS instance is reachable only from inside the VPC. To run queries against it, create the bastion defined in `terraform/production/bastion.tf` and use `psql` from a Session Manager shell on it. The IAM policy allows only the `SSM-SessionManagerRunShell` document, so port forwarding to a local client is not available.

## Bastion

```bash
mise run terraform:apply production -var=create_bastion=true
```

The instance ID, RDS host and master secret ARN are the `bastion_instance_id`, `rds_host` and `rds_secret_arn` outputs. Starting a session needs the Session Manager plugin for the AWS CLI:

```bash
env -u AWS_ENDPOINT_URL AWS_PROFILE=terraform aws ssm start-session --target <bastion_instance_id>
```

On the bastion, install the client and read the master credentials; the instance role may read only this secret:

```bash
sudo dnf install -y postgresql18
aws secretsmanager get-secret-value --region ap-northeast-1 --secret-id <rds_secret_arn> \
  --query SecretString --output text
psql "host=<rds_host> user=<username> dbname=pasta_atlas sslmode=require"
```

Destroy the bastion afterwards by applying without `-var=create_bastion=true`.

## Storage usage

The storage used by the instance (allocated storage minus `FreeStorageSpace`) includes WAL, logs and files of the OS, not only relations. The default parameter group sets `wal_keep_size` to 2GB, and RDS writes to the database every few minutes, so the WAL grows to about 2GB even when the data barely changes. Compare the usage with the size of the databases and the WAL first:

```sql
SELECT datname, pg_size_pretty(pg_database_size(datname))
FROM pg_database ORDER BY pg_database_size(datname) DESC;

SELECT pg_size_pretty(sum(size)) FROM pg_ls_waldir();
```

WAL that keeps growing past that is usually held by a replication slot; the instance has none unless one has been created:

```sql
SELECT slot_name, active, pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)) AS retained
FROM pg_replication_slots;
```

Size of each table, split into the heap, its indexes and the rest (TOAST and the free space and visibility maps):

```sql
SELECT c.relname,
       pg_size_pretty(pg_total_relation_size(c.oid)) AS total,
       pg_size_pretty(pg_relation_size(c.oid)) AS heap,
       pg_size_pretty(pg_indexes_size(c.oid)) AS indexes,
       pg_size_pretty(pg_total_relation_size(c.oid) - pg_relation_size(c.oid) - pg_indexes_size(c.oid)) AS other
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname = 'public'
ORDER BY pg_total_relation_size(c.oid) DESC;
```

A table larger than its row count suggests may hold dead tuples that autovacuum has not reclaimed:

```sql
SELECT relname, n_live_tup, n_dead_tup, last_autovacuum
FROM pg_stat_user_tables ORDER BY n_dead_tup DESC;
```

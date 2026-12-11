Read and write to primary:
psql -h <primary_endpoint> -p 5432 -U dbadmin -d shopdb

Read only from replica:
psql -h <replica_endpoint> -p 5432 -U dbadmin -d shopdb

Check:
CREATE TABLE / INSERT for primary_endpoint
SELECT from primary_endpoint, replica_endpoint
Try INSERT for replica_endpoint


Check is server in recovery state?
SELECT pg_is_in_recovery()


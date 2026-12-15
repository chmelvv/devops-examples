terraform init, plan, apply

If creating the read replica fails with `InvalidDBInstanceState`, AWS rejected
the request because the primary was not `available` at that moment. This is
before Terraform's replica-create timeout applies. Wait for the primary, then
retry:

```powershell
aws rds wait db-instance-available --region eu-north-1 --db-instance-identifier student-demo-db
terraform plan
terraform apply
```

After apply completes, wait for the replica:

```powershell
aws rds wait db-instance-available --region eu-north-1 --db-instance-identifier student-demo-db-replica
```

Get cert to connect to db:

Go to Aurora and RDS > Databases >student-demo-db
    curl -o global-bundle.pem https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem
    psql "host=student-demo-db.cpswekqecr3u.eu-north-1.rds.amazonaws.com port=5432 dbname=shopdb user=dbadmin sslmode=verify-full sslrootcert=./global-bundle.pem"

    In PgAdmin:
    sslmode: verify-full
    sslrootcert: <path tp cert on disk>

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

psql:
• \dt — Lists all tables in the default public schema.
• \dt *.* — Lists all tables across all schemas (including system schemas).
• \dt+ — Lists tables along with their sizes and descriptions.

# Archive Azure Database Tables using Fabric Notebook 

Operational Databases (OLTP) like Azure database for PostgreSQL, Azure SQL Database, etc. are used for transactional purposes. These databases help run applications and businesses. One of the major non-functional elements of OLTP databases is to maintain predictable and low response time (in the range of milliseconds to single digit seconds) or low query latency. As end users use applications that are backed by OLTP relational databases, the response time provided by these databases should be acceptable to end users and in-turn to businesses. 

Because of this responsibility, OLTP databases should be well structured and well maintained.

**This script can be used to archive any table of any size for the following database engines:**
- Azure Database for PostgreSQL
- Azure SQL Database
- Azure SQLMI
- SQL Server on Azure VM
- PostgreSQL on Azure VM

## Architecture Overview
Following paragraphs show example using a sample database with schema as shown below:

<img width="1688" height="644" alt="image" src="https://github.com/user-attachments/assets/a3b660b0-ef15-478e-8616-d6ef4432137e" />

“orders” and “invoices” can grow very large as these tables handle most transactions for retail system. We want to make sure that both “orders” and “invoices” tables are archived frequently to keep the size within acceptable performance limits.

To optimally archive non-partitioned tables, parallel processing is the best approach for large amount of data in short time. Note that parallel processing will consume database server resources as it will create multiple connections (depending on degree of parallelism) and extract data using those connections. So, it is recommended to perform archival process during lean or off business hours.

Reading data from JDBC sources in parallel needs specific configuration for Spark DataFrame reader. Following parameters should be given importance before executing Spark job to archive a table:
- partitionColumn – This is the column based on which partitioning strategy is defined. As best practice, this should always be a date type column with range indexes.
- lowerBound – Actual minimum value of partition column. This value should match oldest archival record. For example, if table contains records for the year 2026 and requirement is to archive records that are older than June 2026 and newer than Jan 2026 then this value should be “2026-01-01”.
- upperBound – Actual maximum value of partition column, which should match the newest archival record. Taking the same example above, this value should be “2026-06-30”.
- numPartitions – Maximum number of partitions and parallel tasks that you want Spark to create. Total no. of archival records is approximately evenly distributed across the tasks or spark partitions. This value would also dictate the maximum no. of parallel connections to source database. Note this is the maximum value that can be configured, Spark on Fabric will decide optimal no. of partitions using dynamic partitioning.

Following code snippet shows an example of Spark DataFrame reader on Fabric that uses order_date as the partition column.
```
df_src_tbl = spark.read.format('jdbc')\
                            .option('url', url)\
                            .option("driver", driver)\
                            .option('user', db_user)\
                            .option('password', db_pwd)\
                            .option('dbtable', '<sql-query>')\
                            .option('partitionColumn', 'order_date')\
                            .option('lowerBound', '2026-01-01')\
                            .option('upperBound' '2026-06-30',)\
                            .option('numPartitions',10)\
                            .load()
```

Total no. records in orders table between order_date of “2026-01-01” and “2026-06-30” may be evenly distributed across 10 partitions. Following picture depicts how the above code might work with no. of connections and tasks. Values for each partition are representation purpose only.

Configuration file can contain one or more tables. Fabric pipeline will read each table information and execute archival script for individual tables. 

Once script execution is complete, archival records should be deleted from tables and table statistics should be refreshed using following commands.
```
PostgreSQL -  ANALYZE <table-name>;
SQL Server – UPDATE STATISTICS <table-name>;
```

<img width="1727" height="554" alt="image" src="https://github.com/user-attachments/assets/35e9d21b-1d11-40f3-8b4f-a00699b90b2f" />


## Execution Steps
Download all artifacts from this repo and perform following steps in order.
Following steps should be performed in chronological order:
1. Deploy Azure Database for PostgreSQL and Azure SQL database.
2. Create databases and tables for both PostgreSQL and SQL Server using the SQL scripts in repo.
3. Install PostgreSQL “psql” client and “bcp” client for SQL Server on your laptop.
4. Load PostgreSQL tables using COPY command and SQL Server tables using SSMS Import Flat File Wizard.
5. Create indexes mentioned in SQL scripts.
6. Run ANALYZE and STATISTICS commands for PostgreSQL and SQL Server respectively.
7. Create a new Workspace and Lakehouse inside of the Workspace.
8. Import PySpark script downloaded from repository to a Fabric Notebook. Attach the Lakehouse to Notebook using “Add data items”.
   <img width="1701" height="883" alt="image" src="https://github.com/user-attachments/assets/70a5ac0f-6344-464f-ad17-df0ae4b0d2d2" />

9. Modify the configuration files needed for archive (“postgresql_archive_config.json” or “mssql_archive_config.json”).
10. Create a Fabric pipeline using the following steps:
     - Go to Fabric console.
     - Create a new Workspace and Lakehouse inside of the Workspace.
     - Use “New Item” to create a Pipeline. Name the pipeline.
     - Inside of pipeline add a “Lookup” activity.
       <img width="1405" height="736" alt="image" src="https://github.com/user-attachments/assets/03cb8839-ceaf-414d-add1-833b6def8d1e" />
       
     - Go to “Settings” tab and select “Browse all” in “Connection”. Type “lakehouse” in search tab and select the newly created Lakehouse.
       <img width="1030" height="957" alt="image" src="https://github.com/user-attachments/assets/faf0641d-a085-42d8-bfa4-0ed1299332d9" />
       
     - In “Root folder” select “Files” and “Browse” the configuration file that was uploaded in step 9.
     - Add a new “ForEach” activity and connect it with Lookup activity as shown below.
       <img width="1398" height="806" alt="image" src="https://github.com/user-attachments/assets/cdb5b835-6928-44b1-96b0-4ca5e4bba5b6" />

     - In “Items” of “Settings” select “Add dynamic content”. Select LookUp activity name and add “.value” at the end.
       <img width="885" height="939" alt="image" src="https://github.com/user-attachments/assets/31a9b4d2-d890-4cc2-8398-a5faf1a12a57" />

     - Inside of ForEach add a Notebook activity. Add the Notebook created in step 8.
     - Expand "Base parameters" and add all the following parameters with "string" data type.
       <img width="768" height="605" alt="image" src="https://github.com/user-attachments/assets/62a7bc5b-cb1c-4484-8de1-446de0b05fd7" />

     - For values, select "Add dynamic content", select name of ForEach activity and add ".<var_name>" as shown below. e.g. for db_name variable append ".db_name".
       <img width="894" height="957" alt="image" src="https://github.com/user-attachments/assets/507ee294-1463-487e-a8ac-6686c3cb93dc" />

11.	Execute Fabric pipeline. Output files will be stored in Lakehouse with the following format - 

**Important Note**: Database username and password should never be sent via configuration file. ALWAYS use Service Principal for authentication and authorization purpose.

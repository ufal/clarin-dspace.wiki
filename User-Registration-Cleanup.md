## Clarin License Schema Issues

The following Entity Class Diagram is related to Clarin licenses:
https://github.com/ufal/clarin-dspace/wiki/Clarin-Licenses#entity-class-diagram

Particularly the issues are related to these tables
- eperson
- user_registration
- license_definition
- license_resource_user_allowance
- user_metadata

There are multiple (duplicity) issues related to historical, not ideal relationships between tables

1. There is an **optional-one to many** relationship between **eperson** and **user_registration** (tables are related with eperson_id).
   The **user_registration eperson_id can be null**, and this record is likely intended **for anonymous user**.
2. **eperson.email** and **user_registration.email** should fit but they don't always fit, 
moreover eperson.email and user_registration.email fields can contain multiple emails separated by semicolon.
3. There is an **one to many** relationship between **license_resource_user_allowance** and **user_metadata**. Both of these tables have 
   **many to one** relationship to **user_registration** table (tables are related with user_registration_id)

## Ideal Schema Structure

1. **Get rid of user_registration** table. The **license_definition**, **license_resource_user_allowance** can refer to eperson table with entity_id foreign key, rather than to user_registration(with user_registration_id). For the anonymous user the license_resource_user_allowance.entity_id can be null;

2. **Get rid of redundant user_metadata.user_registration_id** field.
   Every record from user_metadata is related to a license_resource_user allowance, that will have the eperson_id field. 

## User Registration Schema Redesign (with AI help):

https://github.com/ufal/clarin-dspace/blob/user-registration-redesign/USER-REGISTRATION-SCHEMA-REDESIGN.md

## Preparatory Cleanup

Before, ever we start to implement the User Registration Schema Redesign we need prepare the 
- user_registration
- license_resource_user_allowance
- user_metadata

tables to cleanup disconnected(unused) records, fix duplicities and in-consistences.

### 1. Disconnected(unused) records in **user_registration**

After migration, or may be some other workflow?, the **user_registration** table may contain disconnected records:
- record is not related to any user (from eperson table)
- record is not used by neither of referencing tables (license_resource_user_allowance, license_definition, user_metadata)

Check:
```
SELECT count(*) FROM user_registration ur
WHERE NOT EXISTS (SELECT 1 FROM eperson e WHERE e.uuid = ur.eperson_id)
  AND NOT EXISTS (SELECT 1 FROM user_metadata um WHERE um.user_registration_id = ur.user_registration_id)
  AND NOT EXISTS (SELECT 1 FROM license_resource_user_allowance a WHERE a.user_registration_id = ur.user_registration_id)
  AND NOT EXISTS (SELECT 1 FROM license_definition ld WHERE ld.user_registration_id = ur.user_registration_id);
```
Fix:
```
DELETE FROM user_registration ur
WHERE NOT EXISTS (SELECT 1 FROM eperson e WHERE e.uuid = ur.eperson_id)
  AND NOT EXISTS (SELECT 1 FROM user_metadata um WHERE um.user_registration_id = ur.user_registration_id)
  AND NOT EXISTS (SELECT 1 FROM license_resource_user_allowance a WHERE a.user_registration_id = ur.user_registration_id)
  AND NOT EXISTS (SELECT 1 FROM license_definition ld WHERE ld.user_registration_id = ur.user_registration_id);
```

### 2. Duplicated emails in eperson table (safe fix).

There are multiple eparson records wit uplicated emails, like:

`email`:
`'katerina.vytiskova@email.cz;katerina.vytiskova@email.cz'`

Check:
```
SELECT
  e.uuid,
  e.email AS current_email,
  split_part(e.email, ';', 1) AS cleaned_email
FROM eperson e
WHERE e.email LIKE '%;%'
  AND cardinality(array(SELECT DISTINCT unnest(string_to_array(e.email, ';')))) = 1
  AND NOT EXISTS (
    SELECT 1 FROM eperson o
    WHERE o.uuid <> e.uuid
      AND split_part(e.email, ';', 1) = ANY (string_to_array(o.email, ';'))
  );
```
Note: we need to check, whether the email is not part of the other eperson email.

Fix:
```
BEGIN;

UPDATE eperson e
SET email = split_part(e.email, ';', 1)
WHERE e.email LIKE '%;%'
  AND cardinality(array(SELECT DISTINCT unnest(string_to_array(e.email, ';')))) = 1
  AND NOT EXISTS (
    SELECT 1 FROM eperson o
    WHERE o.uuid <> e.uuid
      AND split_part(e.email, ';', 1) = ANY (string_to_array(o.email, ';'))
  );

-- verify — remaining rows are conflicts needing manual review, not newly-broken ones
SELECT uuid, email, netid FROM eperson WHERE email LIKE '%;%';

-- COMMIT;
-- ROLLBACK;
```

### 3. Duplicities in user_registration table.

There is a redundant user_registration_id field available in **user_metadata** table(the value can be obtained from related license_resource_user_allowance.user_registration_id field).

Before we remove the field(in Database and in Java model) we need to ensure that the related records, in both tables, refer to the same user_registration_value).

Check:
```
SELECT count(*) FROM user_metadata um
JOIN license_resource_user_allowance a USING (transaction_id)
WHERE um.user_registration_id IS DISTINCT FROM a.user_registration_id;
```
Result:
```
 transaction_id | user_metadata_id | user_registration_id |     metadata_key      |                metadata_value                | user_registration_id | mapping_id |       created_on        |              token
----------------+------------------+----------------------+-----------------------+----------------------------------------------+----------------------+------------+-------------------------+----------------------------------
            279 |              106 |                 1812 | ADDRESS               | Malostranska                                 |                 1559 |       1993 | 2015-10-14 17:29:49.849 | 0495d9df80292e8a7f27b2877df7a9e5
            287 |              118 |                 1920 | NAME                  | Amir Kamran                                  |                  489 |       1994 | 2015-10-14 17:29:49.849 | 9f9b73714fcd3a3dc0fa2df483af0e7a
...
(1124 rows)
```
Then for the particular transaction, from the list, I made the following selects:
```
dspace=# select * from user_metadata where transaction_id = 279;
 user_metadata_id | user_registration_id | metadata_key |      metadata_value      | transaction_id
------------------+----------------------+--------------+--------------------------+----------------
              106 |                 1812 | ADDRESS      | Malostranska             |            279
              107 |                 1559 | EXTRA_EMAIL  | misutka@ufal.mff.cuni.cz |            279
              108 |                 1559 | IP           | 95.103.136.92            |            279
              109 |                 1559 | NAME         | Jozef Misutka Tester     |            279
              110 |                 1559 | COUNTRY      | Yucatan                  |            279
(5 rows)

dspace=# select * from license_resource_user_allowance where transaction_id = 279;
 transaction_id | user_registration_id | mapping_id |       created_on        |              token
----------------+----------------------+------------+-------------------------+----------------------------------
            279 |                 1559 |       1993 | 2015-10-14 17:29:49.849 | 0495d9df80292e8a7f27b2877df7a9e5
(1 row)

dspace=# select * from user_registration where user_registration_id IN (1812, 1559);
 user_registration_id |              eperson_id              |          email           |     organization      | confirmation
----------------------+--------------------------------------+--------------------------+-----------------------+--------------
                 1559 | 3d47e27e-d8de-43f8-b084-5b4d506c0c4e | misutka@ufal.mff.cuni.cz | Unknown               | t
                 1812 | 3d47e27e-d8de-43f8-b084-5b4d506c0c4e | misutka@ufal.mff.cuni.cz | https://idp.clarin.eu | t
(2 rows)
```

We likely don't need to do anything with this (when we get rid of user_registration). 
Simply, license_recource_user_allowance will be related to eperson(with entity_id) and user_metadata will be related to license_recource_user_allowance(with transaction_id) with no relationship with eperson.

This is a select request, to verify if all transaction related rows (user_metadata and license_resource_user_allowance) refer (via user_metadata) to the same entity_id:
```
SELECT
  count(*) AS total_mismatched_rows,
  count(*) FILTER (WHERE ur_um.eperson_id IS NOT DISTINCT FROM ur_a.eperson_id) AS same_eperson,
  count(*) FILTER (WHERE ur_um.eperson_id IS DISTINCT FROM ur_a.eperson_id) AS different_eperson
FROM user_metadata um
JOIN license_resource_user_allowance a USING (transaction_id)
LEFT JOIN user_registration ur_um ON ur_um.user_registration_id = um.user_registration_id
LEFT JOIN user_registration ur_a ON ur_a.user_registration_id = a.user_registration_id
WHERE um.user_registration_id IS DISTINCT FROM a.user_registration_id;
```
Result:
```
 total_mismatched_rows | same_eperson | different_eperson
-----------------------+--------------+-------------------
                  1124 |         1124 |                 0
```

If all "mismatched" rows refer to the same person, we can 
follow the mechanism written in document above.

With regards to database schema changes, the following should be made:
- move organization field data from user_registration table to eperson organization metadata value
- add license_resource_user_allowance.entity_id field and populate the field with related user_registration.entity_id
- drop license_resource_user_allowance.user_registration_id field
- drop user_metadata.user_registration_id field (user_metadata will be only related to license_resource_user_allowance table) 
- do the same with license_definition
  - add license_definition.entity_id field and populate the field with related user_registration.entity_id
  - drop license_definition.user_registration_id field
- finally drop the user_registration table
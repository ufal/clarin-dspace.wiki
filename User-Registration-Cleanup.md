## Disconnected records in **user_registration**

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

## USER_METADATA.transaction_id is nullable

Check:
`SELECT count(*) FROM user_metadata WHERE transaction_id IS NULL;`

Fix:
`ALTER TABLE user_metadata ALTER COLUMN transaction_id SET NOT NULL;`

## Related records in license_resource_user_allowance and user_metadata are bound to different user_registration records

There is a redundant user_registration_id field available in user_metadata table (this is other issue).
(the value can be obtained from related license_resource_user_allowance.user_registration_id field.

Before we remove the field (in Database and in Java model) we need to ensure that the related records, in both tables, refer to the same user_registration_value).

Check:
SELECT count(*) FROM user_metadata um
JOIN license_resource_user_allowance a USING (transaction_id)
WHERE um.user_registration_id IS DISTINCT FROM a.user_registration_id;
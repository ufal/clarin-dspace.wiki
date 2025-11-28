
1. Configure S3 in the `assetstore.cfg`
2. `assetstore.s3.bucketName` that bucket must be already created in the S3
3. Configure client to the CESNET (https:du.cesnet.cz/cs/navody/object_storage/cesnet_s3/start) I used WinSCP.

### If using WinSCP
- Official CESNET tutorial is not complete (https://du.cesnet.cz/cs/navody/object_storage/cesnet_s3/winscp/start) because you must define `bucket`. You can define it following this tutorial: https://infra.engineer/aws/18-connecting-to-an-s3-bucket-using-winscp


# Known issues

* CORS - https://github.com/dataquest-dev/DSpace/issues/884

# Info

* https://du.cesnet.cz/en/navody/object_storage/awscli/start?s[]=s3

## Links
* https://einfra.cesnet.cz/fed/registrar/?vo=VO_cuni_nrp&locale=cs
* https://perun.einfra.cesnet.cz/organizations/4016/resources/13759?idpFilter=fed
* https://du.cesnet.cz/cs/navody/object_storage/awscli/start

## New bucket

* https://access.du.cesnet.cz/#/
  ```
   Datacenter: cl4-s3
   User: XXX
   Endpoint: https://s3.cl4.du.cesnet.cz 
  ```

# CLI

`.aws/credentials`
```
[ceph]
aws_access_key_id=YYY
aws_secret_access_key=XXX
```
then 
```bash
aws --profile ceph --endpoint-url https://s3.cl4.du.cesnet.cz s3api list-buckets
```

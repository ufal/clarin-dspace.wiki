
1. Configure S3 in the `assetstore.cfg`
2. `assetstore.s3.bucketName` that bucket must be already created in the S3
3. Configure client to the CESNET (https:du.cesnet.cz/cs/navody/object_storage/cesnet_s3/start) I used WinSCP.

### If using WinSCP
- Official CESNET tutorial is not completed (https://du.cesnet.cz/cs/navody/object_storage/cesnet_s3/winscp/start) because you must define `bucket`. You can define it following this tutorial: https://infra.engineer/aws/18-connecting-to-an-s3-bucket-using-winscp
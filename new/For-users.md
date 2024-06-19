This part of wiki is for users of dspace

# Uploading  files which are bigger than maximum upload size.
- If you want to upload file bigger than maximum upload size you must type the file URL to the following input field: 

![image](https://user-images.githubusercontent.com/88670521/182344831-1f2bb603-0a59-4133-a508-4f9b197be05b.png)

- Only admin can see this field. NOTE: **absolute path** to the file must be used
- After typing the file URL and clicking on the **Save** button there are 3 possibilities:
1. Loading bar near the `Save` button: 

![image](https://user-images.githubusercontent.com/90026355/178495316-33195c68-16f9-4b51-bfbc-35307d4dbc0d.png)

That means that the file is uploading and everything is fine.

2. Error notification: 

![image](https://user-images.githubusercontent.com/90026355/178491802-8e00bce0-0b34-43d1-ba0a-cf7dabbaac80.png)

It's probable that the local metadata field is not updated in the database, you should run `dspace database migrate force` in the _[dspace]/bin_. 
See more: [dspace database migrate force](Developing-backend#Metadata)

3. Warning and Successful notifications: 

![image](https://user-images.githubusercontent.com/90026355/178495640-d2bb364a-145c-43a3-92a2-9430667aa7ad.png)

It means wrong path path was specified and the **file is not updating**!

- After uploading you should see the file in the Uploaded files.

**Important:**
 
- Do not forget to change upload limit size and timeouts in Nginx (currently the suggest config is https://github.com/ufal/dockerized-nginx-with-shibboleth/blob/19d78a35c841216cd8c33ac9c37103df2c863fbe/nginx/conf/templates/default.conf.template#L74-L83 but check the lastest version)
- Tomcat which is running on Docker could have limited size and therefore attempts to upload big file to _/temp_ directory would fail. In this case,
increase size or create new volume.
- If you want to test this functionality, you can:
```
# inside the dspace container
cd /usr/local/tomcat/temp
fallocate -l 5G big_file.bin
# add the file via gui
```

# The Item Tombstones
**NOTE**: The admin do not see the tombstone just the Item with the withdrawal message.
The Item could have 2 tombstones:
1. If the Item is replaced the User/Anonym see: 
![image](https://user-images.githubusercontent.com/90026355/186650193-46829fa2-75c7-47dc-b7a9-f17b3dc31c7e.png)
2. If the Item is withdrawn without/with the reason the User/Anonym see: 
![image](https://user-images.githubusercontent.com/90026355/186650326-4653ad5b-e728-4819-95bf-69d24dd9e625.png)

### How to add the specific tombstone to the Item.
1. Withdraw the Item

2.1. Replaced tombston: 
- Add the new destination to the Items metadata: `dc.relation.isreplacedby` and `dc.description.provenance`

2.2. Withdrawn tombstone:
- Add the reason to the Items metadata: `local.withdrawn.reason`

# Manage Handle table

Clarin Dspace use two types of handles: internal handle (url is null) and external handle. You can see them in `Manage handles` section, which consists from two parts: `Handle list`, which offers you the basic manipulation functions `Create external handle`, `Edit handle` and `Delete handle` and from `Global Actions` for changing global prefix. 

## Handle List

There you can see about each handle:
- `handle` - persisted identifications
- `Internal` - Yes/No
- `URL` - url address referencing to handle
- `Resource type` - type of handle dspace object
- `Resource id` - dspace object id

![image](https://user-images.githubusercontent.com/107862249/194264724-3f127ed6-8667-4aaa-8c4a-87d17d625acc.png)

_Manage handles_

### 1 Create
### 1.1 Create internal handle
Internal handle is created automatically, when you create new dspace object (item, collection...). You can see this created handle in the object metadata `dc.identifier.uri` or in `Manage handles` section. In internal handle, there is `Internal` set to `Yes` and assigned `Resource type`. `Url` address isn't specified in this type of handle.

![image](https://user-images.githubusercontent.com/107862249/194268563-0930a9a8-a7f0-4c38-8088-579ec01a73e5.png)

_Metadata dc.identifier.uri of item consists from handle_


![image](https://user-images.githubusercontent.com/107862249/194267627-0f5cba9a-fe6f-4055-9783-cea6f9270d93.png)

_Internal handle_

### 1.2 Create external handle
In `Manage handle`, there is the button for creating external handle: `New external handle`. When you click on it, you will see new form consists from two parts: `Handle` and `Url`. Each of them is a required field. To create new external handle, you have to click on button `Submit`. 
You see this created external handle in list of handles. This handle has field `Internal` set to `No` and enter `URL`. The `Resource type` and `Resource id` isn't specified in this type of handle.

![image](https://user-images.githubusercontent.com/107862249/194267847-fdeafb88-e676-4de3-bec8-6fbd5c4bc57c.png)

_The button for creating external handle_


![image](https://user-images.githubusercontent.com/107862249/194267749-893e21a9-c997-4a31-95ae-7efc8bbd41bf.png)

_Form for creating external handle_


![image](https://user-images.githubusercontent.com/107862249/194267692-7e18e6c1-d017-4405-9b44-584805464071.png)

_External handle_

### 2 Edit
To edit the handle is necessary to mark this handle and push the button `Edit handle`. You will be redirect to page, where you can edit it.

![image](https://user-images.githubusercontent.com/107862249/194295816-071d2ad1-eff4-440f-a104-0680b9c28058.png)

_The button for editing handle_
 
### 2.1 Edit internal handle
You can see `handle`, `Resource type` and `Resource id` of modified handle. You can edit only handle. Other fields are read-only. There is the option that allow you to archive handle: `Archive handle?`. When you mark it, it creates new external handle with old handle and url. This url redirects you to edited handle. Old uri of that changed handle after archive which dspace object is Item, you can see in handle metadata `dc.identifier.other` too.

![image](https://user-images.githubusercontent.com/107862249/194294101-5c82b986-47ee-4147-bd84-174aa74fc2b0.png)

_For for editing the internal handle_


![image](https://user-images.githubusercontent.com/107862249/194294269-51bab40a-2308-49af-88ed-f44571e6ef5b.png)

_Edited handle and new handle created by archiving_


![image](https://user-images.githubusercontent.com/107862249/194323871-2eb935a5-6ea2-4bae-9eaf-1c0c81a46b7b.png)

_Metadata `dc.idetifier.other` in item_

### 2.2 Edit external handle
You can see `Handle` and `URL` of modified handle. There is option to archive handle too. When you mark it, a new external handle will be created with old handle and url, which redirect you to set handle.

![image](https://user-images.githubusercontent.com/107862249/194295017-844558da-810b-4c10-a9de-f6497f88ed90.png)

_Form for editing the external handle_


![image](https://user-images.githubusercontent.com/107862249/194295228-d3152b69-aec3-4abc-b195-c8ac07d47306.png)

_Edited handle and new handle created by archiving_

### 3 Delete
For deleting handle you have to mark this handle and push button `Delete`. When you do this operation, you have to be very carefull! You delete handle only from handle table. There will be still dspace object, whose `uri` will consist from this handle .But the redirection to this uri will not work.

![image](https://user-images.githubusercontent.com/107862249/194295850-7a54c48f-af46-46e9-956e-e3d92e57026a.png)

_The button for deleting handle_


![image](https://user-images.githubusercontent.com/107862249/194303223-be0cd9a2-fd04-4ba2-8760-f6e9535f5604.png)

_The redirection on the uri consists of from deleted handle_


## Global Actions

You can change global prefix by clicking on button `Change handle prefix`. You will see form consists from `Old prefix` and `New prefix`. `Old prefix` represents current global prefix and `New prefix` represents global prefix, which you want to set up. When you mark option `Archive old handles?`, it will create new external handles with old handle prefix. Them urls will redirect you to new created handles with new handle prefix.

![image](https://user-images.githubusercontent.com/107862249/194324606-bd28afe2-8494-4a5e-b7b5-2933ef0c00b8.png)

_The button for changing global prefix_


![image](https://user-images.githubusercontent.com/107862249/194322378-4441321b-750b-4607-90c3-578a08e4fbb8.png)

_Form for changing global prefix_


## Add featured services into Item
- The featured services are showed in the Item refbox: 
![image](https://user-images.githubusercontent.com/90026355/212716605-bc336498-7a11-4f6a-8e5e-aabeebd76ac3.png)
1. Go to the Item Edit page
2. Add a new metadata to the Item in the format `local.featuredService.<FEATURED_SERVICE_NAME>`, value must be in the format `<COUNTRY>|<SERVICE_URL>`. Example: ![image](https://user-images.githubusercontent.com/90026355/212716989-b16c7b61-4823-48b4-96cf-ad8e1342b27d.png)


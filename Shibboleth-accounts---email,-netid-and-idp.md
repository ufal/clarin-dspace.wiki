## The functionality
For more details about [[Shibboleth]] visit the [[linked page|Shibboleth]], what's important in this section is that shibboleth adds user's attributes into the request headers.

EPerson (class that represents users of the repository) requires an email and the emails are unique (no two epersons have same email).

With default settings shibboleth users are autoregistered (automatically created). The process of search/creation is described below:

### Search
Try to find eperson by "netid" (that's a column name). The value is either `eppn[idp]` or `eptid[idp]`, where eppn or eptid are shibboleth attributes and idp is the entityid of the idp. If no existing user is found try to search for eperson by whatever is in the mail (see [[note1|Shibboleth-accounts---email,-netid-and-idp#note1]] below) attribute; this might "assign" shibboleth identity to a previously created local account.

The user profile (email/fname/lname) is kept up to date  based on shibboleth attributes.

#### note1
The search by email can find an eperson that already has a netid but different. Usually this means that user has an account with multiple idps and is using different organization than last time. But there are also idps that let you create an account without even verifying your email (we try to block those, when we find them).
User is shown an error saying to either use the same idp as the last time and/or to contact the administrators.
Administrators can **reset the netid** with a button click in the user profile (Access Control -> People...) if there are reasons for that.

### Creation
If still no eperson found (but we have at least one of those attributes), eperson is created. If the newly created eperson has no email, display a form to fill it. User shouldn't be able to login until he verifies the email.

### No attributes released
If neither of the attributes is present, display error message asking the user to write an email.




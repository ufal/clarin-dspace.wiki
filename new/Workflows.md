Brief summary of what I found about submission workflows.

# What is it
When item is created (by pressing Deposit) it is not yet visible in Dspace, but must be reviewed, eddited and approved by certain users.

# configs
[found here](https://wiki.lyrasis.org/display/DSDOC7x/Workflow) together with migration from old format, which IS present in clarin repo.

# how to activate
By default is active, but groups must exist (and perhabs be nonempty, but that is not certain)

in edit collection, groups are set here:
![image](https://user-images.githubusercontent.com/88670521/214855653-1adf9888-5907-4219-868b-b34735ee0203.png)

# how to see and interact
Once deposited, users from editors, final editors and reviewers can [go to mydspace](http://localhost:4000/mydspace?configuration=workspace)
where they have to pick this:
![image](https://user-images.githubusercontent.com/88670521/214856342-a184ea0f-39ae-4468-b81b-c76541f27682.png)

Then item can be claimed and depending on current steps, review, return, view, edit etc. are available:
![image](https://user-images.githubusercontent.com/88670521/214856503-4b4d9edb-26bf-497a-84dd-7892dab88285.png)

![image](https://user-images.githubusercontent.com/88670521/214856540-5aaa4df2-2148-49e2-91d2-2094f328d0b3.png)

Seemingly one can approve his own item, if in correct group.
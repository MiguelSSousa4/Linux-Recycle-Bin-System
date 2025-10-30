# System Architecture Diagram

![Recycle Bin Architecture](/diagrams/systemarchitecture-2.png)

# Data flow diagrams


### intialize_recyclebin() diagram
![DF0](/diagrams/DF0.png)

1) This function creates all files and directories necessery for this script and olny needs to run once

### delete_file() diagram

![DF1](/diagrams/DF1.png)

1) The user calls the function with a file/directory as argument

2) After validation the data travels to the recycle bin directory which then goes to the metadata file and log file

3) Then the function calls check_quota()

### list_recycled() diagram

![DF2](/diagrams/DF2.png)

1) The user inserts the command for the list_recycled() function

2) The function fetches the metadata that's going to be displayed

3) Then the function returns all the 


## restore_file()

![DF3](/diagrams/DF3.png)
1) The user inserts the command and the function retrieves data from the metadata, in order to get the desired file

2) The function then goes through the Recycle Bin FIles directory and moves the file back to its original path


## empty_recyclebin()

![DF4](/diagrams/DF4.png)

##

 (1) The function checks for target file/directory provided by the user, returning an error if there are no arguments;

 (2) For each target the function:

 - Verifies if the argument exists;

 - Ensures if the target has read and write permissions;

-  Prevents the recycling bin of deleting itself;

(3) The function calls generate_id() to assign an ID to each deleted file and if it fails, the target is skipped

(4) The fuction collects Metadata and verifies if there's enough space

(5) The fuction then moves the file to the recycle bin

(6) The function saves the metadata in METADATA_FILE

(7) The function logs the action and prints a sucess message

(8) After checking the quota to ensure that the bin doesn't exceed its limit, the function will repeat the process with the remaining targets


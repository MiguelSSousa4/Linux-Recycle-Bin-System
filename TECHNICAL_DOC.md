# Technical Documentation

## Author
Alan Marques
125046

Miguel Sousa
125624

# System Architecture Diagram

![Recycle Bin Architecture](/diagrams/systemarchitecture-2.png)

# Functions explained + Diagrams


### intialize_recyclebin() data flow diagram
![DF0](/diagrams/DF0.png)

1) This function creates all files and directories necessery for this script and olny needs to run once

### intialize_recyclebin logic

1) The function first checks if the recycle bin directory already exists,  if it exists, the function exits immediately with a success code

2) In case the directory doesn't exist, the function will create it alongside the necessary subdirectories

3) The function will also create the Metadata file, with a CSV header describing all the necessary fields, returning an error if it fails

4) The function also writes the default settings to the configuration file

5) Finally the function creates the log file, in order to record future file operations

### delete_file() data flow diagram

![DF1](/diagrams/DF1.png)

1) The user calls the function with a file/directory as argument

2) After validation the data travels to the recycle bin directory which then goes to the metadata file and log file

3) Then the function calls check_quota()

### delete_file() logic + flowchart diagram

![FC1](/diagrams/FC1.png)

 1) The function checks for target file/directory provided by the user, returning an error if there are no arguments;

 2) For each target the function:

    - Verifies if the argument exists;

    - Ensures if the target has read and write permissions;

    -  Prevents the recycling bin of deleting itself;

3) The function calls generate_id() to assign an ID to each deleted file and if it fails, the target is skipped

4) The fuction collects Metadata and verifies if there's enough space

5) The fuction then moves the file to the recycle bin

6) The function saves the metadata in METADATA_FILE

7) The function logs the action and prints a sucess message

8) After checking the quota to ensure that the bin doesn't exceed its limit, the function will repeat the process with the remaining targets

### list_recycled() data flow diagram

![DF2](/diagrams/DF2.png)

1) The user inserts the command for the list_recycled() function

2) The function fetches the metadata that's going to be displayed

3) Then the function returns all the 


### list_recycled() logic + flowchart diagram

1) If an argument was provided, the function verifies if it's valid (only the --detailed flag is accepted), displaying an error message if necessary

2) The function checks if the recycle bin is empty, by checking the metadata file, printing the indicated message if it happens to be empty

3) The function initializes counters for item count and total size (count and totalsize) and displays a header to indicate the start of the listing.

4) If the user specified the --detailed flag, the function enters detailed mode, reading each metadata record

5) The function keeps track of the total number of files and accumulated size in bytes

6) After listing all items, before exiting, the function retrieves the maximum allowed recycle bin size from the configuration file, converts the total size into a human-readable format, and prints a final summary showing:

    - Total no. of recycled items;

    - Total used space;

## restore_file() data flow diagram

![DF3](/diagrams/DF3.png)
1) The user inserts the command and the function retrieves data from the metadata, in order to get the desired file

2) The function then goes through the Recycle Bin FIles directory and moves the file back to its original path

## search_recycled() data flow diagram

![DF5](/diagrams/DF5.png)

1) The user calls the function which then reads the metadata for the searched file

2) The function then receives the data related to the search

3) The search results are then returned to the user

## empty_recyclebin() data flow diagram

![DF4](/diagrams/DF4.png)

## show_statistics() data flow diagram

![DF6](/diagrams/DF6.png)

## auto_cleanup() data flow diagram

![DF7](/diagrams/DF7.png)

## check_quota() data flow diagram

![DF8](/diagrams/DF8.png)


1) The user calls the function, and after all confirmations, the function will read the metadata

2) The function will delete the actual files in the files directory, and updates the metadata, then updating the log file

## preview_file()

![DF9](/diagrams/DF9.png)
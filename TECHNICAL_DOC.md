# Technical Documentation

## Author
Alan Marques
125046

Miguel Sousa
125624

# System Architecture Diagram

![Recycle Bin Architecture](/diagrams/systemarchitecture-2.png)

# Metadata Schema Explanation

The metadata file is a CSV with the header: *ID,ORIGINAL_NAME,ORIGINAL_PATH,DELETION_DATE,FILE_SIZE,FILE_TYPE,PERMISSIONS,OWNER.* Every subsequent line is one recycled entry. ID is the primary key and maps directly to the stored blob at FILES_DIR/<ID>. ORIGINAL_NAME is the file or directory basename; ORIGINAL_PATH is the absolute directory that contained the item. DELETION_DATE is recorded as "YYYY-MM-DD HH:MM:SS". FILE_SIZE is an integer number of bytes. FILE_TYPE is an enumeration used by the script (file, directory, symlink, unknown). PERMISSIONS is the numeric mode and OWNER is user:group.

# Functions explained + Diagrams


## intialize_recyclebin() data flow diagram
![DF0](/diagrams/DF0.png)

1) This function creates all files and directories necessery for this script and olny needs to run once.

## intialize_recyclebin logic

1) The function first checks if the recycle bin directory already exists,  if it exists, the function exits immediately with a success code.

2) In case the directory doesn't exist, the function will create it alongside the necessary subdirectories.

3) The function will also create the Metadata file, with a CSV header describing all the necessary fields, returning an error if it fails.

4) The function also writes the default settings to the configuration file.

5) Finally the function creates the log file, in order to record future file operations.

## delete_file() data flow diagram

![DF1](/diagrams/DF1.png)

1) The user calls the function with a file/directory as argument.

2) After validation the data travels to the recycle bin directory which then goes to the metadata file and log file.

3) Then the function calls check_quota().

## delete_file() logic + flowchart diagram

![FC1](/diagrams/FC1.png)

 1) The function checks for target file/directory provided by the user, returning an error if there are no arguments.

 2) For each target the function:

    - Verifies if the argument exists;

    - Ensures if the target has read and write permissions;

    -  Prevents the recycling bin of deleting itself.

3) The function calls generate_id() to assign an ID to each deleted file and if it fails, the target is skipped.

4) The fuction collects Metadata and verifies if there's enough space.

5) The fuction then moves the file to the recycle bin.

6) The function saves the metadata in METADATA_FILE.

7) The function logs the action and prints a sucess message.

8) After checking the quota to ensure that the bin doesn't exceed its limit, the function will repeat the process with the remaining targets.

## list_recycled() data flow diagram

![DF2](/diagrams/DF2.png)

1) The user inserts the command for the list_recycled() function.

2) The function fetches the metadata that's going to be displayed.

3) Then the function returns all the.


## list_recycled() logic + flowchart diagram

![FC3](/diagrams/FC3.png)

1) If an argument was provided, the function verifies if it's valid (only the --detailed flag is accepted), displaying an error message if necessary.

2) The function checks if the recycle bin is empty, by checking the metadata file, printing the indicated message if it happens to be empty.

3) The function initializes counters for item count and total size (count and totalsize) and displays a header to indicate the start of the listing.

4) If the user specified the --detailed flag, the function enters detailed mode, reading each metadata record.

5) The function keeps track of the total number of files and accumulated size in bytes.

6) After listing all items, before exiting, the function retrieves the maximum allowed recycle bin size from the configuration file, converts the total size into a human-readable format, and prints a final summary showing:

    - Total no. of recycled items;

    - Total used space;

## restore_file() data flow diagram

![DF3](/diagrams/DF3.png)

1) The user inserts the command and the function retrieves data from the metadata, in order to get the desired file.

2) The function then goes through the Recycle Bin Files directory and moves the file back to its original path.

## restore_file() logic + flowchart diagram

![FC2](/diagrams/FC2.png)

1) The function starts by checking if the user has provided an ID or filename as an argument.
    - If no argument is provided, it prints an error message and exits.

2) The function searches for the corresponding entry in the metadata file (METADATA_FILE) using the given ID or filename.
    - If the entry is not found or cannot be read, the function exits with an error.

3) Once the line is found, the function extracts the necessary fields from the metadata record, including:
    - File ID;
    - Original name;
    - Original path;
    - Original permissions;
    - File size.

4) The function checks if the recycled file still exists in the recycle bin files directory (FILES_DIR).
    - If it does not exist, the operation stops with an error.

5) A message is displayed to inform the user that the restoration process has started, showing the original file name and its original path.

6) The function verifies whether the original directory still exists.
    - If not, it attempts to recreate it.
    - If this fails (for example, due to insufficient permissions), the restoration process is aborted.

7) The function performs a disk space check:
    - It retrieves the available free space in the destination path;
    - Compares it with the file size;
    - If there isn’t enough space, the operation is canceled.

8) The function checks whether a file with the same name already exists at the original location.
    - If such a file exists, the user is prompted to choose one of the following actions:
        - Overwrite: replace the existing file;
        - Restore: restore the file with a modified name (e.g., file_2025-10-31_15-30-22);
        - Cancel: abort the operation.

9) Depending on the user’s choice:
    - Overwrite: the recycled file is moved back to its original path, permissions are restored, and the action is logged.
    - Restore: the file is restored with a modified name, permissions are restored, and the log file is updated.
    - Cancel: the operation is aborted with a message to the user.

10) If no conflict exists (no file with the same name), the file is simply moved from the recycle bin back to its original path, and the action is logged.

11) The function then removes the corresponding entry from the metadata file, since the file has been successfully restored.

12) Finally, a success message is displayed, confirming that the restoration was completed successfully, and the function exits with a success code.

## search_recycled() data flow diagram

![DF5](/diagrams/DF5.png)

1) The user calls the function which then reads the metadata for the searched file.

2) The function then receives the data related to the search.

3) The search results are then returned to the user.

## search_recycled() logic 

1) First the function checks if the user passed the -i flag to enable case insensitive search, storing the flag is stored in a boolean value, and the function moves on to the next argument.

2) The function checks if a search pattern was provided, printing an error message in case it wasn't.

3) The function then initializes the variables *found* and *results[]*, that, respectively, count the number of matches and store formatted search results.

4) In case the -i flag was activated, the search term is converted to lowercase. Then the function also surrounds the search term with wildcards to match any part of filenames or paths

5) The function iterates through each line of the Metadata File. For each record:
    - Extracts the name and original path and converts them to lowercase if it's in case-insensitive mode;
    - Checks if the search pattern matches the filename or path
    - In case a match is found, the entry is formatted and added to the results array

6) If no matches are found, a message indicating that no matches were found is printed

7) After displaying the results, the function exits successfully

## empty_recyclebin() data flow diagram

![DF4](/diagrams/DF4.png)

1) The user calls the function.

2) The metadata is read.

3) The actual files are permanently deleted.

4) The metadata is updated.

5) The log is updated with the operation.

## empty_recyclebin() logic + flowchart diagram

![FC4](diagrams/FC4.png)

1) The function begins by calculating the total number of items currently stored in the recycle bin, based on the metadata file (METADATA_FILE).

2) It then checks whether the user provided any arguments:
    - No arguments: triggers a full emptying operation with user confirmation.
    - Arguments present: indicates either a forced deletion (--force) or a specific file deletion request.

Case 1: No arguments (empty all with confirmation)
    
3) The function warns the user that all items will be permanently deleted, displaying the total number of items, and requests confirmation (y/n).

4) If the user confirms:
    - All files within the recycle bin’s files directory (FILES_DIR) are permanently deleted.
    - The function checks for errors during deletion; if any occur, it prints an error message and exits with a failure code.
    - The metadata file (METADATA_FILE) is updated by removing all data lines (keeping only the CSV header).
    - The log file is updated with an entry recording the mass deletion event.
    - A success message is printed, including the number of items deleted.
    
5) If the user cancels (n), the operation is aborted gracefully without modifying any files or metadata.

Case 2: --force argument (empty all without confirmation)

6) When the --force flag is provided, the function:
    - Immediately deletes all files inside FILES_DIR without prompting the user.
    - Updates the metadata file to remove all data entries.
    - Logs the operation in the recycle bin log file.
    - Displays a success message confirming that the recycle bin was emptied.

Case 3: Deleting a specific file (by ID or filename)

7) If the user provides an argument that is not --force, the function assumes it refers to a specific recycled file (by ID or filename).

8) The function searches for the corresponding entry in the metadata file (METADATA_FILE):
    - If no match is found, it returns an error and aborts.
    - If found, it extracts relevant metadata fields:
        - ID;
        - Original name;
        - Deletion date;
        - File size.

9) It then checks for a second argument:
    - If --force is present: the file is deleted permanently without asking for confirmation.
    - If not present: the user is prompted for confirmation before deletion.

10) Upon confirmation:
    - The file is permanently deleted from the recycle bin files directory.
    - The corresponding entry is removed from the metadata file.
    - The deletion action is recorded in the recycle bin log file.
    - A summary table is displayed showing the file’s ID, name, deletion date, and size.
    - A success message confirms the permanent deletion.

11) If the user cancels (n), the function exits without making any changes.

12) After any deletion (full or individual), the function ensures that:
    - The operation concludes with a success return code (0).

## show_statistics() data flow diagram

![DF6](/diagrams/DF6.png)


1) The user calls the function, which then reads the Metadata File, retrieving raw data from it.

2) The function then reads the quota value from the Config File, which will supply the storage limit for this function.

3) Finally, the output is displayed to the user

## show_statistics() logic

1) The function checks if the Metadata file exists and isn't empty, printing a message in case it's missing or empty and then exits.

2) The function then initializes the counters, then it reads each line from the Metadata File and extracts the fields, incrementing the total items counter and the other necessary counter (file or directory counter).

3) Then the function will display the counts.

4) Then it calculates the total storage used and converts bytes to megabytes for display

5) The function calculates Quota usage and calculates percentage of used space, then displaying the maximum allowed bin size and percentage used.

5) The function finds the oldest and newest deletion date and its file name, displaying them both.

6) Finally the function calculates the average file size and converts from bytes to kilobytes and prints the results.

## auto_cleanup() data flow diagram

![DF7](/diagrams/DF7.png)

1) The function gets the retention days value and then reads the metadata.

2) The function then deletes the expired files and updates the metadata and log files. 

## auto_cleanup() logic

1) The function retrieves the retention days value, if it isn't able to do so, it returns an error.

2) The function reads each line from the metadata file, which contains information about deleted files.

3) For each entry, it will retrieve key fields and then it converts the deletion date ($deleted) into seconds since the Unix epoch using date -d.

4) The function computes the difference in seconds between the current time and the deletion time, then converts it to days (diff_days).

5) If the file’s age exceeds the configured retention limit (diff_days > max_days):
    - The corresponding file ($FILES_DIR/$id) is permanently removed using rm.
    - If this is the first deletion of the session, a cleanup summary header is printed.
    -  A summary line (ID, name, deletion date, and size) is displayed.
    - The metadata entry for that ID is deleted from the metadata file using sed -i.
     - A log entry is appended to recyclebin.log recording the deletion event.

6) After processing all entities, if no items were deleted a message will indicate it and the function exits successfully.


## check_quota() data flow diagram

![DF8](/diagrams/DF8.png)


1) The user calls the function, and after all confirmations, the function will read the metadata.

2) The function will delete the actual files in the files directory, and updates the metadata, then updating the log file.

## check_quota logic

1)  First the function retrieves the MAX_SIZE_MB value from the config file, returning an error if it's not able to do so.

2) Then it sums all file sizes, converting it to megabytes.

3) The current recycle bin usage is compared against the configured maximum size and prints this result. If the usage exceeds the quota, the function will display an error message, and will trigger the auto cleanup.

4) The function will then exit

## preview_file() data flow diagram

![DF9](/diagrams/DF9.png)

1) The user calls the function, which will then access the recycle bin directory

2) The directory will then return the requested data

3) The user gets the preview

## preview_file() logic

1) The function checks if an argument was provided, printing an error message in case it wasn't provided or if it's invalid

2) The function then checks the file type and its content, extracting the type description

3) If it's a text file, the function prints the first 10 lines, and if it's a binary file it will print the type information
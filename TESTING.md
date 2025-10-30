# Manual Testing Guide

## Authors
Alan Marques
125046

Miguel Sousa
125624

### Test Case 1: Delete Single File

**Objective:** Verify that a single file can be deleted successfully

**Steps:**
1. Create test file: `echo "test" > test.txt`
2. Run: `./recycle_bin.sh delete test.txt`
3. Verify file is removed from current directory
4. Run: `./recycle_bin.sh list`
5. Verify file appears in recycle bin

**Expected Result:**
- File is moved to ~/.recycle_bin/files/
- Metadata entry is created
- Success message is displayed
- File appears in list output

**Actual Result:**
- File is moved to ~/.recycle_bin/files/
- Metadata entry is created
- Success message is displayed
- File appears in list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_single_file.png)


### Test Case 2: Delete Multiple Files
**Objective:** Verify that multiple files can be deleted successfully with a single command

**Steps:**
1. Create test files:
   `echo "file1" > file1.txt`
   `echo "file2" > file2.txt`
   `echo "file3" > file3.txt`
2. Run: `./recycle_bin.sh delete file1.txt file2.txt file3.txt`
3. Verify files are removed from current directory
4. Run: `./recycle_bin.sh list`
5. Verify all deleted files appear in recycle bin

**Expected Result:**
- All files are moved to ~/.recycle_bin/files/
- Metadata entries are created for each file
- Success messages are displayed for each file
- All files appear in the list output

**Actual Result:** 
- All files are moved to ~/.recycle_bin/files/
- Metadata entries are created for each file
- Success messages are displayed for each file
- All files appear in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_multiple_files.png)

### Test Case 3: Delete Empty Directory
**Objective:** Verify that an empty directory can be deleted successfully

**Steps:**
1. Create an empty directory: `mkdir empty_dir`
2. Run: `./recycle_bin.sh delete empty_dir`
3. Verify the directory is removed from the current directory
4. Run: `./recycle_bin.sh list`
5. Verify the deleted directory appears in the recycle bin

**Expected Result:**
- The directory is moved to ~/.recycle_bin/files/
- A metadata entry is created for the directory
- A success message is displayed
- The directory appears in the list output

**Actual Result:** 
- The directory is moved to ~/.recycle_bin/files/
- A metadata entry is created for the directory
- A success message is displayed
- The directory appears in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_empty_directory.png)

### Test Case 4: Delete Directory with Contents (Recursive)
**Objective:** Verify that a directory with files and subdirectories can be deleted recursively

**Steps:**
1. Create a directory with contents:
   `mkdir -p parent_dir/sub_dir`
   `echo "file1" > parent_dir/file1.txt`
   `echo "file2" > parent_dir/sub_dir/file2.txt`
2. Run: `./recycle_bin.sh delete parent_dir`
3. Verify the directory and all its contents are removed from the current directory
4. Run: `./recycle_bin.sh list`
5. Verify the deleted directory appears in the recycle bin

**Expected Result:**
- The directory and all files/subdirectories are moved to ~/.recycle_bin/files/
- Metadata entry is created for the directory 
- Success message is displayed for the directory
- The directory appears in the list output

**Actual Result:** 
- The directory and all files/subdirectories are moved to ~/.recycle_bin/files/
- Metadata entry is created for the directory
- Success message is displayed for the directory
- The directory appears in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_directory_recursive.png)

### Test Case 5: List Empty Recycle Bin
**Objective:** Verify that listing an empty recycle bin shows no files or directories

**Steps:**
1. Ensure the recycle bin is empty: `rm -rf ~/.recycle_bin/files/*`
2. Run: `./recycle_bin.sh list`
3. Verify that no files or directories are displayed

**Expected Result:**
- The list output indicates that the recycle bin is empty
- No errors are displayed

**Actual Result:** 
- The list output indicates that the recycle bin is empty
- No errors are displayed

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/list_empty_bin.png)

### Test Case 6: List Recycle Bin with Items
**Objective:** Verify that the recycle bin correctly lists all deleted files and directories

**Steps:**
1. Ensure the recycle bin has some items:
   `echo "file1" > file1.txt`
   `echo "file2" > file2.txt`
   `mkdir test_dir`
   `./recycle_bin.sh delete file1.txt file2.txt test_dir`
2. Run: `./recycle_bin.sh list`
3. Verify that all deleted files and directories are displayed in the list output
4. Run: `./recycle_bin.sh list --detailed`
5. Verify that all deleted files and directories are displayed with all the details.

**Expected Result:**
- All deleted files and directories appear in the list output
- Metadata entries are correctly reflected
- No errors are displayed

**Actual Result:** 
- All deleted files and directories appear in the list output
- Metadata entries are correctly reflected
- No errors are displayed

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/list_non_empty_bin.png)

### Test Case 7: Restore Single File
**Objective:** Verify that a single file can be restored successfully from the recycle bin

**Steps:**
1. Ensure a file exists in the recycle bin:
   `echo "test" > test.txt`
   `./recycle_bin.sh delete test.txt`
2. Run: `./recycle_bin.sh restore test.txt`
3. Verify the file is restored to its original directory
4. Run: `./recycle_bin.sh list`
5. Verify the restored file no longer appears in the recycle bin

**Expected Result:**
- File is moved back to its original path
- Metadata entry is removed from the metadata file
- Success message is displayed
- File no longer appears in the recycle bin list

**Actual Result:** 
- File is moved back to its original path
- Metadata entry is removed from the metadata file
- Success message is displayed
- File no longer appears in the recycle bin list

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/restore_file.png)

### Test Case 8: Restore to Non-Existent Original Path
**Objective:** Verify that a file can be restored successfully even if its original directory no longer exists

**Steps:**
1. Create a file and delete it:
   `mkdir -p original_dir`
   `echo "test" > original_dir/test.txt`
   `./recycle_bin.sh delete original_dir/test.txt`
2. Remove the original directory:
   `rm -rf original_dir`
3. Run: `./recycle_bin.sh restore test.txt`
4. Verify that the original directory is recreated
5. Verify that the file is restored to the recreated directory
6. Run: `./recycle_bin.sh list`
7. Verify the restored file no longer appears in the recycle bin

**Expected Result:**
- Original directory is recreated if it does not exist
- File is restored to the recreated directory
- Metadata entry is removed from the metadata file
- Original permissions are restored
- Success message is displayed
- File no longer appears in the recycle bin list

**Actual Result:** 
- Original directory is recreated
- File is restored to the recreated directory
- Metadata entry is removed from the metadata file
- Original permissions are restored
- Success message is displayed
- File no longer appears in the recycle bin list

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/restore_to_nonexistent_path.png)

### Test Case 9: Empty Entire Recycle Bin
**Objective:** Verify that the entire recycle bin can be permanently emptied

**Steps:**
1. Ensure the recycle bin contains multiple items:
   `echo "file1" > file1.txt`
   `echo "file2" > file2.txt`
   `mkdir test_dir`
   `./recycle_bin.sh delete file1.txt file2.txt test_dir`
2. Run: `./recycle_bin.sh empty`
3. When prompted, confirm deletion by typing `y`
4. Verify that all files and directories are permanently removed from `~/.recycle_bin/files/`
5. Run: `./recycle_bin.sh list`
6. Verify that the recycle bin is now empty

**Expected Result:**
- All items in the recycle bin are permanently deleted
- Metadata entries for all items are removed from the metadata file
- Success message is displayed indicating the number of items deleted
- Recycle bin list is empty
- Deletion is logged in `recyclebin.log`

**Actual Result:** 
- All items in the recycle bin are permanently deleted
- Metadata entries for all items are removed from the metadata file
- Success message is displayed indicating the number of items deleted
- Recycle bin list is empty
- Deletion is logged in `recyclebin.log`

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/empty_bin.png)

### Test Case 10: Search for Existing File
**Objective:** Verify that a file present in the recycle bin can be found using the search command

**Steps:**
1. Ensure a file exists in the recycle bin:
   `echo "test" > test.txt`
   `./recycle_bin.sh delete test.txt`
2. Run: `./recycle_bin.sh search test.txt`
3. Verify that the file appears in the search results table
4. Check that the file ID, name, and deletion date are displayed correctly

**Expected Result:**
- File appears in the search results
- ID, name, and deleted date are correctly displayed
- No errors are shown

**Actual Result:** 
- File appears in the search results
- ID, name, and deleted date are correctly displayed
- No errors are shown

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/search_existing_file.png)

### Test Case 11: Search for Non-Existent File
**Objective:** Verify that searching for a file not present in the recycle bin shows no results

**Steps:**
1. Ensure the recycle bin does **not** contain the file `nonexistent.txt`
2. Run: `./recycle_bin.sh search nonexistent.txt`
3. Verify that no results are displayed

**Expected Result:**
- A message indicates that no matches were found
- No errors occur

**Actual Result:** 
- A message indicates that no matches were found
- No errors occur

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/search_non_existing_file.png)

### Test Case 12: Display Help
**Objective:** Verify that the help command displays usage instructions and available commands

**Steps:**
1. Run: `./recycle_bin.sh help`
2. Observe the output
3. Verify that all commands (`delete`, `list`, `restore`, `empty`, `search`, `stats`, `cleanup`, `quota`, `preview`, `help`) are listed
4. Verify that usage instructions are clear and formatted correctly

**Expected Result:**
- Help text is displayed
- All commands and their descriptions are listed
- No errors occur

**Actual Result:** 
- Help text is displayed
- All commands and their descriptions are listed
- No errors occur

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/display_help.png)

### Test Case 13 : Statistics Dashboard
**Objective**: Verify that the stats command correctly displays the recycle bin statistics, including total files, total size, most recently deleted file, and oldest file.

**Steps:**
1. Ensure the recycle bin contains several items:
`echo "file1" > file1.txt`  
`echo "file2" > file2.txt`  
`./recycle_bin.sh delete file1.txt`
`./recycle_bin.sh delete file2.txt`    
2. Run the `stats` command:
3. Observe the output.
4. Verify that all key statistics are displayed and match the current contents of the recycle bin.

**Expected Results:**
- The command outputs a summary including:
  - Total number of items in the recycle bin
  - Total storage size used
  - Date and time of the most recent deletion
  - Date and time of the oldest item
- Output is formatted clearly in a list.
- No errors occur during execution.

**Actual Results:**
- The command outputs a summary including:
  - Total number of items in the recycle bin
  - Total storage size used
  - Date and time of the most recent deletion
  - Date and time of the oldest item
- Output is formatted clearly in a table or list.
- No errors occur during execution.

**Status:** Pass 

**Screenshots:**  ![alt text](screenshots/statistics_dashboard.png)

### Test Case 14: Delete Filenames with Spaces
**Objective:** Verify that files with spaces in their names can be deleted successfully

**Steps:**
1. Create a file with spaces in its name:
   `echo "test content" > "file with spaces.txt"`
2. Run: `./recycle_bin.sh delete "file with spaces.txt"`
3. Verify that the file is removed from the current directory
4. Run: `./recycle_bin.sh list`
5. Verify that the file appears in the recycle bin with the correct name

**Expected Result:**
- File is moved to `~/.recycle_bin/files/`
- Metadata entry is created with the correct filename
- Success message is displayed
- File appears in the list output

**Actual Result:** 
- File is moved to `~/.recycle_bin/files/`
- Metadata entry is created with the correct filename
- Success message is displayed
- File appears in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_filename_with_spaces.png)

### Test Case 15: Delete Files with Special Characters (!@#$%^&*)
**Objective:** Verify that files with special characters in their names can be deleted successfully

**Steps:**
1. Create a file with special characters in its name:
   `echo "test content" > "file\!@#$%^&*.txt"`
2. Run: `./recycle_bin.sh delete "file\!@#$%^&*.txt"`
3. Verify that the file is removed from the current directory
4. Run: `./recycle_bin.sh list`
5. Verify that the file appears in the recycle bin with the correct name

**Expected Result:**
- File is moved to `~/.recycle_bin/files/`
- Metadata entry is created with the correct filename
- Success message is displayed
- File appears in the list output

**Actual Result:** 
- File is moved to `~/.recycle_bin/files/`
- Metadata entry is created with the correct filename
- Success message is displayed
- File appears in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_with_special_char.png)

### Test Case 16: Delete Directories with Many Files
**Objective:** Verify that a directory containing many files can be deleted successfully

**Steps:**
1. Create a directory with multiple files:
   `mkdir large_dir`
   `for i in {1..100}; do echo "test content $i" > large_dir/file$i.txt; done`
2. Run: `./recycle_bin.sh delete large_dir`
3. Verify that the directory and all its files are removed from the current directory
4. Run: `./recycle_bin.sh list`
5. Verify that the directory appears in the recycle bin

**Expected Result:**
- Directory and all contained files are moved to `~/.recycle_bin/files/`
- Metadata entry is created for the directory 
- Success message is displayed
- Directory appears in the list output

**Actual Result:** 
- Directory and all contained files are moved to `~/.recycle_bin/files/`
- Metadata entry is created for the directory 
- Success message is displayed
- Directory appears in the list output

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_directory_many_files.png)

### Test Case 17: Delete Files Without Read Permissions
**Objective:** Verify that files without read permissions cannot be deleted and display an appropriate error

**Steps:**
1. Create a file and remove read permissions:
   `echo "secret content" > secret.txt`
   `chmod 000 secret.txt`
2. Run: `./recycle_bin.sh delete secret.txt`
3. Observe the output
4. Verify that the file remains in the current directory
5. Run: `./recycle_bin.sh list`
6. Verify that the file does **not** appear in the recycle bin

**Expected Result:**
- Deletion fails with a message: `Cannot move 'secret.txt': no read permissions`
- File remains in its original location
- No metadata entry is created
- No changes in the recycle bin

**Actual Result:** 
- Deletion fails with a message: `Cannot move 'secret.txt': no read permissions`
- File remains in its original location
- No metadata entry is created
- No changes in the recycle bin

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_without_read_permission.png)

### Test Case 18: Restoring When Original Path Has New File With Same Name
**Objective:** Verify that when a file with the same name already exists in the original location, the user is correctly prompted to choose an action (Overwrite, Restore with modified name, or Cancel).

**Steps:**
1. Create and delete a file:
   `echo "original content" > example.txt`
   `./recycle_bin.sh delete example.txt`
2. Recreate a new file with the same name in the original location: `echo "new content" > example.txt`
3. Run: `./recycle_bin.sh restore example.txt`
4. When prompted, test each of the following actions separately:

- Type `overwrite`
- Type `restore`
- Type `cancel`

**Expected Result:**
- `overwrite` : The recycled file replaces the existing file. Metadata entry is removed.
- `restore` : The recycled file is restored with a timestamped name
- `cancel` : The operation is canceled and nothing changes.

**Actual Result:** 
- `overwrite` : The recycled file replaces the existing file. Metadata entry is removed.
- `restore` : The recycled file is restored with a timestamped name
- `cancel` : The operation is canceled and nothing changes.

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/restore_same_filename.png)

### Test Case 19: Invalid command line arguments
**Objective:** Verify that proper error handlings takes place when invalid command line arguments are used

**Steps:**
1. Run `./recycle_bin.sh invalid_command`
2. Verify that error message and help are displayed

**Expected Result:**
- Error message is printed
- Help menu is displayed 

**Actual Result:**
- Error message is printed
- Help menu is displayed 

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/invalid_command.png)

### Test Case 20: Missing required parameters
**Objective:** Verify that proper error message is displayed when missing required parameters

**Steps:**
1. Run `./recycle_bin.sh search`
2. Verify that error message is printed

**Expected Result:**
- Error message is printed

**Actual Result:**
- Error message is printed

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/missing_parameters.png)

### Test Case 21: Insufficient Disk Space
**Objective:** Verify that the script properly detects and handles the case where there is not enough disk space in the recycle bin to move the target file.

**Steps:**
1. Simulate a low-disk-space condition in the recycle bin directory:
`mkdir -p ~/.recycle_bin/files`
`sudo mount -t tmpfs -o size=1M tmpfs ~/.recycle_bin/files`
2. Create a test file larger than the available space:
`dd if=/dev/zero of=large_test_file.txt bs=2M count=1`
3. Run the delete command:
`./recycle_bin.sh delete large_test_file.txt`
4. Observe the output and verify that the file is not moved to the recycle bin.
5. Run: `./recycle_bin.sh list` and verify that large_test_file.txt does not appear in the list.
6. Cleanup: `sudo umount ~/.recycle_bin/files`

**Expected Result:**
- The script prints the message: `Insufficient disk space`
- The file remains in the original directory.
- No metadata entry is created in the recycle bin.
- The recycle bin list does not show the file.
- The log (recyclebin.log) does not contain a move entry for this file.

**Actual Result:**
- The script prints the message: `Insufficient disk space`
- The file remains in the original directory.
- No metadata entry is created in the recycle bin.
- The recycle bin list does not show the file.
- The log (recyclebin.log) does not contain a move entry for this file.

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/insufficient_disk_space.png)

### Test Case 22: Attempting to Delete Recycle Bin Itself
**Objective:** Verify that the script prevents deletion of the recycle bin directory or its contents.

**Steps:** 
1. Ensure the recycle bin exists: `mkdir -p ~/.recycle_bin/files`
2. Attempt to delete the recycle bin directory: `./recycle_bin.sh delete ~/.recycle_bin`
3. Observe the script’s output
4. Verify that the recycle bin directory and its contents are unchanged.
5. Run: `./recycle_bin.sh list` and confirm no entries were added.

**Expected Result**
- The script displays the message: `Cannot delete recycle bin or its contents`
- No files or directories from the recycle bin are deleted or modified.
- No metadata entries are created.
- The recycle bin remains intact and functional.
- The log (recyclebin.log) does not record any deletion attempts for the recycle bin.

**Actual Result**
- The script displays the message: `Cannot delete recycle bin or its contents`
- No files or directories from the recycle bin are deleted or modified.
- No metadata entries are created.
- The recycle bin remains intact and functional.
- The log (recyclebin.log) does not record any deletion attempts for the recycle bin.

**Status:** Pass 

**Screenshots:** ![alt text](screenshots/delete_bin.png)

## Test Summary
| Category | Total Tests | Passed | Failed | Pass Rate |
|----------|-------------|--------|--------|-----------|
| Basic Functionality | 13 | 13 | 0 | 100% |
| Edge Cases | 5 | 5 | 0 | 100% |
| Error Handling | 4 | 4 | 0 | 100% |
| **TOTAL** | **22** | **22** | **0** | **100%** |























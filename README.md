# Linux Recycle Bin System

## Author
Alan Marques
125046

Miguel Sousa
125624

## Description
This system will replicate the functionality of the Windows Recycle Bin, allowing users to safely delete files with the ability to restore them before permanent deletion.

## Installation
To set up the system, download the script on a Linux OS (Ubuntu 24.04, Fedora, or similar).

1st step - Download this script

2nd step - Make it executable
```bash
chmod +x recycle_bin.sh
```
## Usage
To use the recycle bin, run:
```bash
./recycle_bin.sh <command> [arguments]
```

## Features
### Main features
- Initialize Recycle Bin

- Delete files/directories through the command line

- List the items in the bin

- Restore items from the bin

- Search items in the bin

- Empty the recycle bin

- Display help (the commands you can use)

### Optional features

- Statistics dashboard

- Auto cleanup

- Quota Management

- File preview

## Configuration
The system’s configuration file is located at:
```
~/.recycle_bin/config
```
It stores basic settings that define how the recycle bin operates, such as the maximum allowed size and the retention period (the number of days files are kept before they can be automatically cleaned up).
When the recycle bin is initialized for the first time, it automatically creates this configuration file with default values:
```
MAX_SIZE_MB=1024
RETENTION_DAYS=30
```

## Examples
- Deleting a single file:
![alt text](screenshots/delete_single_file.png)

- Deleting multiple files:
![alt text](screenshots/delete_multiple_files.png)

- Deleting a directory with contents:
![alt text](screenshots/delete_directory_recursive.png)

- List recycle bin
![alt text](screenshots/list_non_empty_bin.png)

- Restore a file
![alt text](screenshots/restore_file.png)

- Empty bin
![alt text](screenshots/empty_bin.png)

- Search for existing file
![alt text](screenshots/search_existing_file.png)

- Display Help
![alt text](screenshots/display_help.png)

- Statistics Dashboard
![alt text](screenshots/statistics_dashboard.png)

## Known Issues
No major issues have been identified.

## References
Advanced Bash-Scripting Guide: https://tldp.org/LDP/abs/html/

GNU Bash Manual: https://www.gnu.org/software/bash/manual/
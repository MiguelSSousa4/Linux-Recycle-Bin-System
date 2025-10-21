#!/bin/bash

#################################################
# Linux Recycle Bin Simulation
# Author: Alan Marques, Miguel Sousa
# Date: [Date]
# Description: Shell-based recycle bin system
#################################################

# Global Configuration
RECYCLE_BIN_DIR="$HOME/.recycle_bin"
FILES_DIR="$RECYCLE_BIN_DIR/files"
METADATA_FILE="$RECYCLE_BIN_DIR/metadata.db"
CONFIG_FILE="$RECYCLE_BIN_DIR/config"

# Color codes for output (optional)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

#################################################
# Function: initialize_recyclebin
# Description: Creates recycle bin directory structure
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

initialize_recyclebin() {
    #check if recycle bin already exists
    if [ -d "$RECYCLE_BIN_DIR" ];then
        echo -e "${YELLOW}The recycle bin already exists at $RECYCLE_BIN_DIR${NC}"
        return 1
    fi

    #create recycle bin directory and the files directory inside (or print error message)
    mkdir -p "$FILES_DIR" || {
        echo -e "${RED}Failed to create recycle bin directories${NC}"
        return 1
    }

    #create metadata.db with CSV header
    cat > "$METADATA_FILE" <<EOF
ID,ORIGINAL_NAME,ORIGINAL_PATH,DELETION_DATE,FILE_SIZE,FILE_TYPE,PERMISSIONS,OWNER
EOF

    #create default config file with with settings 
    cat > "$CONFIG_FILE" <<EOF
MAX_SIZE_MB=1024
RETENTION_DAYS=30
EOF

    #create empty recyclebin.log
    touch "$RECYCLE_BIN_DIR/recyclebin.log"
    
    return 0
}

#################################################
# Function: generate_unique_id
# Description: Generates unique ID for deleted files
# Parameters: None
# Returns: Prints unique ID to stdout
#################################################

generate_unique_id() {
    return 0
}

#################################################
# Function: delete_file
# Description: Moves file/directory to recycle bin
# Parameters: $1 - path to file/directory
# Returns: 0 on success, 1 on failure
#################################################

delete_file() {
    return 0
    
}

#################################################
# Function: list_recycled
# Description: Lists all items in recycle bin
# Parameters: None
# Returns: 0 on success
#################################################

list_recycled() {
    #verify if recycle bin is empty
    if [ $(wc -l < "$METADATA_FILE") -le 1 ];then
        echo "Recycle bin is empty"
        return 0

    fi

    #verify if there is the flag --detailed
    if [[ "$1" == "--detailed" ]]; then
        skip_first=true
        count=0
        totalsize=0
        echo "=== Recycle Bin Contents ==="

        #skip the first line
        while IFS= read -r line; do 
            if $skip_first;then
                skip_first=false
                continue
            fi

            #print the file's information
            IFS=',' read -r -a fields <<< $line
            echo "Id: ${fields[0]}"
            echo "Name: ${fields[1]}"
            echo "Original path: ${fields[2]}"
            echo "Deleted: ${fields[3]}"
            echo "Size: $(human_readable "${fields[4]}")"
            echo "Type: ${fields[5]}"
            echo "Permissions: ${fields[6]}"
            echo "Owner: ${fields[7]}"
            (( count++ ))
            totalsize=$((totalsize + fields[4]))
        done < "$METADATA_FILE"
        
    #use compact table view if there's no --detailed
    else
    
        printf "%-12s %-20s %-20s %-10s\n" "ID" "NAME" "DELETED" "SIZE"
        printf "%-12s %-20s %-20s %-10s\n" "------------" "--------------------" "--------------------" "----------"
        count=0
        totalsize=0
        while IFS= read -r line;do
            IFS=',' read -r -a fields <<< $line
            printf "%-12s %-20s %-20s %-10s\n" "${fields[0]}" "${fields[1]}" "${fields[3]}" "${fields[4]}"
            (( count++ ))
            totalsize=$((totalsize + fields[4]))
        done < "$METADATA_FILE"
    
    fi

    echo "Total items: $count"
    echo "Total size : $(human_readable "$totalsize")"
    
    return 0
}

#################################################
# Function: restore_file
# Description: Restores file from recycle bin
# Parameters: $1 - unique ID of file to restore
# Returns: 0 on success, 1 on failure
#################################################

restore_file() {
    return 0
}

#################################################
# Function: empty_recyclebin
# Description: Permanently deletes all items
# Parameters: None
# Returns: 0 on success
#################################################

empty_recyclebin() {
    return 0
}

#################################################
# Function: search_recycled
# Description: Searches for files in recycle bin
# Parameters: $1 - search pattern
# Returns: 0 on success
#################################################

search_recycled() {
    return 0
}

#################################################
# Function: display_help
# Description: Shows usage information
# Parameters: None
# Returns: 0
#################################################

display_help() {
    return 0
}

#################################################
# Function: main
# Description: Main program logic
# Parameters: Command line arguments
# Returns: Exit code
#################################################

main() {
    return 0
}

# Execute main function with all arguments
main "$@"



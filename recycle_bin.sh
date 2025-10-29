#!/bin/bash
set -e

#################################################
# Linux Recycle Bin Simulation
# Author: Alan Marques, Miguel Sousa
# Date: 31/10/2025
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
    # Check if recycle bin already exists
    if [[ -d "$RECYCLE_BIN_DIR" ]]; then
        return 0
    fi

    # Create recycle bin directory and subdirectory
    mkdir -p "$FILES_DIR" || {
        echo -e "${RED}Wasn't possible to create recycle bin directory at '$FILES_DIR'${NC}"
        return 1
    }

    # Create metadata file with CSV header
    {
        echo "ID,ORIGINAL_NAME,ORIGINAL_PATH,DELETION_DATE,FILE_SIZE,FILE_TYPE,PERMISSIONS,OWNER"
    } > "$METADATA_FILE" || {
        echo -e "${RED}Wasn't possible to create or write to metadata file: $METADATA_FILE${NC}"
        return 1
    }

    # Create default config file with settings
    {
        echo "MAX_SIZE_MB=1024"
        echo "RETENTION_DAYS=30"
    } > "$CONFIG_FILE" || {
        echo -e "${RED}Wasn't possible to create or write to config file: $CONFIG_FILE${NC}"
        return 1
    }

    # Create empty recyclebin.log
    touch "$RECYCLE_BIN_DIR/recyclebin.log" || {
        echo -e "${RED}Wasn't possible to create log file at '$RECYCLE_BIN_DIR/recyclebin.log'${NC}"
        return 1
    }

    return 0
}



#################################################
# Function: generate_unique_id
# Description: Generates unique ID for deleted files
# Parameters: None
# Returns: 0 on sucess, 1 on failure
#################################################

generate_unique_id() {
    local ts random_str
    ts=$(date +%s) || {
        echo -e "${RED}Wasn't possible to get timestamp${NC}"
        return 1
    }

    random_str=$(tr -dc 'a-z0-9' </dev/urandom | head -c 6) || {
        echo -e "${RED}Wasn't possible to generate random string${NC}"
        return 1
    }

    if [[ -z "$ts" || -z "$random_str" ]]; then
    echo -e "${RED}Wasn't possible to generate unique ID${NC}"
        return 1
    fi

    echo "${ts}_${random_str}"
    return 0
}

#################################################
# Function: delete_file
# Description: Moves file/directory to recycle bin
# Parameters: $1 - path to file/directory
# Returns: 0 on success, 1 on failure
#################################################

delete_file() {
    # Checking if our target is empty
    if [[ $# -eq 0 ]]; then
    echo -e "${RED}No file or directory specified for deletion${NC}"
        return 1
    fi

    local target
    for target in "$@"; do

        # Error for invalid target
        if [[ ! -e "$target" && ! -L "$target" ]]; then
            echo -e "${RED}File or directory '$target' does not exist${NC}"
            continue
        fi

        if [[ "$target" == *".."* ]]; then
            echo -e "${RED}Invalid path: cannot contain '..'${NC}"
            continue
        fi
        
        # Avoid absolute paths targeting system files
        if [[ "$target" == /* && "$target" != "$HOME/"* ]]; then
            echo -e "${RED}Refusing to operate on system paths${NC}"
            continue
        fi



        # Check if there is no read permissions
        if [[ ! -r "$target" ]];then
        echo -e "${RED}Cannot move '$target': no read permissions${NC}"
            continue
        fi

        # Check if there is no write permissions
        if [[ ! -w "$target" ]];then
        echo -e "${RED}Cannot move '$target': no write permissions${NC}"
            continue
        fi

        #Check if the target is the recycle bin itself or its contents
        if [[ "$target" == "$RECYCLE_BIN_DIR"* ]];then
        echo -e "${RED}Cannot delete recycle bin or its contents${NC}"
            continue
        fi

        # Generate ID with generate_unique_id function
        local id=$(generate_unique_id)
        if [[ -z "$id" ]]; then
        echo -e "${RED}Wasn't possible to generate unique ID${NC}"
            continue
        fi
        
        # Extract information for metadata file
        local name=$(basename "$target") || {
            echo -e "${RED}Wasn't possible to get file name${NC}"
            return 1
        }

        local path=$(dirname "$(realpath "$target")") || {
            echo -e "${RED}Wasn't possible to get path${NC}"
            return 1
        }

        local deleted=$(date '+%Y-%m-%d %H:%M:%S') 
        local size=$(stat -c %s "$target") || {
            echo -e "${RED}Wasn't possible to get size${NC}"
            return 1
        }


        # Symlink detection
        local type
        if [[ -L "$target" ]]; then
            type="symlink"
        elif [[ -d "$target" ]]; then
            type="directory"
        elif [[ -f "$target" ]]; then
            type="file"
        else
            type="unknown"
        fi

        # Only check read/write permissions for real files/directories
        if [[ "$type" != "symlink" ]]; then
            if [[ ! -r "$target" ]]; then
                echo -e "${RED}Cannot move '$target': no read permissions${NC}"
                continue
            fi
            if [[ ! -w "$target" ]]; then
                echo -e "${RED}Cannot move '$target': no write permissions${NC}"
                continue
            fi
        fi

        local size=$(stat -c %s "$target") || {
            echo -e "${RED}Wasn't possible to get size${NC}"
            return 1
        }

        local permissions=$(stat -c %a "$target") || {
            echo -e "${RED}Wasn't possible to get permissions${NC}"
            return 1
        }

        local owner=$(stat -c %U:%G "$target") || {
            echo -e "${RED}Wasn't possible to get owners${NC}"
            return 1
        }

        local size_mb=$((size / 1024 / 1024))

    
        local free_mb=$(df -Pm "$FILES_DIR" | awk 'NR==2 {print $4}') || {
            echo -e "${RED}Wasn't possible to get free disk space${NC}"
            return 1
        }


        if (( free_mb < size_mb )); then
            echo -e "${RED}Insufficient disk space${NC}"
            continue
        fi
        
        local dest="$FILES_DIR/$id"

        #Move to recycle bin
        if ! mv "$target" "$dest" 2>/dev/null; then
            echo -e "${RED}Wasn't possible to move '$target'${NC}"
            continue
        fi

        # record metadata
        echo "$id,$name,$path,$deleted,$size,$type,$permissions,$owner" >> "$METADATA_FILE" || {
            echo -e "${RED}Wasn't possible to update metadata${NC}"
            return 1
        }

        # write log
        echo "[$(date '+%F %T')] moved to recycle bin: '$target' -> '$dest'" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
            echo -e "${RED}Wasn't possible to update log${NC}"
            return 1
        }

        echo -e "${GREEN}Moved to recycle bin: $name${NC}"
        echo -e "ID: $id\n"

    # Call check_quota to verify if recycle bin exceeds MAX_SIZE_MB
    check_quota
    done
    return 0
}

#################################################
# Function: list_recycled
# Description: Lists all items in recycle bin
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

list_recycled() {
    
    if [[ -n "$1" && "$1" != "--detailed" ]]; then
        echo -e "${RED}Invalid option: $1${NC}"
        return 1
    fi

    # verify if recycle bin is empty
    if [[ $(wc -l < "$METADATA_FILE") -le 1 ]]; then
        echo -e "${RED}Recycle bin is empty${NC}"
        return 0
    fi

    local count=0
    local totalsize=0

    echo -e "${GREEN}=== Recycle Bin Contents ===${NC}"

    # verify if there is the flag --detailed
    if [[ "$1" == "--detailed" ]]; then

        local fields
        # skip header line and read metadata
        while IFS=',' read -r -a fields; do
            local size_bytes=${fields[4]}
            local size_hr=$(numfmt --to=si --suffix=B "$size_bytes") || {
                echo -e "${RED}Wasn't possible to get human readable size${NC}"
                return 1
            }

            echo "Id: ${fields[0]}"
            echo "Name: ${fields[1]}"
            echo "Original path: ${fields[2]}"
            echo "Deleted: ${fields[3]}"
            echo "Size: $size_hr"
            echo "Type: ${fields[5]}"
            echo "Permissions: ${fields[6]}"
            echo -e "Owner: ${fields[7]}\n"
            ((count++))
            totalsize=$((totalsize + size_bytes))
        done < <(tail -n +2 "$METADATA_FILE") || {
            echo -e "${RED}Wasn't possible to read metadata${NC}"
            return 1
        }

    # compact table view
    else
        printf "%-20s %-20s %-20s %-10s\n" "ID" "NAME" "DELETED" "SIZE"
        printf "%-20s %-20s %-20s %-10s\n" "--------------------" "--------------------" "--------------------" "----------"

        while IFS=',' read -r -a fields; do
            local size_bytes=${fields[4]}
            local size_hr=$(numfmt --to=si --suffix=B "$size_bytes") || {
                echo -e "${RED}Wasn't possible to get human readable size${NC}"
                return 1
            }

            printf "%-20s %-20s %-20s %-10s\n" "${fields[0]}" "${fields[1]}" "${fields[3]}" "$size_hr"
            ((count++))
            totalsize=$((totalsize + size_bytes))
        done  < <(tail -n +2 "$METADATA_FILE") || {
            echo -e "${RED}Wasn't possible to read metadata${NC}"
            return 1
        }
    fi

    echo "-------------------------------------------------------------------------"

    local MAX_SIZE_MB=$(grep -E '^MAX_SIZE_MB=' "$CONFIG_FILE" | cut -d'=' -f2) || {
        echo -e "${RED}Wasn't possible to read max size from config file${NC}"
        return 1
    }

    local totalsize_hr=$(numfmt --to=si --suffix=B "$totalsize") || {
        echo -e "${RED}Wasn't possible to get human readable size${NC}"
        return 1
    }

    echo "Total items: $count"
    echo "Total size : $totalsize_hr / ${MAX_SIZE_MB}MB"

    return 0
}

#################################################
# Function: restore_file
# Description: Restores file from recycle bin
# Parameters: $1 - unique ID of file to restore
# Returns: 0 on success, 1 on failure
#################################################

restore_file() {
    local target="$1"

    if [[ -z "$target" ]]; then
        echo -e "${RED}No ID/filename specified for restoration${NC}"
        return 1
    fi

    local line=$(grep -F "$target" "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to read ID/filename in metadata file${NC}"
        return 1
    }

    if [[ -z $line ]]; then
        echo -e "${RED}No file with ID/filename '$target' found in recycle bin${NC}"
        return 1
    fi

    local fields
    # Find the metadata for the specified ID/filename
    IFS=',' read -r -a fields <<< "$line"
    local original_permissions="${fields[6]}"
    local original_path="${fields[2]}"
    local original_name="${fields[1]}"
    local id="${fields[0]}"
    local recycle_path="$FILES_DIR/$id"
    local restore_path="$original_path/$original_name"
    
    # Check if recycle file exists
    if [[ ! -e "$recycle_path" ]]; then
        echo -e "${RED}Recycled file '$recycle_path' does not exist${NC}"
        return 1
    fi

    echo -e "${YELLOW}Restoring: $original_name${NC}"
    echo -e "Original path: $original_path\n"

    # Check if original path no longer exists
    if [[ ! -d "$original_path" ]];then
        mkdir -p "$original_path" || { 
        echo -e "${RED}Failed to create directory '$original_path'. Permission denied?${NC}"; 
            return 1; 
        }
    fi

    # Handle disk space issues
    local file_size_bytes="${fields[4]}"
    local avail_bytes
    avail_bytes=$(df --output=avail -B1 "$original_path" | tail -1) || {
        echo -e "${RED}Wasn't possible to get available bytes${NC}"
        return 1
    }

    if (( file_size_bytes > avail_bytes )); then
        echo -e "${RED}Not enough disk space to restore '$original_name'. Required: $file_size_bytes B, Available: $avail_bytes B${NC}"
        return 1
    fi

    # Check if file already exists at original path
    if [[ -e "$restore_path" ]];then
        local action=""

        while true; do
            echo "File already exists at original path! Choose action (Overwrite/Restore/Cancel): "
            echo "Overwrite: Overwrite existing file"
            echo "Restore: Restore with modified name"
            echo "Cancel: Cancel operation"
            read -r action

            action=$(printf '%s' "$action" | tr '[:upper:]' '[:lower:]')

            case "$action" in
                overwrite|restore|cancel) break;;
                *) echo "Invalid option. Please type Overwrite, Restore, or Cancel.";;
            esac
        done

        # Overwrite the existing file
        if [[ "$action" == "overwrite" ]];then
            # Restore the file
            mv "$recycle_path" "$restore_path" || {
            echo -e "${RED}Wasn't possible to restore file on '$restore_path'${NC}"
                return 1
            }
            #Restore permissions
            chmod "$original_permissions" "$restore_path" || {
            echo -e "${RED}Wasn't possible to set permissions on '$restore_path'${NC}"
                return 1
            }
            # Write log
            echo "[$(date '+%F %T')] restored: '$original_name' -> '$restore_path'" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
                echo -e "${RED}Wasn't possible to update log${NC}"
                return 1
            }
        fi

        # Restore the file with a modified name
        if [[ "$action" == "restore" ]];then
            local modified_name="${original_name}_$(date +"%Y-%m-%d_%H-%M-%S")"
            local modified_path="$original_path/$modified_name"

            mv "$recycle_path" "$modified_path" || {
            echo -e "${RED}Wasn't possible to restore file on '$modified_path'${NC}"
                return 1
            }

            chmod "$original_permissions" "$modified_path" || {
            echo -e "${RED}Wasn't possible to set permissions on '$modified_path'${NC}"
                return 1
            }

            echo "[$(date '+%F %T')] restored: $original_name -> $modified_path" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
                echo -e "${RED}Wasn't possible to update log${NC}"
                return 1
            }
        fi

        #Cancel the operation
        if [[ "$action" == "cancel" ]];then
            echo -e "${YELLOW}Operation cancelled${NC}"
            return 1
        fi

    else
        # Restore the file
        mv "$recycle_path" "$restore_path" || {
        echo -e "${RED}Wasn't possible to restore file on '$restore_path'${NC}"
            return 1
        }

        echo "[$(date '+%F %T')] restored: $original_name -> $restore_path" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
            echo -e "${RED}Wasn't possible to update log${NC}"
            return 1
        }
    fi

    # Remove metadata
    sed -i "/^$id,/d" "$METADATA_FILE" || {
        echo -e "${RED}Wasn't possible to remove line from metadata file${NC}"
        return 1
    }

    echo -e "${GREEN}Successfully restored: $original_name${NC}"
    return 0
}

#################################################
# Function: search_recycled
# Description: Searches for files in recycle bin
# Parameters: $1 - search pattern
# Returns: 0 on success, 1 on failure
#################################################

search_recycled() { 
    
    # Check for case-insensitive flag
    local ignore_case=false
    if [[ $1 == "-i" ]]; then
        ignore_case=true
        shift
    fi

    local search="$1"
    if [[ -z "$search" ]]; then
    echo -e "${RED}No search pattern provided${NC}"
        return 0
    fi

    local results=()
    local found=0

    if $ignore_case; then
        # Lowercase the search pattern
        lc_pattern=$(printf '%s' "$search" | tr '[:upper:]' '[:lower:]')
    else
        lc_pattern="$search"
    fi

    #Support wildcard patterns
    local pattern="*$lc_pattern*"
    # Read each line
    local -a fields
    while IFS=',' read -r -a fields; do
        local name="${fields[1]}"
        local path_field="${fields[2]}"

        if $ignore_case; then
            name=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')
            path_field=$(printf '%s' "$path_field" | tr '[:upper:]' '[:lower:]')
        fi

        # Search both filename and path
        if [[ "$name" == $pattern || "$path_field" == $pattern ]]; then
            ((found++))
            results+=("$(printf "%-20s %-20s %-20s\n" "${fields[0]}" "${fields[1]}" "${fields[3]}")")
        fi
    done < <(tail -n +2 "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to read metadata${NC}"
        return 1
    }

    # If there are no matches
    if ((found == 0)); then
        echo -e "${RED}No matches found${NC}"
        return 0
    fi

    # Display results in table
    echo -e "${GREEN}=== Search Results for '$search': ===${NC}\n"
    printf "%-20s %-20s %-20s\n" "ID" "NAME" "DELETED"
    printf "%-20s %-20s %-20s\n" "--------------------" "--------------------" "--------------------"
    for line in "${results[@]}"; do
        echo "$line"
    done

    return 0
}

#################################################
# Function: empty_recyclebin
# Description: Permanently deletes all items
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

empty_recyclebin() {
   local total_items=$(( $(wc -l < "$METADATA_FILE")  - 1 ))

    # Check if there are no arguments (empty all with confirmation)
    if [[ $# -eq 0 ]];then
        local input  

        # Require user confirmation
        echo -e "${YELLOW}WARNING: This will permanently delete all $total_items items${NC}"
        echo "Are you sure? This cannot be undone (y/n): "
        read -r input
        input=$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')
        # If yes
        if [[ "$input" == "y" ]];then
            # Permanently delete all files
            rm -rf "${FILES_DIR:?}"/* || {
                echo -e "${RED}Wasn't possible to empty the recycle bin.${NC}"
                return 1
            }

            # Call list function to print table of all files
            list_recycled
            echo -e "${GREEN}Recycle bin emptied ($total_items items permanently deleted)${NC}"

            # Update metadata.db
            sed -i '2,$d' "$METADATA_FILE" || {
                echo -e "${RED}Wasn't possible to update metadata.db accordingly${NC}"
                return 1
            }
        fi
        
        # If no cancel
        if [[ "$input" == "n" ]];then
            return 0
        fi

        # Log deletion operations
        echo "[$(date '+%F %T')] all items permanently deleted" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
            echo -e "${RED}Wasn't possible to update log${NC}"
            return 1
        }

    else 
        local arg1="$1"
        local arg2="$2"
        local input

        # Empty all without confirmation
        if [[ "$arg1" == "--force" ]];then
            rm -rf "${FILES_DIR:?}"/* || {
                echo -e "${RED}Wasn't possible to empty the recycle bin.${NC}"
                return 1
            }

            list_recycled
            echo -e "${GREEN}Recycle bin emptied ($total_items items permanently deleted)${NC}"
            sed -i '2,$d' "$METADATA_FILE" || {
                echo -e "${RED}Wasn't possible to update metadata.db accordingly${NC}"
                return 1
            }

            echo "[$(date '+%F %T')] all items permanently deleted" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
                echo -e "${RED}Wasn't possible to update log${NC}"
                return 1
            }


        else
            local line=$(grep "$arg1" "$METADATA_FILE")

            local fields
            # Find the metadata for the specified ID/filename
            IFS=',' read -r -a fields <<< "$line"
            local size="${fields[4]}B"
            local deleted="${fields[3]}"
            local original_name="${fields[1]}"
            local id="${fields[0]}"

            # Permanently delete specific file without confirmation
            if [[ "$arg2" == "--force" ]];then
                rm -rf "${FILES_DIR:?}/$arg1" || {
                    echo -e "${RED}Wasn't possible to remove the file${NC}"
                    return 1
                }

                # Print table of the specified file
                printf "%-20s %-20s %-20s %-10s\n" "ID" "NAME" "DELETED" "SIZE"
                printf "%-20s %-20s %-20s %-10s\n" "--------------------" "--------------------" "--------------------" "----------"
                printf "%-20s %-20s %-20s %-10s\n" "$id" "$original_name" "$deleted" "$size"
                echo "-------------------------------------------------------------------------"

                
                
            #Permanently delete specific file asking for confirmation
            else 
                echo -e "${YELLOW}WARNING: This will permanently delete $original_name${NC}"
                echo "Are you sure? This cannot be undone (y/n): "
                read -r input
                input=$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')

                if [[ "$input" == "y" ]];then
                    rm -rf "${FILES_DIR:?}/$arg1" || {
                        echo -e "${RED}Wasn't possible to remove the file${NC}"
                        return 1
                    }

                    printf "%-20s %-20s %-20s %-10s\n" "ID" "NAME" "DELETED" "SIZE"
                    printf "%-20s %-20s %-20s %-10s\n" "--------------------" "--------------------" "--------------------" "----------"
                    printf "%-20s %-20s %-20s %-10s\n" "$id" "$original_name" "$deleted" "$size"
                echo "-------------------------------------------------------------------------"
                fi
                
                if [[ "$input" == "n" ]];then
                    return 0
                fi

            fi

            echo -e "${GREEN}$original_name permanently deleted.${NC}"

            sed -i "/${arg1}/d" "$METADATA_FILE" || {
                echo -e "${RED}Wasn't possible to update metadata.db accordingly${NC}"
                return 1
            }

            echo "[$(date '+%F %T')] permanently deleted: '$original_name'" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
                echo -e "${RED}Wasn't possible to update log${NC}"
                return 1
            }
        fi        

    fi

    return 0
}

#################################################
# Function: display_help
# Description: Shows usage information
# Parameters: None
# Returns: 0
#################################################

display_help() {
    echo -e "${GREEN}Linux Recycle Bin Simulation${NC}"
    echo
    echo "Usage:"
    echo "  ./recycle_bin.sh [command] [options]"
    echo
    echo "Commands and Options:"
    echo "  delete <path>             Delete a file or directory and move it to the recycle bin."
    echo "                            Example: ./recycle_bin.sh delete ~/Documents/file.txt"
    echo
    echo "  list [--detailed]         List items in the recycle bin."
    echo "                            --detailed : show full metadata (size, type, owner, deletion date, etc...)."
    echo "                            Example: ./recycle_bin.sh list --detailed"
    echo
    echo "  restore <ID|filename>     Restore a file from the recycle bin using its unique ID or original filename."
    echo "                            Example: ./recycle_bin.sh restore 1698547200_ab12cd"
    echo
    echo "  empty [ID] [--force]      Permanently delete all items or a specific item."
    echo "                            --force : delete without confirmation."
    echo "                            Example: ./recycle_bin.sh empty --force"
    echo "                                     ./recycle_bin.sh empty 1698547200_ab12cd --force"
    echo
    echo "  search [-i] <pattern>     Search for files in the recycle bin."
    echo "                            -i : case-insensitive search."
    echo "                            Example: ./recycle_bin.sh search report"
    echo "                                     ./recycle_bin.sh search -i invoice"
    echo
    echo "  stats                     Show statistics of the recycle bin (total items, storage used, oldest/newest files)."
    echo "                            Example: ./recycle_bin.sh stats"
    echo
    echo "  cleanup                   Automatically delete items older than RETENTION_DAYS from the recycle bin."
    echo "                            Example: ./recycle_bin.sh cleanup"
    echo
    echo "  quota                     Check current recycle bin usage versus MAX_SIZE_MB."
    echo "                            Example: ./recycle_bin.sh quota"
    echo
    echo "  preview <file_ID>          Preview a file in the recycle bin."
    echo "                            If the file is text, the first 10 lines are shown."
    echo "                            If binary, only the file type is displayed."
    echo "                            Example: ./recycle_bin.sh preview 1698547200_ab12cd"
    echo
    echo "  help, -h, --help          Display this help message."
    echo "                            Example: ./recycle_bin.sh help"
    echo
    echo "Configuration Files:"
    echo "  Main configuration: $CONFIG_FILE"
    echo "  Metadata file: $METADATA_FILE"
    echo "  Files storage: $FILES_DIR"
    echo
    echo -e "For more details on each command, check the script comments or documentation."
    return 0
}


#################################################
# Function: show_statistics()
# Description: Displays statistics about the recycle bin
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

show_statistics() {
    # Ensure metadata file exists and is not empty
    if [[ ! -s "$METADATA_FILE" ]]; then
        echo -e "${YELLOW}No items found in recycle bin${NC}"
        return 0
    fi

    echo -e "${GREEN}=== Recycle Bin Statistics ===${NC}"

    total_items=-1
    file_count=0
    dir_count=0

    while IFS=',' read -r id name path delete size type permissions owner; do

        total_items=$((total_items + 1))

        if [[ "$type" == "file" ]];then
            file_count=$((file_count + 1))
        elif [[ "$type" == "directory" ]];then
            dir_count=$((dir_count + 1))
        fi
    done < "$METADATA_FILE"

    echo "Total Items: $total_items"
    echo "Files: $file_count"
    echo "Directories: $dir_count"

    # Total storage used (bytes)
    local total_size_bytes total_size_mb
    total_size_bytes=$(awk -F',' '{sum += $5} END {print sum}' "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to get total storage used in bytes${NC}"
        return 1
    }

    total_size_mb=$(( total_size_bytes / 1024 / 1024 ))

    # Quota information
    local max_size_mb used_percent
    max_size_mb=$(grep -E '^MAX_SIZE_MB=' "$CONFIG_FILE" | cut -d'=' -f2) || {
        echo -e "${RED}Wasn't possible to get max size from config file${NC}"
        return 1
    }

    max_size_mb=${max_size_mb:-0}
    used_percent=0
    if (( max_size_mb > 0 )); then
        used_percent=$(( total_size_mb * 100 / max_size_mb ))
    fi
    echo -e "Total storage used: ${GREEN}${total_size_mb} MB${NC} (${used_percent}% of quota)"


    
    # Oldest and newest items (by deletion date)
    local oldest newest
    oldest=$(awk -F',' 'NR==1 {oldest=$4; name=$2} {if ($4 < oldest) {oldest=$4; name=$2}} END {print name " (" oldest ")"}' "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to get oldest file from metadata file${NC}"
        return 1 
    }

    newest=$(awk -F',' 'NR>1 {if ($4 > newest || NR==2) {newest=$4; name=$2}} END {print name " (" newest ")"}' "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to get newest file from metadata file${NC}"
        return 1 
    }

    echo "Oldest item: ${oldest}"
    echo "Newest item: ${newest}"

    # Average file size
    local avg_size
    avg_size=$(awk -F',' 'NR>1 {sum+=$5; count++} END {if (count>0) printf "%.2f", sum/count/1024}' "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to get the average file size${NC}"
        return 1
    }


    echo -e "Average file size: ${GREEN}${avg_size} KB${NC}"

    echo "==============================="
}

#################################################
# Function: auto_cleanup
# Description: Automatically delete items older than RETENTION_DAYS
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

auto_cleanup() {
    # Read retention period from config file
    local line=$(grep "RETENTION_DAYS" "$CONFIG_FILE") || {
        echo -e "${RED}Wasn't possible to read retention days from config file${NC}"
        return 1
    }
    
    local fields
    IFS='=' read -r -a fields <<< "$line"
    local max_days="${fields[1]}"
    local count=0
    local print_header="true"
    while IFS=',' read -r -a fields; do
        local id="${fields[0]}"
        local original_name="${fields[1]}"
        local deleted="${fields[3]}"
        local size="${fields[4]}B"
        local deleted_sec=$(date -d "$deleted" +%s) || {
            echo -e "${RED}Wasn't possible to transform date in seconds${NC}"
            return 1
        }

        local now_sec=$(date +%s) 

        local diff_sec=$(( now_sec - deleted_sec ))
        local diff_days=$(( diff_sec / 86400 ))

        # Delete if item is older than RETENTION_DAYS
        if (( diff_days > max_days ));then
            rm -- "$FILES_DIR/$id"  || {
                echo -e "${RED}Wasn't possible to delete file${NC}"
                return 1
            }
            if [[ "$print_header" == "true" ]];then
                echo -e "${GREEN}=== Cleanup summary ===${NC}"
                printf "%-20s %-20s %-20s %-10s\n" "ID" "NAME" "DELETED" "SIZE"
                printf "%-20s %-20s %-20s %-10s\n" "--------------------" "--------------------" "--------------------" "----------"
                print_header="false"
            fi

            # Provide cleanup summary
            printf "%-20s %-20s %-20s %-10s\n" "$id" "$original_name" "$deleted" "$size"

            ((count++))
            sed -i "/${id}/d" "$METADATA_FILE" || {
                echo -e "${RED}It wasn't possible to update metadata.db accordingly${NC}"
                return 1
            }

            echo "[$(date '+%F %T')] permanently deleted: $original_name" >> "$RECYCLE_BIN_DIR/recyclebin.log" || {
                echo -e "${RED}Wasn't possible to update log${NC}"
                return 1
            }
        fi

    done < <(tail -n +2 "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to read metadata file${NC}"
        return 1
    }

    if (( count == 0 ));then
        echo -e "${YELLOW}No items were older than retention days${NC}"
        return 0
    fi

    return 0
}


#################################################
# Function: check_quota
# Description: Check if recycle bin exceeds MAX_SIZE_MB
# Parameters: None
# Returns: 0 on success, 1 on failure
#################################################

check_quota() {
    local line=$(grep "MAX_SIZE_MB" "$CONFIG_FILE") || {
        echo -e "${RED}Wasn't possible to read max size from config file${NC}"
        return 1
    }

    local fields
    IFS='=' read -r -a fields <<< "$line"
    local max_size="${fields[1]}"

    # Total storage used (bytes)
    local total_size_bytes=$(awk -F',' '{sum += $5} END {print sum}' "$METADATA_FILE") || {
        echo -e "${RED}Wasn't possible to get total size in bytes${NC}"
        return 1
    }
    local total_size_mb=$(( total_size_bytes / 1024 / 1024 ))

    # Check if recycle bin exceeds max_size
    if (( total_size_mb > max_size ));then
        # Display warning
        echo -e "${RED}WARNING: quota exceeded${NC}"
        echo -e "${YELLOW}Triggering auto_cleanup...${NC}"
        # Trigger auto_cleanup
        auto_cleanup

    else
        echo "Recycle bin usage: ${total_size_mb}MB / ${max_size}MB"
    fi

    return 0
}

#################################################
# Function: preview_file
# Description: Preview file information
# Parameters: ID
# Returns: 0 on success, 1 on failure
#################################################

preview_file() {
    # File ID as parameter
    local target="$1"

    if [[ -z "$target" ]]; then
        echo -e "${RED}No file given${NC}"
        return 1
    fi

    if [[ ! -f "$FILES_DIR/$target" ]];then
        echo -e "${RED}$target is not a file${NC}"
        return 1
    fi

    local type="$(file "$FILES_DIR/$target" | cut -d: -f2-)"

    # Verify if it's a text file
    if echo "$type" | grep -q 'text';then
        echo -e "${GREEN}Preview of the text file${NC}"
        # Print first 10 lines of the file
        head -n 10 "$FILES_DIR/$target" || {
            echo -e "${RED}Wasn't possible to print the first 10 lines of the file${NC}"
            return 1
        }
        return 0

    # If it's a binary file
    else
        echo -e "${GREEN}Binary file detected${NC}"
        # Display file type information
        echo "File type information:$type"
        return 0
    fi
}

#################################################
# Function: main
# Description: Main program logic
# Parameters: Command line arguments
# Returns: Exit code
#################################################

main() {
    initialize_recyclebin

    if [[ "$1" == "help" || "$1" == "-h" || "$1" == "--help" ]]; then
        display_help
        exit 0
    fi

    case "$1" in
        delete)
            shift
            delete_file "$@"
            ;;
        list)
            shift
            list_recycled "$@"
            ;;
        restore)
            shift
            restore_file "$@"
            ;;
        search)
            shift
            search_recycled "$@"
            ;;  
        empty)
            shift
            empty_recyclebin "$@"
            ;;
        stats)
            shift
            show_statistics
            ;;
        cleanup)
            shift
            auto_cleanup
            ;;
        quota)
            shift
            check_quota
            ;;
        preview)
            shift
            preview_file "$@"
            ;;
        *)
            echo -e "${RED}Invalid option. Use 'help' for usage information.${NC}"
            display_help
            exit 1
            ;;
    esac
}

# Execute main function with all arguments
main "$@"



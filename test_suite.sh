#!/bin/bash
# Test Suite for Recycle Bin System
# ATTENTION: PERFORMANCE TEST FUNCTION CALLS ARE COMMENTED (THEY TAKE A LONG TIME) IF YOU WANT TO TEST THE UNCOMMENT THEM AT THE END OF THE CODE
SCRIPT="./recycle_bin.sh"
TEST_DIR="test_data"
PASS=0
FAIL=0

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Helper functions
setup() {
    mkdir -p "$TEST_DIR"
    rm -rf ~/.recycle_bin
}

teardown() {
    rm -rf "$TEST_DIR"
    rm -rf ~/.recycle_bin
}

assert_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $1"
        ((PASS++))
    else
        echo -e "${RED}✗ FAIL${NC}: $1"
        ((FAIL++))
        
    fi
}

assert_fail() {
    if [ $? -ne 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $1"
        ((PASS++))
    else
        echo -e "${RED}✗ FAIL${NC}: $1"
        ((FAIL++))
    fi
}

# === Basic Functionality ===

# ===========================
# Test: Initialize bin
# ===========================
test_initialization() {
    echo "=== Test: Initialization ==="
    setup
    $SCRIPT help > /dev/null
    assert_success "Initialize recycle bin"
    [ -d ~/.recycle_bin ] && echo "✓ Directory created"
    [ -f ~/.recycle_bin/metadata.db ] && echo "✓ Metadata file created"
}

# ===========================
# Test: Delete single file
# ===========================
test_delete_single_file() {
    echo "=== Test: Delete Single File ==="
    setup
    echo "test content" > "$TEST_DIR/test.txt"
    $SCRIPT delete "$TEST_DIR/test.txt"
    assert_success "Delete existing file"
    [ ! -f "$TEST_DIR/test.txt" ] && echo "✓ File removed from original location"
}

# ===========================
# Test: Delete multiple files
# ===========================
test_delete_multiple_files() {
    echo "=== Test: Delete Multiple Files ==="
    setup
    echo "data1" > "$TEST_DIR/multi1.txt"
    echo "data2" > "$TEST_DIR/multi2.txt"
    echo "data3" > "$TEST_DIR/multi3.txt"
    $SCRIPT delete "$TEST_DIR/multi1.txt" "$TEST_DIR/multi2.txt" "$TEST_DIR/multi3.txt"
    assert_success "Delete multiple files in one command"
    [ ! -f "$TEST_DIR/multi1.txt" ] && [ ! -f "$TEST_DIR/multi2.txt" ] && [ ! -f "$TEST_DIR/multi3.txt" ] && \
        echo "✓ All files removed from original location"
}

# ===========================
# Test: Delete empty directory
# ===========================
test_delete_empty_directory() {
    echo "=== Test: Delete Empty Directory ==="
    setup
    mkdir -p "$TEST_DIR/empty_dir"
    $SCRIPT delete "$TEST_DIR/empty_dir"
    assert_success "Delete empty directory"
    [ ! -d "$TEST_DIR/empty_dir" ] && echo "✓ Empty directory removed"
}

# ===========================
# Test: Delete directory recursively
# ===========================
test_delete_directory_recursive() {
    echo "=== Test: Delete Directory with Contents ==="
    setup
    mkdir -p "$TEST_DIR/full_dir/subdir"
    echo "file1" > "$TEST_DIR/full_dir/file1.txt"
    echo "file2" > "$TEST_DIR/full_dir/subdir/file2.txt"
    $SCRIPT delete "$TEST_DIR/full_dir"
    assert_success "Delete directory recursively"
    [ ! -d "$TEST_DIR/full_dir" ] && echo "✓ Directory and contents removed"
}

# ===========================
# Test: List Empty Recycle Bin
# ===========================
test_list_empty_bin() {
    echo "=== Test: List Empty Bin ==="
    setup
    OUTPUT=$($SCRIPT list)
    assert_success "List empty recycle bin executed"
    echo "$OUTPUT" | grep -q "empty" && echo "✓ Correctly reported empty bin"
}

# ===========================
# Test: List Non-Empty Recycle Bin
# ===========================
test_list_non_empty_bin() {
    echo "=== Test: List Non-Empty Bin ==="
    setup

    echo "file content 1" > "$TEST_DIR/file1.txt"
    echo "file content 2" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"


    OUTPUT=$($SCRIPT list)
    assert_success "List non-empty recycle bin executed"


    if echo "$OUTPUT" | grep -q "file1.txt" && echo "$OUTPUT" | grep -q "file2.txt"; then
        echo "✓ Both file1.txt and file2.txt appear in recycle bin list"
    else
        echo "✗ Some files missing from recycle bin list"
    fi

}

# ===========================
# Test: Restore a Normal File
# ===========================
test_restore_normal_file() {
    echo "=== Test: Restore Normal File ==="
    setup
    echo "test content" > "$TEST_DIR/restore_test.txt"
    $SCRIPT delete "$TEST_DIR/restore_test.txt"

    ID=$($SCRIPT list | grep "restore_test" | awk '{print $1}')
    $SCRIPT restore "$ID"
    assert_success "Restore normal file executed"

    [ -f "$TEST_DIR/restore_test.txt" ] && echo "✓ File restored to original location"

}

# ===========================
# Test: Restore to Non-Existent Original Path
# ===========================
test_restore_missing_path() {
    echo "=== Test: Restore File When Original Path Missing ==="
    setup

    mkdir -p "$TEST_DIR"
    echo "content" > "$TEST_DIR/restore_missing.txt"
    $SCRIPT delete "$TEST_DIR/restore_missing.txt"

    rm -rf "$TEST_DIR"

    ID=$($SCRIPT list | grep "restore_missing" | awk '{print $1}')
    $SCRIPT restore "$ID"
    assert_success "Restore file when original path missing executed"

    if [ -f "$TEST_DIR/restore_missing.txt" ]; then
        echo "✓ File restored to recreated path"
    else
        echo "✗ File not restored; path missing"
    fi

}

# ===========================
# Test: Empty Recycle Bin With --force
# ===========================
test_empty_force() {
    echo "=== Test: Empty Recycle Bin With --force ==="
    setup

    echo "file1" > "$TEST_DIR/file1.txt"
    echo "file2" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"

    $SCRIPT empty --force
    assert_success "Empty recycle bin with --force executed"

    [ ! "$(ls -A "$FILES_DIR")" ] && echo "✓ All files deleted"
    [ "$(wc -l < "$METADATA_FILE")" -eq 1 ] && echo "✓ metadata.db cleared except header"

}

# ===========================
# Test: Empty Recycle Bin With Confirmation 'y'
# ===========================
test_empty_confirm_yes() {
    echo "=== Test: Empty Recycle Bin With Confirmation 'y' ==="
    setup

    echo "file1" > "$TEST_DIR/file1.txt"
    echo "file2" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"

    echo "y" | $SCRIPT empty
    assert_success "Empty recycle bin with confirmation 'y' executed"

    [ ! "$(ls -A "$FILES_DIR")" ] && echo "✓ All files deleted after confirmation"
    [ "$(wc -l < "$METADATA_FILE")" -eq 1 ] && echo "✓ metadata.db cleared except header"

}

# ===========================
# Test: Empty Recycle Bin With Confirmation 'n' (Cancel)
# ===========================
test_empty_confirm_no() {
    echo "=== Test: Empty Recycle Bin Cancelled With 'n' ==="
    setup

    echo "file1" > "$TEST_DIR/file1.txt"
    echo "file2" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"

    echo "n" | $SCRIPT empty
    assert_success "Empty recycle bin cancelled executed"

    [ "$(ls -A "$FILES_DIR")" ] && echo "✓ Files remain in recycle bin"
    [ "$(wc -l < "$METADATA_FILE")" -gt 1 ] && echo "✓ metadata.db unchanged"

}

# ===========================
# Test: Search Exact Filename
# ===========================
test_search_exact() {
    echo "=== Test: Search Exact Filename ==="
    setup

    echo "apple content" > "$TEST_DIR/apple.txt"
    $SCRIPT delete "$TEST_DIR/apple.txt"

    OUTPUT=$($SCRIPT search apple.txt)
    assert_success "Search for exact file 'apple.txt'"
    echo "$OUTPUT" | grep -q "apple.txt" && echo "✓ Found apple.txt"

}

# ===========================
# Test: Search Non-existing File
# ===========================
test_search_none() {
    echo "=== Test: Search Non-existing File ==="
    setup

    OUTPUT=$($SCRIPT search "orange")
    assert_success "Search for non-existing file 'orange'"
    echo "$OUTPUT" | grep -q "No matches found" && echo "✓ Correctly reported no matches"

}

# ===========================
# Test: Auto cleanup
# ===========================
test_auto_cleanup() {
    echo "=== Test: Auto Cleanup ==="
    setup

    echo "old file" > "$TEST_DIR/old.txt"
    echo "recent file" > "$TEST_DIR/recent.txt"
    $SCRIPT delete "$TEST_DIR/old.txt"
    $SCRIPT delete "$TEST_DIR/recent.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"
    CONFIG_FILE="$HOME/.recycle_bin/config"
    RECYCLE_BIN_DIR="$HOME/.recycle_bin"

    echo "RETENTION_DAYS=7" > "$CONFIG_FILE"

    OLD_ID=$($SCRIPT list | grep "old.txt" | awk '{print $1}')
    RECENT_ID=$($SCRIPT list | grep "recent.txt" | awk '{print $1}')

    OLD_DATE=$(date -d "10 days ago" '+%Y-%m-%d %H:%M:%S')
    RECENT_DATE=$(date -d "2 days ago" '+%Y-%m-%d %H:%M:%S')
    sed -i "s|${OLD_ID},old.txt,.*|${OLD_ID},old.txt,${FILES_DIR}/${OLD_ID},${OLD_DATE},0B|" "$METADATA_FILE"
    sed -i "s|${RECENT_ID},recent.txt,.*|${RECENT_ID},recent.txt,${FILES_DIR}/${RECENT_ID},${RECENT_DATE},0B|" "$METADATA_FILE"

    OUTPUT=$($SCRIPT cleanup)
    assert_success "Auto cleanup executed"

    [ ! -f "$FILES_DIR/$OLD_ID" ] && echo "✓ Old file removed"
    [ -f "$FILES_DIR/$RECENT_ID" ] && echo "✓ Recent file kept"

    grep -q "$OLD_ID" "$METADATA_FILE" || echo "✓ Old file removed from metadata"
    grep -q "$RECENT_ID" "$METADATA_FILE" && echo "✓ Recent file still in metadata"

    grep -q "permanently deleted: old.txt" "$RECYCLE_BIN_DIR/recyclebin.log" && echo "✓ Log updated for old file"
}

# ===========================
# Test: Check quota
# ===========================
test_check_quota() {
    echo "=== Test: Check Quota ==="
    setup

    dd if=/dev/zero of="$TEST_DIR/large_file.txt" bs=1M count=1 &> /dev/null
    $SCRIPT delete "$TEST_DIR/large_file.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"
    CONFIG_FILE="$HOME/.recycle_bin/config"
    RECYCLE_BIN_DIR="$HOME/.recycle_bin"

    echo "MAX_SIZE_MB=0" > "$CONFIG_FILE"

    OUTPUT=$($SCRIPT quota)
    assert_success "Check quota above limit triggers auto_cleanup"
    echo "$OUTPUT" | grep -q "WARNING: quota exceeded" && echo "✓ Warning printed"
    echo "$OUTPUT" | grep -q "Triggering auto_cleanup" && echo "✓ auto_cleanup triggered"

}

# ===========================
# Test: Show Statistics Dashboard
# ===========================
test_show_statistics() {
    echo "=== Test: Show Statistics Dashboard ==="
    setup

    echo "file1 content" > "$TEST_DIR/file1.txt"
    echo "file2 content" > "$TEST_DIR/file2.txt"
    mkdir -p "$TEST_DIR/dir1"
    echo "file3 content" > "$TEST_DIR/dir1/file3.txt"

    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/dir1"

    OUTPUT=$($SCRIPT stats)
    assert_success "Show statistics executed"

    echo "$OUTPUT" | grep -q "Total items: 4" && echo "✓ Total items reported correctly"

    echo "$OUTPUT" | grep -q "Total storage used:" && echo "✓ Total storage displayed"

    echo "$OUTPUT" | grep -q "Files:" && echo "✓ Files count displayed"
    echo "$OUTPUT" | grep -q "Directories:" && echo "✓ Directories count displayed"

    echo "$OUTPUT" | grep -q "Oldest item:" && echo "✓ Oldest item displayed"
    echo "$OUTPUT" | grep -q "Newest item:" && echo "✓ Newest item displayed"

    echo "$OUTPUT" | grep -q "Average file size:" && echo "✓ Average file size displayed"
}

# ===========================
# Test: Preview File 
# ===========================
test_preview_file() {
    echo "=== Test: Preview File ==="
    setup

    TEXT_FILE="$TEST_DIR/sample.txt"
    mkdir -p "$TEST_DIR"
    for i in $(seq 1 15); do
        echo "Line $i" >> "$TEXT_FILE"
    done
    $SCRIPT delete "$TEXT_FILE"
    TEXT_ID=$($SCRIPT list | grep "sample.txt" | awk '{print $1}')

    OUTPUT_TEXT=$($SCRIPT preview "$TEXT_ID")
    assert_success "Preview text file executed"
    LINES_COUNT=$(echo "$OUTPUT_TEXT" | wc -l)
    if [ "$LINES_COUNT" -eq 11 ]; then
        echo "✓ Text file preview shows first 10 lines"
    else
        echo "✗ Text file preview failed; expected 10 lines, got $LINES_COUNT"
    fi

    BIN_FILE="$TEST_DIR/sample.bin"
    dd if=/dev/urandom of="$BIN_FILE" bs=1K count=1 &> /dev/null
    $SCRIPT delete "$BIN_FILE"
    BIN_ID=$($SCRIPT list | grep "sample.bin" | awk '{print $1}')

    OUTPUT_BIN=$($SCRIPT preview "$BIN_ID")
    assert_success "Preview binary file executed"
    echo "$OUTPUT_BIN" | grep -q "File type information:" && echo "✓ Binary file preview shows file type info" || \
        echo "✗ Binary file preview failed; file type info missing"

}

# === Edge Cases ===

# ===========================
# Test: Delete non existing file
# ===========================
test_delete_non_existing_file() {
    echo "=== Test: Delete Non-Existing File ==="
    setup
    NON_EXIST="$TEST_DIR/file_does_not_exist.txt"
    $SCRIPT delete "$NON_EXIST"
    assert_success "Non-existing file deletion handled correctly"
}

# ===========================
# Test: Delete file with no permissions
# ===========================
test_delete_file_no_permissions() {
    echo "=== Test: Delete File Without Permissions ==="
    setup
    echo "restricted content" > "$TEST_DIR/restricted.txt"
    chmod 400 "$TEST_DIR/restricted.txt"
    $SCRIPT delete "$TEST_DIR/restricted.txt"
    assert_success "File with insufficient permissions not deleted"
    chmod 644 "$TEST_DIR/restricted.txt"
}

# ===========================
# Test: Restore When Original Filename Exists
# ===========================
test_restore_filename_collision() {
    echo "=== Test: Restore File With Existing Filename ==="
    setup
    mkdir -p "$TEST_DIR"

    echo "existing content" > "$TEST_DIR/restore_test.txt"

    echo "new content" > "$TEST_DIR/restore_test.txt"
    $SCRIPT delete "$TEST_DIR/restore_test.txt"

    ID=$($SCRIPT list | grep "restore_test" | awk '{print $1}')
    $SCRIPT restore "$ID"
    assert_success "Restore file with filename collision executed"

    if [ -f "$TEST_DIR/restore_test.txt" ]; then
        echo "✓ File restored despite name collision"
    else
        echo "✗ File not restored due to existing filename"
        
    fi
}

# ===========================
# Test: Restore Non-Existent ID
# ===========================
test_restore_invalid_id() {
    echo "=== Test: Restore Non-Existent ID ==="
    setup
    FAKE_ID="99999"
    $SCRIPT restore "$FAKE_ID" 2>/dev/null
    assert_fail "Restore non-existent ID correctly failed"

}

# ===========================
# Test: Delete file with spaces
# ===========================
test_delete_file_with_spaces() {
    echo "=== Test: Delete File with Spaces ==="
    setup
    echo "data with spaces" > "$TEST_DIR/file with spaces.txt"
    $SCRIPT delete "$TEST_DIR/file with spaces.txt"
    assert_success "Delete file with spaces"
    [ ! -f "$TEST_DIR/file with spaces.txt" ] && echo "✓ File with spaces removed"
}

# ===========================
# Test: Delete File with Special Characters
# ===========================
test_delete_special_characters() {
    echo "=== Test: Delete File With Special Characters ==="
    setup
    SPECIAL_FILE="$TEST_DIR/special_!@#\$%^&*().txt"
    echo "special content" > "$SPECIAL_FILE"
    $SCRIPT delete "$SPECIAL_FILE"
    assert_success "Delete file with special characters"
    [ ! -f "$SPECIAL_FILE" ] && echo "✓ File with special characters removed"
}

# ===========================
# Test: Delete and Restore Very Long Filename
# ===========================
test_delete_long_filename() {
    echo "=== Test: Delete File With Very Long Filename ==="
    setup

    # Generate a very long filename (255 characters)
    LONG_NAME=$(printf 'a%.0s' {1..251})".txt"
    LONG_FILE="$TEST_DIR/$LONG_NAME"

    # Create the file
    echo "long file content" > "$LONG_FILE"

    # Delete it
    $SCRIPT delete "$LONG_FILE"
    assert_success "Delete file with very long filename"

    [ ! -f "$LONG_FILE" ] && echo "✓ File with very long filename removed"
}

# ===========================
# Test: Delete Very Large File
# ===========================
test_delete_large_file() {
    echo "=== Test: Delete File Larger Than 100MB ==="
    setup

    LARGE_FILE="$TEST_DIR/large_file.bin"

    dd if=/dev/zero of="$LARGE_FILE" bs=1M count=150 &> /dev/null

    # Delete it
    $SCRIPT delete "$LARGE_FILE"
    assert_success "Delete very large file (>100MB)"

    [ ! -f "$LARGE_FILE" ] && echo "✓ Large file moved to recycle bin"
}

# ===========================
# Test: Delete Symbolic Link
# ===========================
test_delete_symlink() {
    echo "=== Test: Delete Symbolic Link ==="
    setup

    TARGET_FILE="$TEST_DIR/target.txt"
    echo "real content" > "$TARGET_FILE"

    SYMLINK_FILE="$TEST_DIR/link_to_target.txt"
    ln -s "$TARGET_FILE" "$SYMLINK_FILE"

    $SCRIPT delete "$SYMLINK_FILE"
    assert_success "Delete symbolic link"

    [ ! -L "$SYMLINK_FILE" ] && echo "✓ Symlink removed"
    [ -f "$TARGET_FILE" ] && echo "✓ Target file still exists"
}

# ===========================
# Test: Delete Hidden File
# ===========================
test_delete_hidden_file() {
    echo "=== Test: Delete Hidden File ==="
    setup

    HIDDEN_FILE="$TEST_DIR/.hiddenfile"
    echo "secret content" > "$HIDDEN_FILE"

    # Delete
    $SCRIPT delete "$HIDDEN_FILE"
    assert_success "Delete hidden file"
    [ ! -f "$HIDDEN_FILE" ] && echo "✓ Hidden file moved to recycle bin"
}

# ===========================
# Test: Delete Files from Different Directories
# ===========================
test_delete_files_multiple_dirs() {
    echo "=== Test: Delete Files from Multiple Directories ==="
    setup

    mkdir -p "$TEST_DIR/dir1" "$TEST_DIR/dir2"
    echo "content1" > "$TEST_DIR/dir1/file1.txt"
    echo "content2" > "$TEST_DIR/dir2/file2.txt"

    $SCRIPT delete "$TEST_DIR/dir1/file1.txt" "$TEST_DIR/dir2/file2.txt"
    assert_success "Delete files from different directories"

    [ ! -f "$TEST_DIR/dir1/file1.txt" ] && echo "✓ file1.txt moved"
    [ ! -f "$TEST_DIR/dir2/file2.txt" ] && echo "✓ file2.txt moved"
}

# === Error Handling ===

# ===========================
# Test: Invalid command line arguments
# ===========================
test_invalid_command_line_arguments() {
    echo "=== Test: Invalid Command Line Arguments ==="
    setup
    $SCRIPT foobar 2>/dev/null
    assert_fail "Invalid command handled"
}

# ===========================
# Test: Restore Without Providing ID
# ===========================
test_restore_no_id() {
    echo "=== Test: Restore Without ID ==="
    setup
    $SCRIPT restore 2>/dev/null
    assert_fail "Restore without ID correctly failed"

}

# ===========================
# Test: Delete recycle bin itself
# ===========================
test_delete_recycle_bin_itself() {
    echo "=== Test: Attempt to Delete Recycle Bin Itself ==="
    setup
    RECYCLE_DIR="$HOME/.recycle_bin"
    mkdir -p "$RECYCLE_DIR/files"
    touch "$RECYCLE_DIR/metadata.db"
    $SCRIPT delete "$RECYCLE_DIR"
    assert_success "Recycle bin protected from deletion"
    [ -d "$RECYCLE_DIR" ] && echo "✓ Recycle bin directory still exists"
}

# === Performance ===

# ===========================
# Test: Delete 100+ Files
# ===========================
test_delete_many_files() {
    echo "=== Test: Delete 100+ Files ==="
    setup

    for i in $(seq 1 100); do
        echo "data $i" > "$TEST_DIR/file_$i.txt"
    done

    $SCRIPT delete "$TEST_DIR"/file_*.txt
    assert_success "Delete 100+ files"

    for i in $(seq 1 100); do
        [ ! -f "$TEST_DIR/file_$i.txt" ] || echo "✗ file_$i.txt not deleted"
    done
    echo "✓ All 100+ files deleted"
}

# ===========================
# Test: List Recycle Bin With 100+ Items
# ===========================
test_list_many_items() {
    echo "=== Test: List 100+ Recycle Bin Items ==="
    setup

    # Create and delete 100 files
    for i in $(seq 1 100); do
        echo "data $i" > "$TEST_DIR/file_$i.txt"
        $SCRIPT delete "$TEST_DIR/file_$i.txt"
    done

    OUTPUT=$($SCRIPT list)
    assert_success "List recycle bin with 100+ items"

    # Check that all 100 files appear
    for i in $(seq 1 100); do
        echo "$OUTPUT" | grep -q "file_$i.txt" || echo "✗ file_$i.txt missing from list"
    done
    echo "✓ All 100+ items listed"
}

# ===========================
# Test: Search In Large Metadata File
# ===========================
test_search_large_metadata() {
    echo "=== Test: Search In Large Metadata File ==="
    setup

    # Create 100 files and delete them
    for i in $(seq 1 100); do
        echo "data $i" > "$TEST_DIR/file_$i.txt"
        $SCRIPT delete "$TEST_DIR/file_$i.txt"
    done

    # Search for a specific file
    OUTPUT=$($SCRIPT search "file_50.txt")
    assert_success "Search large metadata for file_50.txt"
    echo "$OUTPUT" | grep -q "file_50.txt" && echo "✓ Found file_50.txt"
}

# Run all tests
echo "========================================="
echo " Recycle Bin Test Suite"
echo "========================================="

#Basic Functionality
test_initialization
test_delete_single_file
test_delete_multiple_files
test_delete_empty_directory
test_delete_directory_recursive
test_list_empty_bin
test_list_non_empty_bin
test_restore_normal_file
test_restore_missing_path
test_empty_force
test_empty_confirm_yes
test_empty_confirm_no
test_search_exact
test_search_none
test_auto_cleanup
test_check_quota
test_show_statistics
test_preview_file

#Edge Cases
test_delete_non_existing_file
test_delete_file_no_permissions
test_restore_filename_collision
test_restore_invalid_id
test_delete_file_with_spaces
test_delete_special_characters
test_delete_long_filename
test_delete_large_file
test_delete_symlink
test_delete_hidden_file
test_delete_files_multiple_dirs

#Error handling
test_invalid_command_line_arguments
test_restore_no_id
test_delete_recycle_bin_itself

#Performance tests 
#UNCOMMENT IF YOU WANT TO TEST PERFORMANCE
#test_delete_many_files
#test_list_many_items
#test_search_large_metadata

teardown
echo "========================================="
echo "Results: $PASS passed, $FAIL failed"
echo "========================================="
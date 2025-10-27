#!/bin/bash
# Test Suite for Recycle Bin System
SCRIPT="./recycle_bin.sh"
TEST_DIR="test_data"
PASS=0
FAIL=0
# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'
# Test Helper Functions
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

# Test Cases
test_initialization() {
    echo "=== Test: Initialization ==="
    setup
    $SCRIPT help > /dev/null
    assert_success "Initialize recycle bin"
    [ -d ~/.recycle_bin ] && echo "✓ Directory created"
    [ -f ~/.recycle_bin/metadata.db ] && echo "✓ Metadata file created"
}

test_delete_file() {
    echo "=== Test: Delete File ==="
    setup
    echo "test content" > "$TEST_DIR/test.txt"
    $SCRIPT delete "$TEST_DIR/test.txt"
    assert_success "Delete existing file"
    [ ! -f "$TEST_DIR/test.txt" ] && echo "✓ File removed from original
    location"
}

test_list_empty() {
    echo "=== Test: List Empty Bin ==="
    setup
    $SCRIPT list | grep -q "empty"
    assert_success "List empty recycle bin"
}

test_list_not_empty() {
    echo "=== Test: List Non-Empty Bin ==="
    setup

    echo "content" > "$TEST_DIR/file1.txt"
    echo "another content" > "$TEST_DIR/file2.txt"


    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"


    OUTPUT=$($SCRIPT list)
    $SCRIPT list

    assert_success "List non-empty recycle bin"

    if echo "$OUTPUT" | grep -q "file1.txt" && echo "$OUTPUT" | grep -q "file2.txt"; then
        echo "✓ Both file1.txt and file2.txt appear in recycle bin list"
    fi
}

test_restore_file() {
    echo "=== Test: Restore File ==="
    setup
    echo "test" > "$TEST_DIR/restore_test.txt"
    $SCRIPT delete "$TEST_DIR/restore_test.txt"
    # Get file ID from list
    ID=$($SCRIPT list | grep "restore_test" | awk '{print $1}')
    $SCRIPT restore "$ID"
    assert_success "Restore file"
    [ -f "$TEST_DIR/restore_test.txt" ] && echo "✓ File restored"
}

test_empty_recyclebin() {
    echo "=== Test: Empty Recycle Bin ==="
    setup

    # Criar arquivos e enviar para a recycle bin
    echo "file1 content" > "$TEST_DIR/file1.txt"
    echo "file2 content" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"

    # 1. Teste --force (sem confirmação)
    $SCRIPT empty --force
    assert_success "Empty recycle bin with --force"
    [ ! "$(ls -A "$FILES_DIR")" ] && echo "✓ Files permanently deleted from recycle bin"
    [ "$(wc -l < "$METADATA_FILE")" -eq 1 ] && echo "✓ metadata.db cleared except header"

    # Recriar arquivos para próximo teste
    echo "file1 content" > "$TEST_DIR/file1.txt"
    echo "file2 content" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"

    # 2. Teste com confirmação 'y'
    echo "y" | $SCRIPT empty
    assert_success "Empty recycle bin with confirmation 'y'"
    [ ! "$(ls -A "$FILES_DIR")" ] && echo "✓ Files permanently deleted from recycle bin after confirmation 'y'"
    [ "$(wc -l < "$METADATA_FILE")" -eq 1 ] && echo "✓ metadata.db cleared except header"

    # 3. Teste com confirmação 'n' (cancelamento)
    echo "file1 content" > "$TEST_DIR/file1.txt"
    echo "file2 content" > "$TEST_DIR/file2.txt"
    $SCRIPT delete "$TEST_DIR/file1.txt"
    $SCRIPT delete "$TEST_DIR/file2.txt"
    echo "n" | $SCRIPT empty
    assert_success "Empty recycle bin cancelled with 'n'"
    [ "$(ls -A "$FILES_DIR")" ] && echo "✓ Files remain in recycle bin after cancelling"
    [ "$(wc -l < "$METADATA_FILE")" -gt 1 ] && echo "✓ metadata.db unchanged after cancelling"

}

test_search_recycled() {
    echo "=== Test: Search Recycled ==="
    setup

    # Criar arquivos e enviar para recycle bin
    echo "apple content" > "$TEST_DIR/apple.txt"
    echo "banana content" > "$TEST_DIR/banana.txt"
    echo "cherry content" > "$TEST_DIR/Cherry.txt"
    $SCRIPT delete "$TEST_DIR/apple.txt"
    $SCRIPT delete "$TEST_DIR/banana.txt"
    $SCRIPT delete "$TEST_DIR/Cherry.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"

    # 1. Pesquisa exata
    OUTPUT=$($SCRIPT search apple.txt)
    assert_success "Search for exact file 'apple.txt'"
    echo "$OUTPUT" | grep -q "apple.txt" && echo "✓ Found apple.txt"

    # 2. Pesquisa parcial (wildcard)
    OUTPUT=$($SCRIPT search "ban")
    assert_success "Search for partial pattern 'ban'"
    echo "$OUTPUT" | grep -q "banana.txt" && echo "✓ Found banana.txt with partial match"

    # 3. Pesquisa sem resultados
    OUTPUT=$($SCRIPT search "orange")
    assert_success "Search for non-existing file 'orange'"
    echo "$OUTPUT" | grep -q "No matches found" && echo "✓ Correctly reported no matches"

    # 4. Pesquisa ignorando maiúsculas/minúsculas
    OUTPUT=$($SCRIPT search -i "cherry")
    assert_success "Case-insensitive search for 'cherry'"
    echo "$OUTPUT" | grep -q "Cherry.txt" && echo "✓ Found Cherry.txt ignoring case"

    # 5. Sem padrão fornecido
    OUTPUT=$($SCRIPT search)
    assert_success "Search called with no pattern"
    echo "$OUTPUT" | grep -q "No search pattern provided" && echo "✓ Correctly handled empty search pattern"

}

test_auto_cleanup() {
    echo "=== Test: Auto Cleanup ==="
    setup
    # Criar arquivos e enviar para recycle bin com datas simuladas
    echo "old file" > "$TEST_DIR/old.txt"
    echo "recent file" > "$TEST_DIR/recent.txt"
    $SCRIPT delete "$TEST_DIR/old.txt"
    $SCRIPT delete "$TEST_DIR/recent.txt"

    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"
    CONFIG_FILE="$HOME/.recycle_bin/config"
    RECYCLE_BIN_DIR="$HOME/.recycle_bin"

    # Criar config com RETENTION_DAYS=7
    echo "RETENTION_DAYS=7" > "$CONFIG_FILE"

    # Alterar a data de 'old.txt' para 10 dias atrás
    OLD_ID=$($SCRIPT list | grep "old.txt" | awk '{print $1}')
    RECENT_ID=$($SCRIPT list | grep "recent.txt" | awk '{print $1}')

    # Manipular metadata.db para datas simuladas
    OLD_DATE=$(date -d "10 days ago" '+%Y-%m-%d %H:%M:%S')
    RECENT_DATE=$(date -d "2 days ago" '+%Y-%m-%d %H:%M:%S')
    sed -i "s|${OLD_ID},old.txt,.*|${OLD_ID},old.txt,${FILES_DIR}/${OLD_ID},${OLD_DATE},0B|" "$METADATA_FILE"
    sed -i "s|${RECENT_ID},recent.txt,.*|${RECENT_ID},recent.txt,${FILES_DIR}/${RECENT_ID},${RECENT_DATE},0B|" "$METADATA_FILE"


    # 1. Executar auto cleanup
    OUTPUT=$($SCRIPT cleanup)
    assert_success "Auto cleanup executed"

    # Verificar que o arquivo antigo foi removido
    [ ! -f "$FILES_DIR/$OLD_ID" ] && echo "✓ Old file removed"
    [ -f "$FILES_DIR/$RECENT_ID" ] && echo "✓ Recent file kept"

    # Verificar metadata.db
    grep -q "$OLD_ID" "$METADATA_FILE" || echo "✓ Old file removed from metadata"
    grep -q "$RECENT_ID" "$METADATA_FILE" && echo "✓ Recent file still in metadata"

    # Verificar log
    grep -q "permanently deleted: old.txt" "$RECYCLE_BIN_DIR/recyclebin.log" && echo "✓ Log updated for old file"
}

test_check_quota() {
    echo "=== Test: Check Quota ==="
    setup

    # Criar arquivos pequenos (simulação)
    echo "small file" > "$TEST_DIR/file1.txt"
    echo "small file" > "$TEST_DIR/file2.txt"

    $SCRIPT delete "$TEST_DIR/file1.txt" "$TEST_DIR/file2.txt"
    FILES_DIR="$HOME/.recycle_bin/files"
    METADATA_FILE="$HOME/.recycle_bin/metadata.db"
    CONFIG_FILE="$HOME/.recycle_bin/config"
    RECYCLE_BIN_DIR="$HOME/.recycle_bin"


    # 1. Config com MAX_SIZE_MB=100 (uso abaixo do limite)
    echo "MAX_SIZE_MB=100" > "$CONFIG_FILE"

    OUTPUT=$($SCRIPT quota)
    assert_success "Check quota below limit"
    echo "$OUTPUT" | grep -q "Recycle bin usage" && echo "✓ Usage printed correctly"

    # 2. Config com MAX_SIZE_MB=0 (forçar quota excedida)
    echo "MAX_SIZE_MB=0" > "$CONFIG_FILE"

    # Criar arquivo grande fictício
    dd if=/dev/zero of="$TEST_DIR/large_file.txt" bs=1M count=1 &> /dev/null
    $SCRIPT delete "$TEST_DIR/large_file.txt"

    OUTPUT=$($SCRIPT quota)
    assert_success "Check quota above limit triggers auto_cleanup"
    echo "$OUTPUT" | grep -q "WARNING: quota exceeded" && echo "✓ Warning printed"
    echo "$OUTPUT" | grep -q "Triggering auto_cleanup" && echo "✓ auto_cleanup triggered"

}


# Run all tests
echo "========================================="
echo " Recycle Bin Test Suite"
echo "========================================="
test_initialization
test_delete_file
test_list_empty
test_list_not_empty
test_restore_file
test_empty_recyclebin
test_search_recycled
test_auto_cleanup
test_check_quota
# Add more test functions here
teardown
echo "========================================="
echo "Results: $PASS passed, $FAIL failed"
echo "========================================="
[ $FAIL -eq 0 ] && exit 0 || exit 1
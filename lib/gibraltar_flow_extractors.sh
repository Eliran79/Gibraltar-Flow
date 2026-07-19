#!/bin/bash

# Gibraltar Gibraltar-Flow - Function/Class Name Extractors Module
# Extracts function and class names from both parse trees and source files

# Extract actual function/class names from parse tree
extract_function_names() {
    local parse_tree_file="$1"
    local lang="$2"

    case "$lang" in
        "rust")
            # Extract Rust function names
            grep -A2 "function_item" "$parse_tree_file" | grep "name: (identifier" | \
            while read -r line; do
                # Extract the coordinate range [line, col] - [line, col]
                coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                if [ -n "$coords" ]; then
                    # Extract start line and column
                    start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                    start_col=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\2/')
                    # Extract actual function name from source file using line/col info
                    actual_line=$((start_line + 1))  # tree-sitter uses 0-based indexing
                    func_name=$(sed -n "${actual_line}p" "$TARGET_FILE" | cut -c$((start_col + 1))- | sed 's/fn \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/')
                    echo "$func_name"
                fi
            done
            ;;
        "python")
            # Extract Python function and class names
            {
                grep -A2 "function_definition" "$parse_tree_file" | grep "name: (identifier"
                grep -A2 "class_definition" "$parse_tree_file" | grep "name: (identifier"
            } | while read -r line; do
                coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                if [ -n "$coords" ]; then
                    start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                    start_col=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\2/')
                    actual_line=$((start_line + 1))
                    name=$(sed -n "${actual_line}p" "$TARGET_FILE" | cut -c$((start_col + 1))- | sed 's/[^a-zA-Z0-9_].*//')
                    echo "$name"
                fi
            done
            ;;
        "javascript"|"typescript")
            # Extract JS/TS function and class names
            {
                grep -A2 "function_declaration" "$parse_tree_file" | grep "name: (identifier"
                grep -A2 "class_declaration" "$parse_tree_file" | grep "name: (identifier"
                grep -A2 "method_definition" "$parse_tree_file" | grep "name: (property_identifier"
            } | while read -r line; do
                coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                if [ -n "$coords" ]; then
                    start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                    start_col=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\2/')
                    actual_line=$((start_line + 1))
                    name=$(sed -n "${actual_line}p" "$TARGET_FILE" | cut -c$((start_col + 1))- | sed 's/[^a-zA-Z0-9_$].*//')
                    echo "$name"
                fi
            done
            ;;
        *)
            # Generic name extraction - try to find common patterns
            grep -o "name: ([a-zA-Z_]*identifier[^)]*)" "$parse_tree_file" | head -10 | \
            while read -r line; do
                echo "${line#*identifier}" | sed 's/[^a-zA-Z0-9_].*//' | head -c 20
            done
            ;;
    esac
}

# Extract actual function names from source file using line numbers
extract_names_from_source() {
    local source_file="$1"
    local lang="$2"

    case "$lang" in
        "rust")
            grep -n "^fn " "$source_file" | sed 's/.*fn \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/' | head -10
            ;;
        "python")
            {
                grep -n "^def " "$source_file" | sed 's/.*def \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/'
                grep -n "^class " "$source_file" | sed 's/.*class \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/'
            } | head -10
            ;;
        "javascript"|"typescript")
            {
                grep -n "function " "$source_file" | sed 's/.*function \([a-zA-Z_$][a-zA-Z0-9_$]*\).*/\1/'
                grep -n "class " "$source_file" | sed 's/.*class \([a-zA-Z_$][a-zA-Z0-9_$]*\).*/\1/'
            } | head -10
            ;;
        "go")
            grep -n "^func " "$source_file" | sed 's/.*func \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/' | head -10
            ;;
        "java"|"csharp")
            {
                grep -n "public.*class " "$source_file" | sed 's/.*class \([a-zA-Z_][a-zA-Z0-9_]*\).*/\1/'
                grep -n "public.*void\|public.*[a-zA-Z].*(\"" "$source_file" | sed 's/.*[[:space:]]\([a-zA-Z_][a-zA-Z0-9_]*\)(.*/\1/'
            } | head -10
            ;;
        *)
            echo "main"
            echo "init"
            echo "process"
            ;;
    esac
}

# Extract function parameters with types (enhanced version)
extract_function_parameters() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/parameters_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Extracting function parameters for $lang..." >&2

    echo "=== FUNCTION PARAMETERS ANALYSIS ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    case "$lang" in
        "rust")
            # Extract Rust function parameters with types
            grep -A10 "function_item" "$parse_tree_file" | \
            grep -A5 "parameters" | head -20 | while IFS= read -r line; do
                if echo "$line" | grep -q "identifier.*\[[0-9]\+"; then
                    local coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                    if [ -n "$coords" ]; then
                        local start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                        local actual_line=$((start_line + 1))
                        local param_context=$(sed -n "${actual_line}p" "$TARGET_FILE")
                        echo "  Parameter context: $param_context" >> "$output_file"
                    fi
                fi
            done
            ;;
        "python")
            # Extract Python function parameters
            grep -A5 "function_definition" "$parse_tree_file" | \
            grep -A3 "parameters" | head -15 | while IFS= read -r line; do
                if echo "$line" | grep -q "identifier"; then
                    echo "  Python parameter found" >> "$output_file"
                fi
            done
            ;;
        "typescript")
            # TypeScript with type annotations
            grep -A10 "function_declaration\|method_definition" "$parse_tree_file" | \
            grep -A5 "formal_parameters" | head -20 | while IFS= read -r line; do
                if echo "$line" | grep -q "type_annotation"; then
                    echo "  TypeScript typed parameter found" >> "$output_file"
                fi
            done
            ;;
        *)
            echo "  Parameter extraction not yet implemented for $lang" >> "$output_file"
            ;;
    esac

    log_success "Parameters analysis saved: $output_file" >&2
    echo "$output_file"
}

# Extract return types from function signatures
extract_return_types() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/return_types_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Extracting return types for $lang..." >&2

    echo "=== RETURN TYPE ANALYSIS ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    case "$lang" in
        "rust")
            # Extract Rust return types
            grep -A5 "function_item" "$parse_tree_file" | \
            while IFS= read -r line; do
                if echo "$line" | grep -q "type:"; then
                    local type_info=$(echo "$line" | sed 's/.*type: (\([^)]*\)).*/\1/')
                    echo "  Return type: $type_info" >> "$output_file"
                fi
            done
            ;;
        "typescript")
            # TypeScript return type annotations
            grep -A5 "function_declaration" "$parse_tree_file" | \
            grep "type_annotation" | head -10 | while IFS= read -r line; do
                echo "  TypeScript return type annotation found" >> "$output_file"
            done
            ;;
        "go")
            # Go return types
            grep -A3 "function_declaration" "$parse_tree_file" | \
            grep "parameter_list" | tail -5 | while IFS= read -r line; do
                echo "  Go return type found" >> "$output_file"
            done
            ;;
        *)
            echo "  Return type extraction not yet implemented for $lang" >> "$output_file"
            ;;
    esac

    log_success "Return types analysis saved: $output_file" >&2
    echo "$output_file"
}

# Detect async/await patterns in functions
detect_async_await_patterns() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/async_patterns_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Detecting async/await patterns for $lang..." >&2

    echo "=== ASYNC/AWAIT PATTERNS ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    case "$lang" in
        "rust")
            echo "=== RUST ASYNC ANALYSIS ===" >> "$output_file"

            # Find async functions
            grep -n "async fn" "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local func_sig=$(echo "$line" | cut -d: -f2-)
                echo "  Async function at line $line_num: $func_sig" >> "$output_file"
            done

            # Find .await calls
            grep -n "\.await" "$TARGET_FILE" | head -10 | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local await_context=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Await call at line $line_num: $await_context" >> "$output_file"
            done
            ;;
        "python")
            echo "=== PYTHON ASYNC ANALYSIS ===" >> "$output_file"

            # Find async functions
            grep -n "async def" "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local func_sig=$(echo "$line" | cut -d: -f2-)
                echo "  Async function at line $line_num: $func_sig" >> "$output_file"
            done

            # Find await calls
            grep -n "await " "$TARGET_FILE" | head -10 | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local await_context=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Await call at line $line_num: $await_context" >> "$output_file"
            done
            ;;
        "javascript"|"typescript")
            echo "=== JS/TS ASYNC ANALYSIS ===" >> "$output_file"

            # Find async functions
            grep -n "async " "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local func_sig=$(echo "$line" | cut -d: -f2-)
                echo "  Async function at line $line_num: $func_sig" >> "$output_file"
            done

            # Find await calls
            grep -n "await " "$TARGET_FILE" | head -10 | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local await_context=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Await call at line $line_num: $await_context" >> "$output_file"
            done

            # Find Promise usage
            grep -n "Promise\|then\|catch" "$TARGET_FILE" | head -10 | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local promise_context=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Promise usage at line $line_num: $promise_context" >> "$output_file"
            done
            ;;
        *)
            echo "  Async/await analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac

    log_success "Async patterns analysis saved: $output_file" >&2
    echo "$output_file"
}

# Enhanced cross-module dependency detection
detect_cross_module_dependencies() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/dependencies_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Detecting cross-module dependencies for $lang..." >&2

    echo "=== CROSS-MODULE DEPENDENCIES ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    case "$lang" in
        "rust")
            echo "=== RUST DEPENDENCIES ===" >> "$output_file"

            # Find use statements
            grep -n "use " "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local use_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Use statement at line $line_num: $use_stmt" >> "$output_file"
            done

            # Find extern crate
            grep -n "extern crate" "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local extern_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  External crate at line $line_num: $extern_stmt" >> "$output_file"
            done
            ;;
        "python")
            echo "=== PYTHON DEPENDENCIES ===" >> "$output_file"

            # Find import statements
            grep -n "^import \|^from .* import" "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local import_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Import at line $line_num: $import_stmt" >> "$output_file"
            done
            ;;
        "javascript"|"typescript")
            echo "=== JS/TS DEPENDENCIES ===" >> "$output_file"

            # Find import statements
            grep -n "import " "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local import_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Import at line $line_num: $import_stmt" >> "$output_file"
            done

            # Find require statements
            grep -n "require(" "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local require_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Require at line $line_num: $require_stmt" >> "$output_file"
            done
            ;;
        "go")
            echo "=== GO DEPENDENCIES ===" >> "$output_file"

            # Find import statements
            grep -n "import " "$TARGET_FILE" | while IFS= read -r line; do
                local line_num=$(echo "$line" | cut -d: -f1)
                local import_stmt=$(echo "$line" | cut -d: -f2- | sed 's/^[[:space:]]*//')
                echo "  Import at line $line_num: $import_stmt" >> "$output_file"
            done
            ;;
        *)
            echo "  Dependency analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac

    log_success "Dependencies analysis saved: $output_file" >&2
    echo "$output_file"
}
#!/bin/bash

# Gibraltar Gibraltar-Flow - Tree-Sitter Parser Module
# Core parsing and structure extraction functions

# Generate parse tree
generate_full_parse_tree() {
    local output_file="$OUTPUT_DIR/full_parse_tree_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"
    local target_file_path="$(realpath "$TARGET_FILE")"
    log_info "Generating full parse tree for $DETECTED_LANG..." >&2

    cd "$FULL_GRAMMAR_PATH"
    tree-sitter parse "$target_file_path" > "$output_file"
    cd - > /dev/null

    log_success "Full parse tree saved: $output_file" >&2
    echo "$output_file"
}

# Extract language-specific constructs
extract_language_constructs() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/constructs_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"

    log_info "Extracting $DETECTED_LANG language constructs..." >&2

    echo "=== $DETECTED_LANG LANGUAGE STRUCTURE ANALYSIS ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $DETECTED_LANG" >> "$output_file"
    echo "Elements: $SYNTAX_ELEMENTS" >> "$output_file"
    echo "" >> "$output_file"

    # Extract each syntax element type
    IFS=',' read -ra ELEMENTS <<< "$SYNTAX_ELEMENTS"
    for element in "${ELEMENTS[@]}"; do
        echo "=== $element ===" >> "$output_file"
        if grep -q "$element" "$parse_tree_file"; then
            grep -n "$element" "$parse_tree_file" | head -20 >> "$output_file"
        else
            echo "No $element found" >> "$output_file"
        fi
        echo "" >> "$output_file"
    done

    log_success "Language constructs saved: $output_file" >&2
    echo "$output_file"
}

# Extract control flow (language-agnostic patterns)
extract_control_flow() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/control_flow_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"

    log_info "Extracting control flow structures..." >&2

    echo "=== CONTROL FLOW ANALYSIS ($DETECTED_LANG) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    # Common control flow patterns across languages
    local patterns=("if" "for" "while" "loop" "match" "switch" "try" "catch" "when" "case")

    for pattern in "${patterns[@]}"; do
        echo "=== ${pattern}_* ===" >> "$output_file"
        grep -i "${pattern}_" "$parse_tree_file" | head -10 >> "$output_file" 2>/dev/null || echo "No ${pattern} patterns found" >> "$output_file"
        echo "" >> "$output_file"
    done

    log_success "Control flow analysis saved: $output_file" >&2
    echo "$output_file"
}

# Analyze async/await patterns for supported languages
analyze_async_patterns() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== ASYNC/AWAIT ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            local async_functions=$(grep -c "async" "$parse_tree_file" 2>/dev/null || echo "0")
            local await_calls=$(grep -c "\.await" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "Async functions: $async_functions" >> "$output_file"
            echo "Await calls: $await_calls" >> "$output_file"
            ;;
        "python")
            local async_functions=$(grep -c "async def" "$TARGET_FILE" 2>/dev/null || echo "0")
            local await_calls=$(grep -c "await " "$TARGET_FILE" 2>/dev/null || echo "0")
            echo "Async functions: $async_functions" >> "$output_file"
            echo "Await calls: $await_calls" >> "$output_file"
            ;;
        "javascript"|"typescript")
            local async_functions=$(grep -c "async " "$TARGET_FILE" 2>/dev/null || echo "0")
            local await_calls=$(grep -c "await " "$TARGET_FILE" 2>/dev/null || echo "0")
            local promises=$(grep -c "Promise\|then\|catch" "$TARGET_FILE" 2>/dev/null || echo "0")
            echo "Async functions: $async_functions" >> "$output_file"
            echo "Await calls: $await_calls" >> "$output_file"
            echo "Promise usage: $promises" >> "$output_file"
            ;;
        *)
            echo "Async analysis not available for $lang" >> "$output_file"
            ;;
    esac
    echo "" >> "$output_file"
}

# Analyze memory management patterns
analyze_memory_patterns() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== MEMORY MANAGEMENT ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            local box_usage=$(grep -c "Box::" "$TARGET_FILE" 2>/dev/null || echo "0")
            local rc_usage=$(grep -c "Rc::" "$TARGET_FILE" 2>/dev/null || echo "0")
            local arc_usage=$(grep -c "Arc::" "$TARGET_FILE" 2>/dev/null || echo "0")
            local ref_usage=$(grep -c "&" "$TARGET_FILE" 2>/dev/null || echo "0")
            local mut_usage=$(grep -c "&mut" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Box allocations: $box_usage" >> "$output_file"
            echo "Reference counting (Rc): $rc_usage" >> "$output_file"
            echo "Atomic reference counting (Arc): $arc_usage" >> "$output_file"
            echo "Immutable references: $ref_usage" >> "$output_file"
            echo "Mutable references: $mut_usage" >> "$output_file"
            ;;
        "c"|"cpp")
            local malloc_usage=$(grep -c "malloc\|calloc\|realloc" "$TARGET_FILE" 2>/dev/null || echo "0")
            local free_usage=$(grep -c "free" "$TARGET_FILE" 2>/dev/null || echo "0")
            local new_usage=$(grep -c "new " "$TARGET_FILE" 2>/dev/null || echo "0")
            local delete_usage=$(grep -c "delete" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Dynamic allocations (malloc family): $malloc_usage" >> "$output_file"
            echo "Free calls: $free_usage" >> "$output_file"
            echo "New operations: $new_usage" >> "$output_file"
            echo "Delete operations: $delete_usage" >> "$output_file"
            ;;
        "go")
            local make_usage=$(grep -c "make(" "$TARGET_FILE" 2>/dev/null || echo "0")
            local new_usage=$(grep -c "new(" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Make calls: $make_usage" >> "$output_file"
            echo "New calls: $new_usage" >> "$output_file"
            ;;
        *)
            echo "Memory analysis not available for $lang" >> "$output_file"
            ;;
    esac
    echo "" >> "$output_file"
}

# Enhanced variable scope analysis
analyze_variable_scope() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/scope_analysis_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Analyzing variable scope for $lang..." >&2

    echo "=== VARIABLE SCOPE ANALYSIS ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    case "$lang" in
        "rust")
            echo "=== RUST SCOPE ANALYSIS ===" >> "$output_file"
            local let_bindings=$(grep -c "let " "$TARGET_FILE" 2>/dev/null || echo "0")
            local mut_bindings=$(grep -c "let mut" "$TARGET_FILE" 2>/dev/null || echo "0")
            local static_vars=$(grep -c "static " "$TARGET_FILE" 2>/dev/null || echo "0")
            local const_vars=$(grep -c "const " "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Let bindings: $let_bindings" >> "$output_file"
            echo "Mutable bindings: $mut_bindings" >> "$output_file"
            echo "Static variables: $static_vars" >> "$output_file"
            echo "Constants: $const_vars" >> "$output_file"
            ;;
        "python")
            echo "=== PYTHON SCOPE ANALYSIS ===" >> "$output_file"
            local global_vars=$(grep -c "global " "$TARGET_FILE" 2>/dev/null || echo "0")
            local nonlocal_vars=$(grep -c "nonlocal " "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Global declarations: $global_vars" >> "$output_file"
            echo "Nonlocal declarations: $nonlocal_vars" >> "$output_file"
            ;;
        "javascript"|"typescript")
            echo "=== JS/TS SCOPE ANALYSIS ===" >> "$output_file"
            local var_declarations=$(grep -c "var " "$TARGET_FILE" 2>/dev/null || echo "0")
            local let_declarations=$(grep -c "let " "$TARGET_FILE" 2>/dev/null || echo "0")
            local const_declarations=$(grep -c "const " "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Var declarations: $var_declarations" >> "$output_file"
            echo "Let declarations: $let_declarations" >> "$output_file"
            echo "Const declarations: $const_declarations" >> "$output_file"
            ;;
        *)
            echo "Scope analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac

    log_success "Scope analysis saved: $output_file" >&2
    echo "$output_file"
}

# Generate summary with language-specific metrics
generate_summary() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/summary_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"

    log_info "Generating summary report..." >&2

    echo "=== CODE STRUCTURE SUMMARY ($DETECTED_LANG) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $DETECTED_LANG" >> "$output_file"
    echo "Parse tree size: $(wc -l < "$parse_tree_file") lines" >> "$output_file"
    echo "" >> "$output_file"

    # Count language-specific elements
    echo "=== LANGUAGE-SPECIFIC ELEMENTS ===" >> "$output_file"
    IFS=',' read -ra ELEMENTS <<< "$SYNTAX_ELEMENTS"
    for element in "${ELEMENTS[@]}"; do
        count=$(grep -c "$element" "$parse_tree_file" 2>/dev/null || echo "0")
        echo "$element: $count" >> "$output_file"
    done
    echo "" >> "$output_file"

    # Enhanced complexity indicators
    echo "=== COMPLEXITY INDICATORS ===" >> "$output_file"
    echo "Total expressions: $(grep -c "_expression" "$parse_tree_file" 2>/dev/null || echo "0")" >> "$output_file"
    echo "Total statements: $(grep -c "_statement" "$parse_tree_file" 2>/dev/null || echo "0")" >> "$output_file"
    echo "Nested depth (max indentation): $(grep -o '^[[:space:]]*' "$parse_tree_file" | wc -L)" >> "$output_file"
    echo "Comments: $(grep -c "comment" "$parse_tree_file" 2>/dev/null || echo "0")" >> "$output_file"

    # Add new enhanced metrics
    if command -v calculate_cyclomatic_complexity >/dev/null 2>&1; then
        local cyclomatic=$(calculate_cyclomatic_complexity "$parse_tree_file" "$DETECTED_LANG")
        local complexity_rating=$(get_complexity_rating "$cyclomatic")
        echo "Cyclomatic complexity: $cyclomatic ($complexity_rating)" >> "$output_file"
    fi

    echo "" >> "$output_file"

    # Add async/await analysis
    analyze_async_patterns "$parse_tree_file" "$DETECTED_LANG" "$output_file"

    # Add memory management analysis
    analyze_memory_patterns "$parse_tree_file" "$DETECTED_LANG" "$output_file"

    log_success "Summary report saved: $output_file" >&2
    echo "$output_file"
}
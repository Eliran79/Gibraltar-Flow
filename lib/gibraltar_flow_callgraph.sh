#!/bin/bash

# Gibraltar Gibraltar-Flow - Call Graph Generation Module
# Advanced function call hierarchy and dependency analysis

# Build function call graph from parse tree
build_call_graph() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/callgraph_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Building call graph for $lang..." >&2

    echo "=== FUNCTION CALL GRAPH ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $lang" >> "$output_file"
    echo "" >> "$output_file"

    # Extract functions and their calls
    extract_function_definitions "$parse_tree_file" "$lang" "$output_file"
    echo "" >> "$output_file"

    extract_function_calls "$parse_tree_file" "$lang" "$output_file"
    echo "" >> "$output_file"

    build_dependency_graph "$parse_tree_file" "$lang" "$output_file"
    echo "" >> "$output_file"

    analyze_call_depth "$parse_tree_file" "$lang" "$output_file"

    log_success "Call graph saved: $output_file" >&2
    echo "$output_file"
}

# Extract function definitions with parameters and return types
extract_function_definitions() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== FUNCTION DEFINITIONS ===" >> "$output_file"

    case "$lang" in
        "rust")
            # Extract Rust function signatures
            grep -A5 "function_item" "$parse_tree_file" | while IFS= read -r line; do
                if echo "$line" | grep -q "name: (identifier"; then
                    local coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                    if [ -n "$coords" ]; then
                        local start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                        local actual_line=$((start_line + 1))
                        local func_sig=$(sed -n "${actual_line}p" "$TARGET_FILE")
                        echo "  $func_sig" >> "$output_file"
                    fi
                fi
            done
            ;;
        "python")
            # Extract Python function signatures
            grep -A3 "function_definition" "$parse_tree_file" | while IFS= read -r line; do
                if echo "$line" | grep -q "name: (identifier"; then
                    local coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                    if [ -n "$coords" ]; then
                        local start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                        local actual_line=$((start_line + 1))
                        local func_sig=$(sed -n "${actual_line}p" "$TARGET_FILE")
                        echo "  $func_sig" >> "$output_file"
                    fi
                fi
            done
            ;;
        "javascript"|"typescript")
            # Extract JS/TS function signatures
            {
                grep -A3 "function_declaration" "$parse_tree_file"
                grep -A3 "method_definition" "$parse_tree_file"
            } | while IFS= read -r line; do
                if echo "$line" | grep -q "name: (identifier\|property_identifier"; then
                    local coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                    if [ -n "$coords" ]; then
                        local start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                        local actual_line=$((start_line + 1))
                        local func_sig=$(sed -n "${actual_line}p" "$TARGET_FILE")
                        echo "  $func_sig" >> "$output_file"
                    fi
                fi
            done
            ;;
        "go")
            # Extract Go function signatures
            grep -A3 "function_declaration\|method_declaration" "$parse_tree_file" | while IFS= read -r line; do
                if echo "$line" | grep -q "name: (identifier"; then
                    local coords=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')
                    if [ -n "$coords" ]; then
                        local start_line=$(echo "$coords" | sed 's/.*\[\([0-9]\+\), \([0-9]\+\)\].*/\1/')
                        local actual_line=$((start_line + 1))
                        local func_sig=$(sed -n "${actual_line}p" "$TARGET_FILE")
                        echo "  $func_sig" >> "$output_file"
                    fi
                fi
            done
            ;;
        *)
            # Generic function extraction
            local functions=($(extract_names_from_source "$TARGET_FILE" "$lang"))
            for func in "${functions[@]}"; do
                echo "  $func()" >> "$output_file"
            done
            ;;
    esac
}

# Extract function calls and their contexts
extract_function_calls() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== FUNCTION CALLS ===" >> "$output_file"

    case "$lang" in
        "rust")
            # Extract Rust function calls
            grep -n "call_expression" "$parse_tree_file" | head -20 | while IFS= read -r line; do
                local line_num=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\]' | head -1 | sed 's/\[\([0-9]\+\).*/\1/')
                if [ -n "$line_num" ]; then
                    local actual_line=$((line_num + 1))
                    local call_context=$(sed -n "${actual_line}p" "$TARGET_FILE" | sed 's/^[[:space:]]*//')
                    echo "  Line $actual_line: $call_context" >> "$output_file"
                fi
            done
            ;;
        "python")
            # Extract Python function calls
            grep -n "call" "$parse_tree_file" | head -20 | while IFS= read -r line; do
                local line_num=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\]' | head -1 | sed 's/\[\([0-9]\+\).*/\1/')
                if [ -n "$line_num" ]; then
                    local actual_line=$((line_num + 1))
                    local call_context=$(sed -n "${actual_line}p" "$TARGET_FILE" | sed 's/^[[:space:]]*//')
                    echo "  Line $actual_line: $call_context" >> "$output_file"
                fi
            done
            ;;
        "javascript"|"typescript")
            # Extract JS/TS function calls
            grep -n "call_expression" "$parse_tree_file" | head -20 | while IFS= read -r line; do
                local line_num=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\]' | head -1 | sed 's/\[\([0-9]\+\).*/\1/')
                if [ -n "$line_num" ]; then
                    local actual_line=$((line_num + 1))
                    local call_context=$(sed -n "${actual_line}p" "$TARGET_FILE" | sed 's/^[[:space:]]*//')
                    echo "  Line $actual_line: $call_context" >> "$output_file"
                fi
            done
            ;;
        *)
            # Generic call extraction
            echo "  Generic call analysis for $lang" >> "$output_file"
            ;;
    esac
}

# Build visual dependency graph
build_dependency_graph() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== DEPENDENCY GRAPH ===" >> "$output_file"

    # Get function names
    local functions=($(extract_names_from_source "$TARGET_FILE" "$lang"))
    local func_count=${#functions[@]}

    if [ "$func_count" -eq 0 ]; then
        echo "  No functions detected for dependency analysis" >> "$output_file"
        return
    fi

    echo "  Functions detected: $func_count" >> "$output_file"
    echo "" >> "$output_file"

    # Create a simple dependency visualization
    for i in $(seq 0 $((func_count - 1))); do
        local func="${functions[i]}"
        echo "  $func()" >> "$output_file"

        # Check if this function appears to call others (simple heuristic)
        local calls_found=0
        for j in $(seq 0 $((func_count - 1))); do
            if [ "$i" -ne "$j" ]; then
                local other_func="${functions[j]}"
                # Simple check: does the function name appear in the source after this function?
                local func_line=$(grep -n "fn $func\|def $func\|function $func" "$TARGET_FILE" | head -1 | cut -d: -f1)
                if [ -n "$func_line" ]; then
                    local calls_other=$(tail -n +$((func_line + 1)) "$TARGET_FILE" | head -20 | grep -c "$other_func" 2>/dev/null || echo "0")
                    if [ "$calls_other" -gt 0 ]; then
                        echo "    ├─→ calls $other_func()" >> "$output_file"
                        calls_found=1
                    fi
                fi
            fi
        done

        if [ "$calls_found" -eq 0 ]; then
            echo "    └─→ (leaf function)" >> "$output_file"
        fi
        echo "" >> "$output_file"
    done
}

# Analyze call depth and potential recursion
analyze_call_depth() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== CALL DEPTH ANALYSIS ===" >> "$output_file"

    local total_calls=$(grep -c "call" "$parse_tree_file" 2>/dev/null || echo "0")
    local functions=($(extract_names_from_source "$TARGET_FILE" "$lang"))
    local func_count=${#functions[@]}

    echo "  Total function calls: $total_calls" >> "$output_file"
    echo "  Total functions: $func_count" >> "$output_file"

    if [ "$func_count" -gt 0 ]; then
        local avg_calls_per_func=$((total_calls / func_count))
        echo "  Average calls per function: $avg_calls_per_func" >> "$output_file"
    fi

    # Estimate maximum call depth (very basic heuristic)
    local max_nesting=$(calculate_max_nesting_depth "$parse_tree_file")
    local estimated_max_depth=$((max_nesting / 3))  # Rough estimate
    echo "  Estimated maximum call depth: $estimated_max_depth" >> "$output_file"

    # Check for potential recursion patterns
    echo "" >> "$output_file"
    echo "  RECURSION ANALYSIS:" >> "$output_file"
    local potential_recursion=0

    for func in "${functions[@]}"; do
        # Simple check: does function name appear multiple times after its definition?
        local func_occurrences=$(grep -c "$func" "$TARGET_FILE" 2>/dev/null || echo "0")
        if [ "$func_occurrences" -gt 2 ]; then  # Definition + at least 2 calls
            echo "    Potential recursion in: $func() (appears $func_occurrences times)" >> "$output_file"
            potential_recursion=1
        fi
    done

    if [ "$potential_recursion" -eq 0 ]; then
        echo "    No obvious recursive patterns detected" >> "$output_file"
    fi
}

# Generate call graph with parameter types (enhanced version)
generate_enhanced_call_graph() {
    local parse_tree_file="$1"
    local lang="$2"
    local constructs_file="$3"
    local output_file="$OUTPUT_DIR/enhanced_callgraph_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Generating enhanced call graph with type information..." >&2

    echo "=== ENHANCED CALL GRAPH WITH TYPES ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $lang" >> "$output_file"
    echo "" >> "$output_file"

    # Build the basic call graph first
    build_call_graph "$parse_tree_file" "$lang" "/tmp/basic_callgraph.txt"

    # Add type information
    extract_parameter_types "$parse_tree_file" "$lang" "$output_file"
    echo "" >> "$output_file"

    extract_return_types "$parse_tree_file" "$lang" "$output_file"
    echo "" >> "$output_file"

    analyze_cross_module_dependencies "$parse_tree_file" "$lang" "$output_file"

    # Clean up temporary file
    rm -f "/tmp/basic_callgraph.txt" 2>/dev/null

    log_success "Enhanced call graph saved: $output_file" >&2
    echo "$output_file"
}

# Extract parameter types from function signatures
extract_parameter_types() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== PARAMETER TYPE ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            # Rust has explicit type annotations
            grep -A10 "function_item" "$parse_tree_file" | grep -A5 "parameters" | \
            grep "type:" | head -10 | while IFS= read -r line; do
                local type_info=$(echo "$line" | sed 's/.*type: (\([^)]*\)).*/\1/')
                echo "  Parameter type: $type_info" >> "$output_file"
            done
            ;;
        "typescript")
            # TypeScript has type annotations
            grep -A10 "function_declaration\|method_definition" "$parse_tree_file" | \
            grep "type_annotation" | head -10 | while IFS= read -r line; do
                echo "  TypeScript parameter with type annotation" >> "$output_file"
            done
            ;;
        "go")
            # Go has type information
            grep -A10 "function_declaration" "$parse_tree_file" | \
            grep "parameter_list" | head -5 | while IFS= read -r line; do
                echo "  Go parameter list found" >> "$output_file"
            done
            ;;
        *)
            echo "  Parameter type analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac
}

# Extract return types from function signatures
extract_return_types() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== RETURN TYPE ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            # Look for return type annotations
            grep -A5 "function_item" "$parse_tree_file" | \
            grep -o "-> [^{]*" | head -10 | while IFS= read -r line; do
                echo "  Return type: $line" >> "$output_file"
            done
            ;;
        "typescript")
            # TypeScript return type annotations
            grep -A5 "function_declaration" "$parse_tree_file" | \
            grep "type_annotation" | head -5 | while IFS= read -r line; do
                echo "  TypeScript return type annotation found" >> "$output_file"
            done
            ;;
        "go")
            # Go return types
            grep -A5 "function_declaration" "$parse_tree_file" | \
            grep "parameter_list" | head -5 | while IFS= read -r line; do
                echo "  Go return type specification found" >> "$output_file"
            done
            ;;
        *)
            echo "  Return type analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac
}

# Analyze cross-module dependencies
analyze_cross_module_dependencies() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== CROSS-MODULE DEPENDENCIES ===" >> "$output_file"

    case "$lang" in
        "rust")
            local imports=$(grep -c "use_declaration\|extern_crate_declaration" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "  External dependencies: $imports" >> "$output_file"

            # List some actual import statements
            grep -A2 "use_declaration" "$parse_tree_file" | head -10 | \
            grep "crate_" | while IFS= read -r line; do
                echo "    External crate usage detected" >> "$output_file"
            done
            ;;
        "python")
            local imports=$(grep -c "import_statement\|import_from_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "  Import statements: $imports" >> "$output_file"
            ;;
        "javascript"|"typescript")
            local imports=$(grep -c "import_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "  Import statements: $imports" >> "$output_file"
            ;;
        "go")
            local imports=$(grep -c "import_declaration" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "  Import declarations: $imports" >> "$output_file"
            ;;
        *)
            echo "  Cross-module analysis not yet implemented for $lang" >> "$output_file"
            ;;
    esac
}
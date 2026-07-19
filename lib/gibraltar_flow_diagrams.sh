#!/bin/bash

# Gibraltar Gibraltar-Flow - Flow Diagram Generation Module
# Language-specific flow diagram generators

# Generate enhanced flow diagram with complexity metrics and call graphs
generate_flow_diagram() {
    local constructs_file="$1"
    local parse_tree_file="$2"  # Added parse tree parameter
    local output_file="$OUTPUT_DIR/flow_diagram_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"

    log_info "Generating enhanced flow diagram for $DETECTED_LANG..." >&2

    echo "=== ENHANCED $DETECTED_LANG FLOW DIAGRAM ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Based on tree-sitter analysis with complexity metrics" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $DETECTED_LANG" >> "$output_file"
    echo "" >> "$output_file"

    # Add complexity metrics header
    if command -v calculate_cyclomatic_complexity >/dev/null 2>&1; then
        local cyclomatic=$(calculate_cyclomatic_complexity "$parse_tree_file" "$DETECTED_LANG")
        local complexity_rating=$(get_complexity_rating "$cyclomatic")
        echo "Complexity: $cyclomatic ($complexity_rating)" >> "$output_file"
        echo "" >> "$output_file"
    fi

    # Language-specific flow diagram generation
    case "$DETECTED_LANG" in
        "rust")
            generate_rust_flow_diagram "$constructs_file" "$output_file"
            ;;
        "python")
            generate_python_flow_diagram "$constructs_file" "$output_file"
            ;;
        "javascript"|"typescript")
            generate_js_flow_diagram "$constructs_file" "$output_file"
            ;;
        "go")
            generate_go_flow_diagram "$constructs_file" "$output_file"
            ;;
        "java"|"csharp")
            generate_oop_flow_diagram "$constructs_file" "$output_file"
            ;;
        *)
            generate_generic_flow_diagram "$constructs_file" "$output_file"
            ;;
    esac

    # Add call graph section if available
    if [ -n "$parse_tree_file" ] && command -v build_call_graph >/dev/null 2>&1; then
        echo "" >> "$output_file"
        echo "=== CALL GRAPH INTEGRATION ===" >> "$output_file"
        local call_count=$(grep -c "call" "$parse_tree_file" 2>/dev/null || echo "0")
        echo "Total function calls detected: $call_count" >> "$output_file"
        echo "(See separate call graph analysis for details)" >> "$output_file"
    fi

    # Add error handling visualization
    add_error_handling_paths "$parse_tree_file" "$DETECTED_LANG" "$output_file"

    log_success "Enhanced flow diagram saved: $output_file" >&2
    echo "$output_file"
}

# Enhanced Rust-specific flow diagram with complexity metrics
generate_rust_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"
    local parse_tree_file="$3"  # Added optional parse tree parameter

    # Extract actual function names from source
    local func_names=($(extract_names_from_source "$TARGET_FILE" "rust"))

    # Start with main function
    echo "main()" >> "$output_file"
    echo "  |" >> "$output_file"

    # Add actual functions found in the code
    local func_count=${#func_names[@]}
    if [ $func_count -gt 1 ]; then
        for i in $(seq 1 $((func_count - 1))); do
            func_name="${func_names[i]}"
            if [ $i -eq $((func_count - 1)) ]; then
                echo "  └─→ ${func_name}()" >> "$output_file"
            else
                echo "  ├─→ ${func_name}()" >> "$output_file"
            fi

            # Add sub-details based on function names
            case "$func_name" in
                *"parse"*|*"read"*|*"load"*)
                    echo "  |   ├─→ File I/O operations" >> "$output_file"
                    echo "  |   └─→ Data parsing" >> "$output_file"
                    ;;
                *"build"*|*"tree"*|*"map"*)
                    echo "  |   └─→ Data structure construction" >> "$output_file"
                    ;;
                *"get"*|*"filter"*|*"extract"*)
                    echo "  |   └─→ Data filtering/extraction" >> "$output_file"
                    ;;
                *"detect"*|*"pattern"*|*"match"*)
                    echo "  |   ├─→ Pattern matching" >> "$output_file"
                    echo "  |   └─→ Classification logic" >> "$output_file"
                    ;;
                *"print"*|*"output"*|*"display"*)
                    echo "  |   └─→ Output formatting" >> "$output_file"
                    ;;
                *)
                    echo "  |   └─→ Processing logic" >> "$output_file"
                    ;;
            esac

            if [ $i -ne $((func_count - 1)) ]; then
                echo "  |" >> "$output_file"
            fi
        done
    else
        # Fallback if no functions found
        echo "  ├─→ Application initialization" >> "$output_file"
        echo "  ├─→ Core processing" >> "$output_file"
        echo "  └─→ Results output" >> "$output_file"
    fi
}

# Python-specific flow diagram
generate_python_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"

    # Extract actual function/class names from source
    local names=($(extract_names_from_source "$TARGET_FILE" "python"))

    # Check if there's a main function or just start with script execution
    if echo "${names[@]}" | grep -q "main"; then
        echo "main()" >> "$output_file"
    else
        echo "script_execution()" >> "$output_file"
    fi
    echo "  |" >> "$output_file"

    # Add actual functions/classes found
    local name_count=${#names[@]}
    if [ $name_count -gt 0 ]; then
        for i in $(seq 0 $((name_count - 1))); do
            name="${names[i]}"
            [ "$name" = "main" ] && continue  # Skip main since we already added it

            if [ $i -eq $((name_count - 1)) ]; then
                echo "  └─→ ${name}()" >> "$output_file"
            else
                echo "  ├─→ ${name}()" >> "$output_file"
            fi

            # Add contextual details
            case "$name" in
                *"Class"*|*"class"*)
                    echo "  |   ├─→ Object instantiation" >> "$output_file"
                    echo "  |   └─→ Method execution" >> "$output_file"
                    ;;
                *"init"*|*"setup"*)
                    echo "  |   └─→ Initialization logic" >> "$output_file"
                    ;;
                *"process"*|*"handle"*)
                    echo "  |   ├─→ Data processing" >> "$output_file"
                    echo "  |   └─→ Business logic" >> "$output_file"
                    ;;
                *"test"*|*"check"*)
                    echo "  |   └─→ Validation/testing" >> "$output_file"
                    ;;
                *)
                    echo "  |   └─→ Function logic" >> "$output_file"
                    ;;
            esac

            if [ $i -ne $((name_count - 1)) ] && [ "$name" != "main" ]; then
                echo "  |" >> "$output_file"
            fi
        done
    else
        echo "  └─→ Script completion" >> "$output_file"
    fi
}

# JavaScript/TypeScript flow diagram
generate_js_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"

    echo "application_start()" >> "$output_file"
    echo "  |" >> "$output_file"

    if grep -q "class_declaration" "$constructs_file"; then
        echo "  ├─→ Class instantiation" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    if grep -q "function_declaration" "$constructs_file"; then
        echo "  ├─→ Function calls" >> "$output_file"
        echo "  |   ├─→ Async operations" >> "$output_file"
        echo "  |   └─→ Promise handling" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    echo "  └─→ Event loop completion" >> "$output_file"
}

# Go-specific flow diagram
generate_go_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"

    echo "main()" >> "$output_file"
    echo "  |" >> "$output_file"

    if grep -q "function_declaration" "$constructs_file"; then
        echo "  ├─→ Goroutine management" >> "$output_file"
        echo "  |   ├─→ Channel operations" >> "$output_file"
        echo "  |   └─→ Concurrent processing" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    if grep -q "type_declaration" "$constructs_file"; then
        echo "  ├─→ Type system" >> "$output_file"
        echo "  |   └─→ Interface implementations" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    echo "  └─→ Program termination" >> "$output_file"
}

# OOP languages (Java, C#) flow diagram
generate_oop_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"

    echo "Application.main()" >> "$output_file"
    echo "  |" >> "$output_file"

    if grep -q "class_declaration" "$constructs_file"; then
        echo "  ├─→ Object instantiation" >> "$output_file"
        echo "  |   ├─→ Constructor calls" >> "$output_file"
        echo "  |   └─→ Dependency injection" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    if grep -q "method_declaration" "$constructs_file"; then
        echo "  ├─→ Method execution" >> "$output_file"
        echo "  |   ├─→ Polymorphic dispatch" >> "$output_file"
        echo "  |   └─→ Exception handling" >> "$output_file"
        echo "  |" >> "$output_file"
    fi

    echo "  └─→ Application shutdown" >> "$output_file"
}

# Enhanced generic flow diagram for other languages
generate_generic_flow_diagram() {
    local constructs_file="$1"
    local output_file="$2"
    local parse_tree_file="$3"  # Added optional parse tree parameter

    echo "program_start()" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ Initialization" >> "$output_file"
    echo "  |   └─→ Setup phase" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ Main processing" >> "$output_file"
    echo "  |   ├─→ Data input" >> "$output_file"
    echo "  |   ├─→ Core logic" >> "$output_file"
    echo "  |   └─→ Data output" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  └─→ Program termination" >> "$output_file"
}

# Add error handling path visualization
add_error_handling_paths() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "" >> "$output_file"
    echo "=== ERROR HANDLING PATHS ===" >> "$output_file"

    case "$lang" in
        "rust")
            local result_usage=$(grep -c "Result<" "$TARGET_FILE" 2>/dev/null || echo "0")
            local option_usage=$(grep -c "Option<" "$TARGET_FILE" 2>/dev/null || echo "0")
            local panic_usage=$(grep -c "panic!\|unwrap\|expect" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Result type usage: $result_usage" >> "$output_file"
            echo "Option type usage: $option_usage" >> "$output_file"
            echo "Panic-prone operations: $panic_usage" >> "$output_file"

            if [ "$result_usage" -gt 0 ] || [ "$option_usage" -gt 0 ]; then
                echo "" >> "$output_file"
                echo "Error Flow:" >> "$output_file"
                echo "  Success path → Normal execution" >> "$output_file"
                echo "  Error path → Result/Option handling" >> "$output_file"
            fi
            ;;
        "python")
            local try_blocks=$(grep -c "try:" "$TARGET_FILE" 2>/dev/null || echo "0")
            local except_blocks=$(grep -c "except" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Try blocks: $try_blocks" >> "$output_file"
            echo "Exception handlers: $except_blocks" >> "$output_file"

            if [ "$try_blocks" -gt 0 ]; then
                echo "" >> "$output_file"
                echo "Exception Flow:" >> "$output_file"
                echo "  Normal path → Try block execution" >> "$output_file"
                echo "  Exception path → Except block handling" >> "$output_file"
            fi
            ;;
        "javascript"|"typescript")
            local try_blocks=$(grep -c "try {" "$TARGET_FILE" 2>/dev/null || echo "0")
            local catch_blocks=$(grep -c "catch" "$TARGET_FILE" 2>/dev/null || echo "0")
            local promise_catches=$(grep -c "\.catch" "$TARGET_FILE" 2>/dev/null || echo "0")

            echo "Try blocks: $try_blocks" >> "$output_file"
            echo "Catch blocks: $catch_blocks" >> "$output_file"
            echo "Promise catches: $promise_catches" >> "$output_file"
            ;;
        *)
            echo "Error handling analysis not available for $lang" >> "$output_file"
            ;;
    esac
}

# Generate comprehensive enhanced diagram with all features
generate_comprehensive_diagram() {
    local constructs_file="$1"
    local parse_tree_file="$2"
    local output_file="$OUTPUT_DIR/comprehensive_diagram_${BASE_FILENAME_NO_EXT}_${DETECTED_LANG}_${TIMESTAMP}.txt"

    log_info "Generating comprehensive enhanced diagram..." >&2

    echo "=== COMPREHENSIVE CODE ANALYSIS DIAGRAM ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $DETECTED_LANG" >> "$output_file"
    echo "" >> "$output_file"

    # Include all analysis sections
    echo "╔══════════════════════════════════════╗" >> "$output_file"
    echo "║          COMPLEXITY METRICS          ║" >> "$output_file"
    echo "╚══════════════════════════════════════╝" >> "$output_file"

    if command -v calculate_cyclomatic_complexity >/dev/null 2>&1; then
        local cyclomatic=$(calculate_cyclomatic_complexity "$parse_tree_file" "$DETECTED_LANG")
        local cognitive=$(calculate_cognitive_complexity "$parse_tree_file" "$DETECTED_LANG")
        local max_nesting=$(calculate_max_nesting_depth "$parse_tree_file")
        local complexity_rating=$(get_complexity_rating "$cyclomatic")

        echo "Cyclomatic Complexity: $cyclomatic ($complexity_rating)" >> "$output_file"
        echo "Cognitive Complexity: $cognitive" >> "$output_file"
        echo "Maximum Nesting Depth: $max_nesting" >> "$output_file"
    fi

    echo "" >> "$output_file"
    echo "╔══════════════════════════════════════╗" >> "$output_file"
    echo "║            FLOW DIAGRAM              ║" >> "$output_file"
    echo "╚══════════════════════════════════════╝" >> "$output_file"

    # Generate the main flow diagram
    case "$DETECTED_LANG" in
        "rust")
            generate_rust_flow_diagram "$constructs_file" "$output_file" "$parse_tree_file"
            ;;
        "python")
            generate_python_flow_diagram "$constructs_file" "$output_file"
            ;;
        "javascript"|"typescript")
            generate_js_flow_diagram "$constructs_file" "$output_file"
            ;;
        "go")
            generate_go_flow_diagram "$constructs_file" "$output_file"
            ;;
        "java"|"csharp")
            generate_oop_flow_diagram "$constructs_file" "$output_file"
            ;;
        *)
            generate_generic_flow_diagram "$constructs_file" "$output_file"
            ;;
    esac

    # Add call graph summary
    echo "" >> "$output_file"
    echo "╔══════════════════════════════════════╗" >> "$output_file"
    echo "║           CALL GRAPH SUMMARY         ║" >> "$output_file"
    echo "╚══════════════════════════════════════╝" >> "$output_file"

    local total_calls=$(grep -c "call" "$parse_tree_file" 2>/dev/null || echo "0")
    local functions=($(extract_names_from_source "$TARGET_FILE" "$DETECTED_LANG"))
    echo "Total function calls: $total_calls" >> "$output_file"
    echo "Total functions: ${#functions[@]}" >> "$output_file"

    # Add error handling section
    add_error_handling_paths "$parse_tree_file" "$DETECTED_LANG" "$output_file"

    log_success "Comprehensive diagram saved: $output_file" >&2
    echo "$output_file"
}
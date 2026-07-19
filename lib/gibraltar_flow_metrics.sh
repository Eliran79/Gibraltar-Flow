#!/bin/bash

# Gibraltar Gibraltar-Flow - Complexity Metrics Module
# Advanced code complexity analysis and metrics calculation

# Calculate cyclomatic complexity from parse tree
calculate_cyclomatic_complexity() {
    local parse_tree_file="$1"
    local lang="$2"

    log_info "Calculating cyclomatic complexity for $lang..." >&2

    # Base complexity starts at 1 (linear flow)
    local complexity=1

    # Language-specific decision point patterns
    case "$lang" in
        "rust")
            # Rust control flow patterns
            local rust_patterns=$(grep -c "if_expression\|match_expression\|while_expression\|for_expression\|loop_expression" "$parse_tree_file" 2>/dev/null || echo "0")
            local rust_arms=$(grep -c "match_arm" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + rust_patterns + rust_arms))
            ;;
        "python")
            # Python control flow patterns
            local python_patterns=$(grep -c "if_statement\|while_statement\|for_statement\|try_statement\|except_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            local python_elif=$(grep -c "elif_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + python_patterns + python_elif))
            ;;
        "javascript"|"typescript")
            # JS/TS control flow patterns
            local js_patterns=$(grep -c "if_statement\|while_statement\|for_statement\|switch_statement\|try_statement\|catch_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            local js_cases=$(grep -c "case_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + js_patterns + js_cases))
            ;;
        "go")
            # Go control flow patterns
            local go_patterns=$(grep -c "if_statement\|for_statement\|switch_statement\|type_switch_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local go_cases=$(grep -c "case_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + go_patterns + go_cases))
            ;;
        "java"|"csharp")
            # Java/C# control flow patterns
            local java_patterns=$(grep -c "if_statement\|while_statement\|for_statement\|switch_expression\|try_statement\|catch_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + java_patterns))
            ;;
        *)
            # Generic patterns for other languages
            local generic_patterns=$(grep -c "_if\|_while\|_for\|_switch\|_try\|_catch" "$parse_tree_file" 2>/dev/null || echo "0")
            complexity=$((complexity + generic_patterns))
            ;;
    esac

    # Add logical operators that create decision points
    local logical_ops=$(grep -c "&&\|\|\|and\|or" "$parse_tree_file" 2>/dev/null || echo "0")
    complexity=$((complexity + logical_ops))

    echo "$complexity"
}

# Calculate cognitive complexity (more nuanced than cyclomatic)
calculate_cognitive_complexity() {
    local parse_tree_file="$1"
    local lang="$2"

    log_info "Calculating cognitive complexity for $lang..." >&2

    local cognitive_complexity=0
    local nesting_level=0

    # Basic control flow structures (weight: 1 + nesting level)
    local basic_structures=$(grep -c "if_\|while_\|for_\|switch_\|try_" "$parse_tree_file" 2>/dev/null || echo "0")
    cognitive_complexity=$((cognitive_complexity + basic_structures))

    # Nested structures get additional penalty
    local max_nesting=$(calculate_max_nesting_depth "$parse_tree_file")
    cognitive_complexity=$((cognitive_complexity + max_nesting * 2))

    # Recursion penalty
    local recursive_calls=$(detect_recursive_calls "$parse_tree_file" "$lang")
    cognitive_complexity=$((cognitive_complexity + recursive_calls * 2))

    echo "$cognitive_complexity"
}

# Calculate maximum nesting depth
calculate_max_nesting_depth() {
    local parse_tree_file="$1"

    # Count maximum indentation level in parse tree
    local max_depth=$(grep -o '^[[:space:]]*' "$parse_tree_file" | wc -L)

    # Convert spaces to logical nesting levels (assuming 2-4 spaces per level)
    max_depth=$((max_depth / 2))

    echo "$max_depth"
}

# Detect potential recursive calls
detect_recursive_calls() {
    local parse_tree_file="$1"
    local lang="$2"

    # This is a simplified heuristic - would need more sophisticated analysis for accuracy
    local function_calls=$(grep -c "call_expression\|function_call" "$parse_tree_file" 2>/dev/null || echo "0")
    local function_definitions=$(grep -c "function_\|method_" "$parse_tree_file" 2>/dev/null || echo "0")

    # If we have significantly more calls than definitions, likely some recursion
    if [ "$function_definitions" -gt 0 ] && [ "$function_calls" -gt $((function_definitions * 2)) ]; then
        echo "1"
    else
        echo "0"
    fi
}

# Count loops and analyze nesting
analyze_loop_structures() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== LOOP ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            local for_loops=$(grep -c "for_expression" "$parse_tree_file" 2>/dev/null || echo "0")
            local while_loops=$(grep -c "while_expression" "$parse_tree_file" 2>/dev/null || echo "0")
            local loop_loops=$(grep -c "loop_expression" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "For loops: $for_loops" >> "$output_file"
            echo "While loops: $while_loops" >> "$output_file"
            echo "Infinite loops: $loop_loops" >> "$output_file"
            ;;
        "python")
            local for_loops=$(grep -c "for_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local while_loops=$(grep -c "while_statement" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "For loops: $for_loops" >> "$output_file"
            echo "While loops: $while_loops" >> "$output_file"
            ;;
        "javascript"|"typescript")
            local for_loops=$(grep -c "for_statement\|for_in_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local while_loops=$(grep -c "while_statement\|do_statement" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "For loops: $for_loops" >> "$output_file"
            echo "While loops: $while_loops" >> "$output_file"
            ;;
        *)
            local total_loops=$(grep -c "_loop\|_for\|_while" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "Total loops: $total_loops" >> "$output_file"
            ;;
    esac

    echo "" >> "$output_file"
}

# Analyze conditional branches
analyze_conditional_branches() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$3"

    echo "=== CONDITIONAL ANALYSIS ===" >> "$output_file"

    case "$lang" in
        "rust")
            local if_expressions=$(grep -c "if_expression" "$parse_tree_file" 2>/dev/null || echo "0")
            local match_expressions=$(grep -c "match_expression" "$parse_tree_file" 2>/dev/null || echo "0")
            local match_arms=$(grep -c "match_arm" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "If expressions: $if_expressions" >> "$output_file"
            echo "Match expressions: $match_expressions" >> "$output_file"
            echo "Match arms: $match_arms" >> "$output_file"
            ;;
        "python")
            local if_statements=$(grep -c "if_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local elif_clauses=$(grep -c "elif_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            local else_clauses=$(grep -c "else_clause" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "If statements: $if_statements" >> "$output_file"
            echo "Elif clauses: $elif_clauses" >> "$output_file"
            echo "Else clauses: $else_clauses" >> "$output_file"
            ;;
        "javascript"|"typescript")
            local if_statements=$(grep -c "if_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local switch_statements=$(grep -c "switch_statement" "$parse_tree_file" 2>/dev/null || echo "0")
            local case_clauses=$(grep -c "case_clause" "$parse_tree_file" 2>/dev/null || echo "0")
            local ternary=$(grep -c "ternary_expression" "$parse_tree_file" 2>/dev/null || echo "0")

            echo "If statements: $if_statements" >> "$output_file"
            echo "Switch statements: $switch_statements" >> "$output_file"
            echo "Case clauses: $case_clauses" >> "$output_file"
            echo "Ternary operators: $ternary" >> "$output_file"
            ;;
        *)
            local conditionals=$(grep -c "_if\|_switch\|_case" "$parse_tree_file" 2>/dev/null || echo "0")
            echo "Total conditionals: $conditionals" >> "$output_file"
            ;;
    esac

    echo "" >> "$output_file"
}

# Generate comprehensive metrics report
generate_metrics_report() {
    local parse_tree_file="$1"
    local lang="$2"
    local output_file="$OUTPUT_DIR/metrics_${BASE_FILENAME_NO_EXT}_${lang}_${TIMESTAMP}.txt"

    log_info "Generating comprehensive metrics report..." >&2

    echo "=== CODE COMPLEXITY METRICS ($lang) ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Language: $lang" >> "$output_file"
    echo "" >> "$output_file"

    # Basic metrics
    local lines_in_parse_tree=$(wc -l < "$parse_tree_file")
    local source_lines=$(wc -l < "$TARGET_FILE")

    echo "=== BASIC METRICS ===" >> "$output_file"
    echo "Source lines of code: $source_lines" >> "$output_file"
    echo "Parse tree size: $lines_in_parse_tree lines" >> "$output_file"
    echo "" >> "$output_file"

    # Complexity metrics
    echo "=== COMPLEXITY METRICS ===" >> "$output_file"
    local cyclomatic=$(calculate_cyclomatic_complexity "$parse_tree_file" "$lang")
    local cognitive=$(calculate_cognitive_complexity "$parse_tree_file" "$lang")
    local max_nesting=$(calculate_max_nesting_depth "$parse_tree_file")

    echo "Cyclomatic complexity: $cyclomatic" >> "$output_file"
    echo "Cognitive complexity: $cognitive" >> "$output_file"
    echo "Maximum nesting depth: $max_nesting" >> "$output_file"
    echo "" >> "$output_file"

    # Detailed analysis
    analyze_loop_structures "$parse_tree_file" "$lang" "$output_file"
    analyze_conditional_branches "$parse_tree_file" "$lang" "$output_file"

    # Error handling analysis
    echo "=== ERROR HANDLING ===" >> "$output_file"
    local try_blocks=$(grep -c "try_\|catch_\|except_\|finally_" "$parse_tree_file" 2>/dev/null || echo "0")
    echo "Error handling blocks: $try_blocks" >> "$output_file"
    echo "" >> "$output_file"

    # Comment density
    echo "=== DOCUMENTATION ===" >> "$output_file"
    local comments=$(grep -c "comment" "$parse_tree_file" 2>/dev/null || echo "0")
    local comment_density=0
    if [ "$source_lines" -gt 0 ] && [ "$comments" -gt 0 ]; then
        comment_density=$((comments * 100 / source_lines))
    fi
    echo "Comments: $comments" >> "$output_file"
    echo "Comment density: ${comment_density}%" >> "$output_file"
    echo "" >> "$output_file"

    log_success "Metrics report saved: $output_file" >&2
    echo "$output_file"
}

# Calculate complexity rating (Simple/Moderate/Complex/Very Complex)
get_complexity_rating() {
    local cyclomatic="$1"

    if [ "$cyclomatic" -le 5 ]; then
        echo "Simple"
    elif [ "$cyclomatic" -le 10 ]; then
        echo "Moderate"
    elif [ "$cyclomatic" -le 20 ]; then
        echo "Complex"
    else
        echo "Very Complex"
    fi
}
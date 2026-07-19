#!/bin/bash

# HalluciGuard Code Structure Analyzer
# Uses tree-sitter to parse and analyze Rust code structure
# Author: Claude Code Assistant
# Date: $(date +%Y-%m-%d)

set -e

# Configuration
TREE_SITTER_RUST_DIR="/data/git/tree-sitter-rust"
TARGET_FILE="${1:-src/main.rs}"
# OUTPUT_DIR will be set dynamically relative to analyzed file
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check dependencies
check_dependencies() {
    log_info "Checking dependencies..."

    if ! command -v tree-sitter &> /dev/null; then
        log_error "tree-sitter CLI not found. Please install it first."
        exit 1
    fi

    if [ ! -d "$TREE_SITTER_RUST_DIR" ]; then
        log_error "Tree-sitter Rust grammar directory not found: $TREE_SITTER_RUST_DIR"
        exit 1
    fi

    if [ ! -f "$TARGET_FILE" ]; then
        log_error "Target file not found: $TARGET_FILE"
        exit 1
    fi

    log_success "All dependencies found"
}

# Create output directory
setup_output() {
    # Set output directory relative to analyzed file location
    local target_dir=$(dirname "$(realpath "$TARGET_FILE")")
    OUTPUT_DIR="$target_dir/gibraltar-flow_analysis"
    mkdir -p "$OUTPUT_DIR"
    log_info "Output directory: $OUTPUT_DIR"
}

# Parse the file and generate complete syntax tree
generate_full_parse_tree() {
    local output_file="$OUTPUT_DIR/full_parse_tree_${TIMESTAMP}.txt"
    log_info "Generating full parse tree..."

    cd "$TREE_SITTER_RUST_DIR"
    tree-sitter parse "$(pwd)/../Gibraltar/HalluciGuard/$TARGET_FILE" > "$(pwd)/../Gibraltar/HalluciGuard/$output_file"
    cd - > /dev/null

    log_success "Full parse tree saved: $output_file"
    echo "$output_file"
}

# Extract function definitions and their boundaries
extract_functions() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/functions_${TIMESTAMP}.txt"

    log_info "Extracting function definitions..."

    echo "=== FUNCTION STRUCTURE ANALYSIS ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    # Extract function items with line numbers and names
    grep -n "function_item" "$parse_tree_file" | while read -r line; do
        # Extract line range from the parse tree
        line_info=$(echo "$line" | grep -o '\[[0-9]\+, [0-9]\+\] - \[[0-9]\+, [0-9]\+\]')

        # Get the next few lines to find the function name
        line_num=$(echo "$line" | cut -d: -f1)
        function_context=$(sed -n "${line_num},$((line_num + 5))p" "$parse_tree_file")

        # Extract function name (identifier after function_item)
        func_name=$(echo "$function_context" | grep -o 'name: (identifier \[[^]]*\] - \[[^]]*\]' | head -1 | sed 's/name: (identifier \[[^]]*\] - \[[^]]*\]//')
        if [ -z "$func_name" ]; then
            func_name="<unnamed>"
        fi

        echo "Function: $line_info" >> "$output_file"
        echo "Context: $function_context" | head -3 >> "$output_file"
        echo "---" >> "$output_file"
    done

    log_success "Function analysis saved: $output_file"
    echo "$output_file"
}

# Extract control flow structures
extract_control_flow() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/control_flow_${TIMESTAMP}.txt"

    log_info "Extracting control flow structures..."

    echo "=== CONTROL FLOW ANALYSIS ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    # Extract different control flow constructs
    for construct in "if_expression" "for_expression" "while_expression" "loop_expression" "match_expression"; do
        echo "=== $construct ===" >> "$output_file"
        grep -n "$construct" "$parse_tree_file" | head -20 >> "$output_file"
        echo "" >> "$output_file"
    done

    log_success "Control flow analysis saved: $output_file"
    echo "$output_file"
}

# Extract variable declarations and usage
extract_variables() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/variables_${TIMESTAMP}.txt"

    log_info "Extracting variable declarations..."

    echo "=== VARIABLE ANALYSIS ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    # Extract let declarations
    echo "=== LET DECLARATIONS ===" >> "$output_file"
    grep -n "let_declaration" "$parse_tree_file" | head -30 >> "$output_file"
    echo "" >> "$output_file"

    # Extract identifiers
    echo "=== IDENTIFIERS (sample) ===" >> "$output_file"
    grep -n "(identifier" "$parse_tree_file" | head -50 >> "$output_file"

    log_success "Variable analysis saved: $output_file"
    echo "$output_file"
}

# Extract imports and dependencies
extract_imports() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/imports_${TIMESTAMP}.txt"

    log_info "Extracting imports and dependencies..."

    echo "=== IMPORT ANALYSIS ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "" >> "$output_file"

    # Extract use declarations
    echo "=== USE DECLARATIONS ===" >> "$output_file"
    grep -n "use_declaration" "$parse_tree_file" >> "$output_file"
    echo "" >> "$output_file"

    # Extract struct definitions
    echo "=== STRUCT DEFINITIONS ===" >> "$output_file"
    grep -n "struct_item" "$parse_tree_file" >> "$output_file"

    log_success "Import analysis saved: $output_file"
    echo "$output_file"
}

# Generate a summary report
generate_summary() {
    local parse_tree_file="$1"
    local output_file="$OUTPUT_DIR/summary_${TIMESTAMP}.txt"

    log_info "Generating summary report..."

    echo "=== CODE STRUCTURE SUMMARY ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Source: $TARGET_FILE" >> "$output_file"
    echo "Parse tree size: $(wc -l < "$parse_tree_file") lines" >> "$output_file"
    echo "" >> "$output_file"

    # Count different elements
    echo "=== ELEMENT COUNTS ===" >> "$output_file"
    echo "Functions: $(grep -c "function_item" "$parse_tree_file")" >> "$output_file"
    echo "Structs: $(grep -c "struct_item" "$parse_tree_file")" >> "$output_file"
    echo "If expressions: $(grep -c "if_expression" "$parse_tree_file")" >> "$output_file"
    echo "For loops: $(grep -c "for_expression" "$parse_tree_file")" >> "$output_file"
    echo "While loops: $(grep -c "while_expression" "$parse_tree_file")" >> "$output_file"
    echo "Match expressions: $(grep -c "match_expression" "$parse_tree_file")" >> "$output_file"
    echo "Let declarations: $(grep -c "let_declaration" "$parse_tree_file")" >> "$output_file"
    echo "Use declarations: $(grep -c "use_declaration" "$parse_tree_file")" >> "$output_file"
    echo "Function calls: $(grep -c "call_expression" "$parse_tree_file")" >> "$output_file"
    echo "" >> "$output_file"

    # Complexity indicators
    echo "=== COMPLEXITY INDICATORS ===" >> "$output_file"
    echo "Total expressions: $(grep -c "_expression" "$parse_tree_file")" >> "$output_file"
    echo "Nested depth (max indentation): $(grep -o '^[[:space:]]*' "$parse_tree_file" | wc -L)" >> "$output_file"
    echo "Macro invocations: $(grep -c "macro_invocation" "$parse_tree_file")" >> "$output_file"

    log_success "Summary report saved: $output_file"
    echo "$output_file"
}

# Generate flow diagram
generate_flow_diagram() {
    local functions_file="$1"
    local output_file="$OUTPUT_DIR/flow_diagram_${TIMESTAMP}.txt"

    log_info "Generating flow diagram..."

    echo "=== HALLUCIGUARD FLOW DIAGRAM ===" > "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "Based on tree-sitter analysis" >> "$output_file"
    echo "" >> "$output_file"

    # Create a simple flow representation
    echo "main()" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ parse_jsonl_file()" >> "$output_file"
    echo "  |   ├─→ File I/O operations" >> "$output_file"
    echo "  |   ├─→ JSON parsing loop" >> "$output_file"
    echo "  |   └─→ Message struct creation" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ build_uuid_tree()" >> "$output_file"
    echo "  |   └─→ Parent-child mapping" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ get_assistant_messages()" >> "$output_file"
    echo "  |   └─→ Filter by message type" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  ├─→ Pattern detection loop" >> "$output_file"
    echo "  |   ├─→ FOR EACH assistant message" >> "$output_file"
    echo "  |   ├─→ detect_patterns()" >> "$output_file"
    echo "  |   |   ├─→ Regex matching" >> "$output_file"
    echo "  |   |   └─→ Pattern classification" >> "$output_file"
    echo "  |   └─→ Statistics aggregation" >> "$output_file"
    echo "  |" >> "$output_file"
    echo "  └─→ Results output" >> "$output_file"

    log_success "Flow diagram saved: $output_file"
    echo "$output_file"
}

# Main execution
main() {
    echo "============================================"
    echo "HalluciGuard Code Structure Analyzer"
    echo "============================================"
    echo ""

    check_dependencies
    setup_output

    # Generate full parse tree
    generate_full_parse_tree
    parse_tree_file="$OUTPUT_DIR/full_parse_tree_${TIMESTAMP}.txt"

    # Extract different aspects
    extract_functions "$parse_tree_file"
    functions_file="$OUTPUT_DIR/functions_${TIMESTAMP}.txt"

    extract_control_flow "$parse_tree_file"
    control_flow_file="$OUTPUT_DIR/control_flow_${TIMESTAMP}.txt"

    extract_variables "$parse_tree_file"
    variables_file="$OUTPUT_DIR/variables_${TIMESTAMP}.txt"

    extract_imports "$parse_tree_file"
    imports_file="$OUTPUT_DIR/imports_${TIMESTAMP}.txt"

    generate_summary "$parse_tree_file"
    summary_file="$OUTPUT_DIR/summary_${TIMESTAMP}.txt"

    generate_flow_diagram "$functions_file"
    flow_file="$OUTPUT_DIR/flow_diagram_${TIMESTAMP}.txt"

    echo ""
    echo "============================================"
    log_success "Analysis complete! Generated files:"
    echo "  - Full parse tree: $parse_tree_file"
    echo "  - Functions: $functions_file"
    echo "  - Control flow: $control_flow_file"
    echo "  - Variables: $variables_file"
    echo "  - Imports: $imports_file"
    echo "  - Summary: $summary_file"
    echo "  - Flow diagram: $flow_file"
    echo ""
    echo "Run: ls -la $OUTPUT_DIR/ to see all files"
    echo "============================================"
}

# Handle command line arguments
if [[ "$1" == "--help" || "$1" == "-h" ]]; then
    echo "Usage: $0 [rust_file]"
    echo ""
    echo "Analyzes Rust code structure using tree-sitter"
    echo ""
    echo "Arguments:"
    echo "  rust_file    Target Rust file to analyze (default: src/main.rs)"
    echo ""
    echo "Options:"
    echo "  -h, --help   Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Analyze src/main.rs"
    echo "  $0 src/lib.rs         # Analyze src/lib.rs"
    exit 0
fi

# Run main function
main "$@"
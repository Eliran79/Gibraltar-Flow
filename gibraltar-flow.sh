#!/bin/bash

# Gibraltar Gibraltar-Flow - Multi-Language Code Structure Analyzer (Modular Version)
# Uses tree-sitter to parse and analyze code structure across multiple programming languages
# Author: Claude Code Assistant

set -e

# Get script directory for module loading
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load all modules
source "$SCRIPT_DIR/lib/gibraltar_flow_config.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_utils.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_parser.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_extractors.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_diagrams.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_metrics.sh"
source "$SCRIPT_DIR/lib/gibraltar_flow_callgraph.sh"

# Global variables for this session
TARGET_FILE="${1}"
DETECTED_LANG=""
LANG_CONFIG=""
GRAMMAR_DIR=""
SYNTAX_ELEMENTS=""
FULL_GRAMMAR_PATH=""
BASE_FILENAME=""
BASE_FILENAME_NO_EXT=""

# Check dependencies and auto-detect language
check_dependencies() {
    log_info "Checking dependencies..."

    if ! command -v tree-sitter &> /dev/null; then
        log_error "tree-sitter CLI not found. Please install it first."
        echo "Installation: npm install -g tree-sitter-cli"
        exit 1
    fi

    if [ -z "$TARGET_FILE" ]; then
        log_error "No target file specified."
        echo "Usage: $0 <file_to_analyze> [language]"
        exit 1
    fi

    if [ ! -f "$TARGET_FILE" ]; then
        log_error "Target file not found: $TARGET_FILE"
        exit 1
    fi

    # Auto-detect or use provided language
    if [ -z "$2" ]; then
        DETECTED_LANG=$(detect_language "$TARGET_FILE")
        log_language "Auto-detected language: $DETECTED_LANG"
    else
        DETECTED_LANG="$2"
        log_language "Using specified language: $DETECTED_LANG"
    fi

    if [ "$DETECTED_LANG" = "unknown" ]; then
        log_warning "Language could not be detected. Supported languages:"
        for lang in "${!LANGUAGE_CONFIG[@]}"; do
            config="${LANGUAGE_CONFIG[$lang]}"
            extensions=$(echo "$config" | cut -d':' -f3)
            echo "  $lang: $extensions"
        done
        exit 1
    fi

    # Get language configuration
    LANG_CONFIG=$(get_language_config "$DETECTED_LANG")
    if [ -z "$LANG_CONFIG" ]; then
        log_error "Language '$DETECTED_LANG' is not supported."
        exit 1
    fi

    # Parse configuration
    GRAMMAR_DIR=$(echo "$LANG_CONFIG" | cut -d':' -f1)
    SYNTAX_ELEMENTS=$(echo "$LANG_CONFIG" | cut -d':' -f2)

    # Check if grammar directory exists (all grammars are now local)
    FULL_GRAMMAR_PATH="$SCRIPT_DIR/$GRAMMAR_DIR"

    if ! check_grammar_exists "$FULL_GRAMMAR_PATH"; then
        log_error "Tree-sitter grammar not found: $FULL_GRAMMAR_PATH"
        log_info "Grammar should be in local directory: $FULL_GRAMMAR_PATH"
        log_info "To install: git clone https://github.com/tree-sitter/$GRAMMAR_DIR $FULL_GRAMMAR_PATH"
        exit 1
    fi

    log_success "All dependencies found for $DETECTED_LANG"
}

# Create output directory
setup_output() {
    # Set output directory relative to analyzed file location
    local target_dir=$(dirname "$(realpath "$TARGET_FILE")")
    OUTPUT_DIR="$target_dir/gibraltar-flow_analysis"
    mkdir -p "$OUTPUT_DIR"

    # Extract base filename (without path and extension) for file naming
    BASE_FILENAME=$(basename "$TARGET_FILE")
    BASE_FILENAME_NO_EXT="${BASE_FILENAME%.*}"
    # Sanitize filename for safe use in output files
    BASE_FILENAME_NO_EXT=$(echo "$BASE_FILENAME_NO_EXT" | tr '[:space:]' '_' | tr -cd '[:alnum:]_-')

    log_info "Output directory: $OUTPUT_DIR"
    log_info "Source file: $BASE_FILENAME"
    log_info "Language: $DETECTED_LANG"
    log_info "Grammar: $FULL_GRAMMAR_PATH"
    log_info "Target elements: $SYNTAX_ELEMENTS"
}

# Main execution
main() {
    echo "============================================"
    echo "Gibraltar Multi-Language Code Structure Analyzer (Modular)"
    echo "============================================"
    echo ""

    check_dependencies "$@"
    setup_output

    # Generate parse tree
    parse_tree_file=$(generate_full_parse_tree)

    # Extract different aspects
    constructs_file=$(extract_language_constructs "$parse_tree_file")
    control_flow_file=$(extract_control_flow "$parse_tree_file")
    summary_file=$(generate_summary "$parse_tree_file")

    # Enhanced Phase 1 features
    echo ""
    log_info "Generating enhanced analysis features..."

    # Generate enhanced flow diagram with complexity metrics
    flow_diagram_file=$(generate_flow_diagram "$constructs_file" "$parse_tree_file")

    # Generate comprehensive metrics report
    metrics_file=$(generate_metrics_report "$parse_tree_file" "$DETECTED_LANG")

    # Generate call graph analysis
    callgraph_file=$(build_call_graph "$parse_tree_file" "$DETECTED_LANG")

    # Generate comprehensive enhanced diagram
    comprehensive_file=$(generate_comprehensive_diagram "$constructs_file" "$parse_tree_file")

    # Enhanced extractors
    parameters_file=$(extract_function_parameters "$parse_tree_file" "$DETECTED_LANG")
    return_types_file=$(extract_return_types "$parse_tree_file" "$DETECTED_LANG")
    async_patterns_file=$(detect_async_await_patterns "$parse_tree_file" "$DETECTED_LANG")
    dependencies_file=$(detect_cross_module_dependencies "$parse_tree_file" "$DETECTED_LANG")

    # Enhanced parser features
    scope_analysis_file=$(analyze_variable_scope "$parse_tree_file" "$DETECTED_LANG")

    echo ""
    echo "============================================"
    log_success "Enhanced analysis complete for $DETECTED_LANG! Generated files:"
    echo ""
    echo "CORE ANALYSIS:"
    echo "  - Parse tree: $parse_tree_file"
    echo "  - Language constructs: $constructs_file"
    echo "  - Control flow: $control_flow_file"
    echo "  - Summary: $summary_file"
    echo ""
    echo "ENHANCED PHASE 1 FEATURES:"
    echo "  - Enhanced flow diagram: $flow_diagram_file"
    echo "  - Comprehensive metrics: $metrics_file"
    echo "  - Call graph analysis: $callgraph_file"
    echo "  - Comprehensive diagram: $comprehensive_file"
    echo ""
    echo "DETAILED ANALYSIS:"
    echo "  - Function parameters: $parameters_file"
    echo "  - Return types: $return_types_file"
    echo "  - Async patterns: $async_patterns_file"
    echo "  - Dependencies: $dependencies_file"
    echo "  - Scope analysis: $scope_analysis_file"
    echo ""
    echo "Run: ls -la $OUTPUT_DIR/ to see all files"
    echo "============================================"
}

# Handle command line arguments
case "${1:-}" in
    "--help"|"-h")
        echo "Usage: $0 <file_to_analyze> [language]"
        echo ""
        echo "Multi-language code structure analyzer using tree-sitter"
        echo ""
        echo "Arguments:"
        echo "  file_to_analyze    Target file to analyze"
        echo "  language          Language override (optional, auto-detected by default)"
        echo ""
        echo "Options:"
        echo "  -h, --help        Show this help message"
        echo "  --list-languages  Show supported languages"
        echo ""
        echo "Examples:"
        echo "  $0 src/main.rs                    # Auto-detect Rust"
        echo "  $0 app.py python                  # Force Python analysis"
        echo "  $0 script.js                      # Auto-detect JavaScript"
        echo "  $0 --list-languages               # Show supported languages"
        exit 0
        ;;
    "--list-languages"|"--list")
        show_supported_languages
        exit 0
        ;;
    "")
        echo "Error: No file specified"
        echo "Use $0 --help for usage information"
        exit 1
        ;;
    *)
        main "$@"
        ;;
esac
#!/bin/bash

# Gibraltar Gibraltar-Flow - Utility Functions Module
# Logging, language detection, and grammar checking utilities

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

log_language() {
    echo -e "${PURPLE}[LANGUAGE]${NC} $1"
}

# Detect language from file extension
detect_language() {
    local file="$1"
    local extension="${file##*.}"
    extension=$(echo "$extension" | tr '[:upper:]' '[:lower:]')

    for lang in "${!LANGUAGE_CONFIG[@]}"; do
        local config="${LANGUAGE_CONFIG[$lang]}"
        local extensions=$(echo "$config" | cut -d':' -f3)

        if [[ ",$extensions," == *",$extension,"* ]]; then
            echo "$lang"
            return 0
        fi
    done

    # Special cases for files without extensions
    local basename=$(basename "$file")
    case "$basename" in
        "Dockerfile"|"dockerfile") echo "dockerfile" ;;
        "Makefile"|"makefile") echo "make" ;;
        *) echo "unknown" ;;
    esac
}

# Get language configuration
get_language_config() {
    local lang="$1"
    echo "${LANGUAGE_CONFIG[$lang]:-}"
}

# Check if tree-sitter grammar exists
check_grammar_exists() {
    local grammar_dir="$1"

    if [ ! -d "$grammar_dir" ]; then
        return 1
    fi

    # Check for common tree-sitter files
    if [ -f "$grammar_dir/grammar.js" ] || [ -f "$grammar_dir/src/parser.c" ] || [ -f "$grammar_dir/bindings/rust/lib.rs" ]; then
        return 0
    fi

    return 1
}

# Show supported languages
show_supported_languages() {
    echo "=== Supported Languages ==="
    echo ""
    printf "%-15s %-25s %s\n" "Language" "Grammar" "Extensions"
    printf "%-15s %-25s %s\n" "--------" "-------" "----------"

    for lang in $(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort); do
        config="${LANGUAGE_CONFIG[$lang]}"
        grammar=$(echo "$config" | cut -d':' -f1)
        extensions=$(echo "$config" | cut -d':' -f3)
        printf "%-15s %-25s %s\n" "$lang" "$grammar" "$extensions"
    done
    echo ""
    echo "Total languages supported: ${#LANGUAGE_CONFIG[@]}"
}
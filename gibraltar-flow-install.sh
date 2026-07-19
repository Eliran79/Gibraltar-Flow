#!/bin/bash

# Gibraltar Gibraltar-Flow Installation Script
# Automatically downloads tree-sitter grammars for requested languages
# Author: Claude Code Assistant

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Language configuration mapping (grammar_name:display_name:extensions)
declare -A LANGUAGE_CONFIG=(
    # Programming Languages
    ["rust"]="tree-sitter-rust:Rust:rs"
    ["python"]="tree-sitter-python:Python:py"
    ["javascript"]="tree-sitter-javascript:JavaScript:js,mjs"
    ["typescript"]="tree-sitter-typescript:TypeScript:ts,tsx"
    ["go"]="tree-sitter-go:Go:go"
    ["java"]="tree-sitter-java:Java:java"
    ["cpp"]="tree-sitter-cpp:C++:cpp,cxx,cc,c++"
    ["c"]="tree-sitter-c:C:c,h"
    ["csharp"]="tree-sitter-c-sharp:C#:cs"
    ["php"]="tree-sitter-php:PHP:php"
    ["ruby"]="tree-sitter-ruby:Ruby:rb"
    ["swift"]="tree-sitter-swift:Swift:swift"
    ["scala"]="tree-sitter-scala:Scala:scala"
    ["haskell"]="tree-sitter-haskell:Haskell:hs"

    # Web Technologies
    ["html"]="tree-sitter-html:HTML:html,htm"
    ["css"]="tree-sitter-css:CSS:css"

    # Configuration & Data
    ["json"]="tree-sitter-json:JSON:json"
    ["toml"]="tree-sitter-toml:TOML:toml"

    # Shell & Scripts
    ["bash"]="tree-sitter-bash:Bash/Shell:sh,bash"
)

# Logging functions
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

# Check if git is available
check_git() {
    if ! command -v git &> /dev/null; then
        log_error "Git is required but not installed. Please install git first."
        exit 1
    fi
    log_success "Git found"
}

# Check if tree-sitter CLI is available
check_tree_sitter() {
    if ! command -v tree-sitter &> /dev/null; then
        log_warning "tree-sitter CLI not found"
        read -p "Install tree-sitter CLI via npm? (y/n): " -r
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            install_tree_sitter
        else
            log_error "tree-sitter CLI is required. Install manually with: npm install -g tree-sitter-cli"
            exit 1
        fi
    else
        log_success "tree-sitter CLI found: $(tree-sitter --version)"
    fi
}

# Install tree-sitter CLI
install_tree_sitter() {
    log_info "Installing tree-sitter CLI..."

    if command -v npm &> /dev/null; then
        npm install -g tree-sitter-cli
        log_success "tree-sitter CLI installed successfully"
    elif command -v yarn &> /dev/null; then
        yarn global add tree-sitter-cli
        log_success "tree-sitter CLI installed successfully"
    else
        log_error "Neither npm nor yarn found. Please install Node.js and npm first."
        exit 1
    fi
}

# Check if grammar already exists
grammar_exists() {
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

# Download a specific grammar
download_grammar() {
    local lang="$1"
    local config="${LANGUAGE_CONFIG[$lang]}"
    local grammar_name=$(echo "$config" | cut -d':' -f1)
    local display_name=$(echo "$config" | cut -d':' -f2)

    local grammar_dir="$SCRIPT_DIR/$grammar_name"

    if grammar_exists "$grammar_dir"; then
        log_warning "$display_name grammar already exists at $grammar_dir"
        return 0
    fi

    log_info "Downloading $display_name grammar..."

    local repo_url="https://github.com/tree-sitter/$grammar_name.git"

    if git clone "$repo_url" "$grammar_dir" 2>/dev/null; then
        log_success "$display_name grammar downloaded to $grammar_dir"
        return 0
    else
        log_error "Failed to download $display_name grammar from $repo_url"
        return 1
    fi
}

# Show available languages with numbers
show_language_menu() {
    echo ""
    echo "=== Available Languages ==="
    echo ""
    printf "%-4s %-15s %-25s %s\n" "No." "Language" "Display Name" "Extensions"
    printf "%-4s %-15s %-25s %s\n" "---" "---------" "------------" "----------"

    local i=1
    for lang in $(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort); do
        local config="${LANGUAGE_CONFIG[$lang]}"
        local display_name=$(echo "$config" | cut -d':' -f2)
        local extensions=$(echo "$config" | cut -d':' -f3)
        printf "%-4s %-15s %-25s %s\n" "$i" "$lang" "$display_name" "$extensions"
        ((i++))
    done
    echo ""
}

# Get language by number
get_language_by_number() {
    local num="$1"
    local i=1

    for lang in $(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort); do
        if [ "$i" -eq "$num" ]; then
            echo "$lang"
            return 0
        fi
        ((i++))
    done

    return 1
}

# Interactive language selection
interactive_selection() {
    local selected_languages=()

    while true; do
        show_language_menu

        if [ ${#selected_languages[@]} -gt 0 ]; then
            echo "Selected languages: ${selected_languages[*]}"
            echo ""
        fi

        echo "Options:"
        echo "  Enter number(s) (e.g., 1 3 5) to select languages"
        echo "  'all' to select all languages"
        echo "  'done' to proceed with installation"
        echo "  'quit' to exit"
        echo ""

        read -p "Your choice: " -r choice

        case "$choice" in
            "all")
                selected_languages=($(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort))
                log_success "All ${#selected_languages[@]} languages selected"
                ;;
            "done")
                if [ ${#selected_languages[@]} -eq 0 ]; then
                    log_warning "No languages selected"
                    continue
                fi
                break
                ;;
            "quit")
                log_info "Installation cancelled"
                exit 0
                ;;
            *)
                # Parse numbers
                for num in $choice; do
                    if [[ "$num" =~ ^[0-9]+$ ]]; then
                        lang=$(get_language_by_number "$num")
                        if [ $? -eq 0 ] && [[ ! " ${selected_languages[*]} " =~ " $lang " ]]; then
                            selected_languages+=("$lang")
                            config="${LANGUAGE_CONFIG[$lang]}"
                            display_name=$(echo "$config" | cut -d':' -f2)
                            log_language "Added $display_name ($lang)"
                        fi
                    fi
                done
                ;;
        esac
    done

    echo "${selected_languages[*]}"
}

# Install selected languages
install_languages() {
    local languages=("$@")
    local success_count=0
    local total_count=${#languages[@]}

    log_info "Installing grammars for ${total_count} languages..."
    echo ""

    for lang in "${languages[@]}"; do
        if download_grammar "$lang"; then
            success_count=$((success_count + 1))
        fi
    done

    echo ""
    log_success "Installation complete: $success_count/$total_count languages installed"

    if [ "$success_count" -lt "$total_count" ]; then
        log_warning "Some grammars failed to install. You can retry by running this script again."
    fi
}

# Show installed grammars
show_installed() {
    echo ""
    echo "=== Currently Installed Grammars ==="
    echo ""

    local installed_count=0

    for lang in $(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort); do
        local config="${LANGUAGE_CONFIG[$lang]}"
        local grammar_name=$(echo "$config" | cut -d':' -f1)
        local display_name=$(echo "$config" | cut -d':' -f2)
        local grammar_dir="$SCRIPT_DIR/$grammar_name"

        if grammar_exists "$grammar_dir"; then
            echo "  ✓ $display_name ($lang)"
            installed_count=$((installed_count + 1))
        else
            echo "  ✗ $display_name ($lang)"
        fi
    done

    echo ""
    echo "Total installed: $installed_count/${#LANGUAGE_CONFIG[@]}"
}

# Install Claude Code slash command
install_claude_command() {
    local claude_commands_dir="$HOME/.claude/commands"
    local gibraltar-flow_command_file="$claude_commands_dir/gibraltar-flow.md"

    log_info "Installing Gibraltar-Flow as global Claude Code slash command..."

    # Check if ~/.claude/commands directory exists
    if [ ! -d "$claude_commands_dir" ]; then
        log_error "Claude Code commands directory not found at $claude_commands_dir"
        log_error "Make sure Claude Code is installed and you have used it at least once."
        return 1
    fi

    # Get absolute path to Gibraltar-Flow script
    local gibraltar-flow_script_path="$SCRIPT_DIR/gibraltar-flow.sh"

    # Create the slash command file using system gibraltar-flow command
    cat > "$gibraltar-flow_command_file" << 'EOF'
---
allowed-tools: Bash(gibraltar-flow:*), Bash(./gibraltar-flow.sh:*), Bash(which:*), Bash(pwd:*)
argument-hint: [file_path] [language] | --list-languages | --help
description: Gibraltar-Flow multi-language code analyzer with Phase 1 enhancements (global)
---

# Gibraltar-Flow Analysis

## Context
- Current directory: !`pwd`
- System Gibraltar-Flow: !`which gibraltar-flow 2>/dev/null || echo "System Gibraltar-Flow not installed"`
- Local Gibraltar-Flow: !`ls -la gibraltar-flow.sh 2>/dev/null || echo "No local Gibraltar-Flow script"`

## Target Analysis
Run comprehensive code structure analysis with Gibraltar-Flow's enhanced Phase 1 features:

### Enhanced Features:
- **Flow Diagrams**: Language-specific diagrams with complexity metrics
- **Call Graph Analysis**: Function hierarchy with parameter types
- **Complexity Metrics**: Cyclomatic and cognitive complexity calculations
- **Async/Await Detection**: Cross-language async operation analysis
- **Memory Patterns**: Smart pointer usage (Rust), allocation tracking
- **11 Analysis Files**: Comprehensive output including metrics and call graphs

### Usage:
Execute Gibraltar-Flow analysis: $ARGUMENTS

### Gibraltar-Flow Execution Strategy:
1. Try local Gibraltar-Flow script (./gibraltar-flow.sh) if available
2. Use system-wide Gibraltar-Flow command (gibraltar-flow)

### Available Options:
- Analyze file: `/gibraltar-flow path/to/file.rs`
- Force language: `/gibraltar-flow path/to/file.txt python`
- List languages: `/gibraltar-flow --list-languages`
- Get help: `/gibraltar-flow --help`

### Supported Languages (19):
Rust, Python, JavaScript, TypeScript, Go, Java, C++, C, C#, PHP, Ruby, Swift, Scala, Haskell, HTML, CSS, JSON, TOML, Bash

**Execute:**
```bash
# Try local Gibraltar-Flow first, then system command
if [ -f "./gibraltar-flow.sh" ]; then
    ./gibraltar-flow.sh $ARGUMENTS
else
    gibraltar-flow $ARGUMENTS
fi
```
EOF

    if [ $? -eq 0 ]; then
        log_success "Gibraltar-Flow slash command installed at $gibraltar-flow_command_file"
        echo ""
        log_info "Usage in Claude Code:"
        echo "  /gibraltar-flow src/main.rs              # Analyze Rust file"
        echo "  /gibraltar-flow app.py python            # Force Python analysis"
        echo "  /gibraltar-flow --list-languages         # Show supported languages"
        echo "  /gibraltar-flow --help                   # Get help"
        echo ""
        log_info "The command is now globally available across all your Claude Code projects!"
        return 0
    else
        log_error "Failed to create Gibraltar-Flow slash command"
        return 1
    fi
}

# Install Gibraltar-Flow as system-wide command
install_system_command() {
    local system_bin_dir="/usr/local/bin"
    local gibraltar-flow_system_path="$system_bin_dir/gibraltar-flow"
    local gibraltar-flow_script_path="$SCRIPT_DIR/gibraltar-flow.sh"

    log_info "Installing Gibraltar-Flow as system-wide command..."

    # Check if we have write permission to /usr/local/bin
    if [ ! -w "$system_bin_dir" ]; then
        log_error "Cannot write to $system_bin_dir. Run with sudo:"
        echo "  sudo ./install.sh --system"
        return 1
    fi

    # Check if Gibraltar-Flow script exists
    if [ ! -f "$gibraltar-flow_script_path" ]; then
        log_error "Gibraltar-Flow script not found at $gibraltar-flow_script_path"
        return 1
    fi

    # Create system-wide wrapper script
    cat > "$gibraltar-flow_system_path" << EOF
#!/bin/bash
# Gibraltar-Flow System-Wide Wrapper
# Generated by Gibraltar Gibraltar-Flow Installation Script

# Original Gibraltar-Flow location
FLOWGUARD_HOME="$SCRIPT_DIR"
FLOWGUARD_SCRIPT="\$FLOWGUARD_HOME/gibraltar-flow.sh"

# Check if original script exists
if [ ! -f "\$FLOWGUARD_SCRIPT" ]; then
    echo "Error: Gibraltar-Flow script not found at \$FLOWGUARD_SCRIPT" >&2
    echo "Please reinstall Gibraltar-Flow or run from the original directory" >&2
    exit 1
fi

# Change to Gibraltar-Flow directory and execute
cd "\$FLOWGUARD_HOME" && ./gibraltar-flow.sh "\$@"
EOF

    # Make it executable
    chmod +x "$gibraltar-flow_system_path"

    if [ $? -eq 0 ]; then
        log_success "Gibraltar-Flow installed system-wide at $gibraltar-flow_system_path"
        echo ""
        log_info "System-wide usage:"
        echo "  gibraltar-flow src/main.rs              # Analyze Rust file"
        echo "  gibraltar-flow app.py python            # Force Python analysis"
        echo "  gibraltar-flow --list-languages         # Show supported languages"
        echo "  gibraltar-flow --help                   # Get help"
        echo ""
        log_info "Gibraltar-Flow is now available system-wide from any directory!"
        return 0
    else
        log_error "Failed to install Gibraltar-Flow system-wide"
        return 1
    fi
}

# Main installation function
main() {
    echo "=================================================="
    echo "Gibraltar Gibraltar-Flow Installation Script"
    echo "Multi-Language Code Structure Analyzer Setup"
    echo "=================================================="
    echo ""

    # Check dependencies
    log_info "Checking dependencies..."
    check_git
    check_tree_sitter

    echo ""

    # Handle command line arguments
    case "${1:-}" in
        "--help"|"-h")
            echo "Usage: $0 [options] [languages...]"
            echo ""
            echo "Options:"
            echo "  -h, --help        Show this help message"
            echo "  --list           Show available languages"
            echo "  --installed      Show currently installed grammars"
            echo "  --all            Install all available languages"
            echo "  --interactive    Interactive language selection (default)"
            echo "  --claude-command Install global Claude Code slash command"
            echo "  --system         Install Gibraltar-Flow as system-wide command (requires sudo)"
            echo ""
            echo "Languages:"
            for lang in $(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort); do
                echo "  $lang"
            done
            echo ""
            echo "Examples:"
            echo "  $0                           # Interactive selection"
            echo "  $0 --all                     # Install all languages"
            echo "  $0 rust python javascript    # Install specific languages"
            echo "  $0 --installed               # Show installed grammars"
            echo "  $0 --claude-command          # Install global /gibraltar-flow command"
            echo "  sudo $0 --system             # Install system-wide gibraltar-flow command"
            exit 0
            ;;
        "--list")
            show_language_menu
            exit 0
            ;;
        "--installed")
            show_installed
            exit 0
            ;;
        "--all")
            local all_languages=($(printf '%s\n' "${!LANGUAGE_CONFIG[@]}" | sort))
            install_languages "${all_languages[@]}"
            ;;
        "--claude-command")
            install_claude_command
            ;;
        "--system")
            install_system_command
            ;;
        "--interactive"|"")
            # Interactive mode (default)
            local selected_languages=($(interactive_selection))
            install_languages "${selected_languages[@]}"
            ;;
        *)
            # Specific languages provided
            local requested_languages=("$@")
            local valid_languages=()

            for lang in "${requested_languages[@]}"; do
                if [[ -n "${LANGUAGE_CONFIG[$lang]:-}" ]]; then
                    valid_languages+=("$lang")
                else
                    log_warning "Unknown language: $lang"
                fi
            done

            if [ ${#valid_languages[@]} -eq 0 ]; then
                log_error "No valid languages specified"
                echo "Run '$0 --list' to see available languages"
                exit 1
            fi

            install_languages "${valid_languages[@]}"
            ;;
    esac

    echo ""
    echo "=================================================="
    log_success "Gibraltar-Flow installation completed!"
    echo ""
    echo "Usage:"
    echo "  ./gibraltar-flow.sh <file_to_analyze> [language]"
    echo "  ./gibraltar-flow.sh --help"
    echo "  ./gibraltar-flow.sh --list-languages"
    echo "=================================================="
}

# Run main function
main "$@"
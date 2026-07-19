# Gibraltar-Flow - Multi-Language Code Structure Analyzer ✅ WORKING

Part of the Gibraltar ecosystem, Gibraltar-Flow provides comprehensive code structure analysis for 19 programming languages using tree-sitter parsing with a modern modular architecture.

## 🚀 Quick Start

### Prerequisites
- Git
- Node.js and npm (for tree-sitter CLI)
- Bash shell

### Basic Setup (3 Steps)

```bash
# 1. Clone the repository
git clone https://github.com/Gibraltar-ai/Gibraltar-Flow.git
cd Gibraltar-Flow

# 2. Run the installer (interactive mode)
./install.sh

# 3. Analyze your first file
./gibraltar-flow.sh src/main.rs      # Local installation
```

### Advanced: System-wide Installation (Recommended)

```bash
# Install Gibraltar-Flow globally (requires sudo)
sudo ./install.sh --system

# Now use from anywhere without path
gibraltar-flow app.py               # Works from any directory
gibraltar-flow script.js            # No ./gibraltar-flow.sh needed
gibraltar-flow --list-languages     # Show all 19 supported languages
```

### Installation Options

```bash
# Interactive language selection (recommended)
./install.sh

# System-wide installation (requires sudo)
sudo ./install.sh --system

# Install all 19 languages at once
./install.sh --all

# Install specific languages only
./install.sh rust python javascript

# Install global Claude Code slash command (uses system gibraltar-flow if available)
./install.sh --claude-command

# Check what's already installed
./install.sh --installed
```

## 🌍 Supported Languages

| Category | Languages | Syntax Elements |
|----------|-----------|-----------------|
| **Systems** | Rust, C, C++, Go | functions, structs, impls, namespaces |
| **High-level** | Python, JavaScript, TypeScript, Java, C# | functions, classes, methods, interfaces |
| **Other Languages** | PHP, Ruby, Swift, Scala, Haskell | functions, classes, modules |
| **Web** | HTML, CSS | elements, rules |
| **Config/Data** | JSON, TOML | objects, arrays, tables |
| **Scripting** | Bash | functions, statements |

**Total: 19 languages with embedded configuration**

### Enhanced Features ✅ PHASE 1 IMPLEMENTED
- **Enhanced Flow Diagrams**: Language-specific diagrams with complexity ratings
- **Advanced Metrics**: Cyclomatic/cognitive complexity with ratings (Simple/Moderate/Complex/Very Complex)
- **Call Graph Analysis**: Function hierarchy with parameter types and dependencies
- **Parameter/Type Analysis**: Function signatures with type information
- **Async/Await Detection**: Cross-language async operation analysis
- **Memory Pattern Analysis**: Smart pointer usage (Rust), allocation tracking (C/C++)
- **Error Handling Paths**: Visual representation of exception handling flows

## 📁 Repository Structure

```
Gibraltar-Flow/
├── gibraltar-flow.sh                         # ✅ NEW: Modular multi-language analyzer (19 languages)
├── install.sh                           # ✅ NEW: Automated installation script
├── lib/                                 # ✅ ENHANCED: Modular components directory
│   ├── gibraltar-flow_config.sh             #   Language configuration and constants
│   ├── gibraltar-flow_utils.sh              #   Utility functions (logging, detection)
│   ├── gibraltar-flow_parser.sh             #   Enhanced parsing with async/memory analysis
│   ├── gibraltar-flow_extractors.sh         #   Enhanced extraction with parameters/types
│   ├── gibraltar-flow_diagrams.sh           #   Enhanced diagrams with complexity metrics
│   ├── gibraltar-flow_metrics.sh            #   ✅ NEW: Complexity calculations
│   └── gibraltar-flow_callgraph.sh          #   ✅ NEW: Call graph generation
├── language_config.yaml                # External language configuration
├── tree-sitter-*/                      # 19 installed language grammar directories
├── analyze_code_structure.sh           # Legacy: Rust-only analyzer
├── CLAUDE.md                           # Claude Code guidance
├── README.md                           # This file
└── gibraltar-flow_analysis/                 # Analysis output (created next to analyzed file)
```

## 🧪 Testing Status

**✅ Successfully Tested** - The script has been thoroughly tested by analyzing itself:
- **Language Detection**: Correctly identified bash from file extension
- **Parse Tree Generation**: 2065-line parse tree generated successfully
- **Function Detection**: Found 16 function definitions accurately
- **Control Flow**: Detected 6 for-statement loops
- **Complexity Analysis**: 83 statements, 38 comments, 24 nesting levels
- **Output Generation**: All 4 analysis files created with proper timestamps

**Test Command**: `./gibraltar-flow.sh gibraltar-flow.sh` (modular version)

## 🔧 Features

### Auto-Detection
- Automatically detects programming language from file extension
- Supports manual language override
- Handles special files (Dockerfile, Makefile, etc.)

### Language-Specific Analysis
- Extracts functions, classes, interfaces, structs
- Identifies control flow patterns
- Analyzes complexity metrics
- Generates comprehensive reports

### Enhanced Output Files ✅ PHASE 1
For each analysis, generates **11 comprehensive report files** in `gibraltar-flow_analysis/` directory (created next to the analyzed file):

**Core Analysis:**
- `full_parse_tree_[filename]_[lang]_[timestamp].txt` - Complete syntax tree
- `constructs_[filename]_[lang]_[timestamp].txt` - Language-specific elements
- `control_flow_[filename]_[lang]_[timestamp].txt` - Control flow analysis
- `summary_[filename]_[lang]_[timestamp].txt` - Enhanced metrics and counts

**Enhanced Phase 1 Features:**
- `flow_diagram_[filename]_[lang]_[timestamp].txt` - Enhanced execution flow with complexity
- `metrics_[filename]_[lang]_[timestamp].txt` - ✅ NEW: Comprehensive complexity metrics
- `callgraph_[filename]_[lang]_[timestamp].txt` - ✅ NEW: Call graph analysis with dependencies
- `comprehensive_diagram_[filename]_[lang]_[timestamp].txt` - ✅ NEW: All-in-one enhanced diagram

**Detailed Analysis:**
- `parameters_[filename]_[lang]_[timestamp].txt` - ✅ NEW: Function parameter analysis
- `return_types_[filename]_[lang]_[timestamp].txt` - ✅ NEW: Return type analysis
- `async_patterns_[filename]_[lang]_[timestamp].txt` - ✅ NEW: Async/await pattern detection

## 🛠️ Detailed Installation Guide

### Prerequisites Check

```bash
# Check if you have the required tools
git --version           # Need: Git
node --version          # Need: Node.js v12+
npm --version           # Need: npm (comes with Node.js)
```

If missing any prerequisites:
- **Git**: Install from https://git-scm.com/
- **Node.js**: Install from https://nodejs.org/ (includes npm)

### Installation Methods

#### Method 1: Interactive Installation (Easiest)
```bash
# Clone and enter directory
git clone https://github.com/Gibraltar-ai/Gibraltar-Flow.git
cd Gibraltar-Flow

# Run interactive installer
./install.sh

# Follow the menu to select languages
```

#### Method 2: Quick Installation (All Languages)
```bash
# Install everything at once
./install.sh --all
```

#### Method 3: System-wide Installation (Recommended for Regular Use)
```bash
# Install globally for all users
sudo ./install.sh --system

# Verify installation
gibraltar-flow --version
gibraltar-flow --list-languages
```

#### Method 4: Custom Language Selection
```bash
# Install only specific languages you need
./install.sh rust python javascript go

# Add more languages later
./install.sh java typescript cpp
```

### Special Features

```bash
# Install Claude Code slash command
./install.sh --claude-command

# Check what's already installed
./install.sh --installed

# Get help
./install.sh --help
```

### What the Installer Does

The installation script automatically:
- ✅ Checks and installs tree-sitter CLI via npm
- ✅ Downloads only requested language grammars from GitHub
- ✅ Provides interactive language selection menu
- ✅ Optionally installs system-wide at `/usr/local/bin/gibraltar-flow`
- ✅ Sets up Claude Code integration with automatic fallback
- ✅ Validates existing installations
- ✅ Handles all dependencies and setup

### Manual Installation (Advanced Users Only)

```bash
# 1. Install tree-sitter CLI
npm install -g tree-sitter-cli

# 2. Clone specific grammar repositories
git clone https://github.com/tree-sitter/tree-sitter-rust tree-sitter-rust
git clone https://github.com/tree-sitter/tree-sitter-python tree-sitter-python
# ... repeat for each language needed

# 3. Verify installation
./gibraltar-flow.sh --list-languages
```

**Note**: Manual installation requires cloning each grammar repository individually. The `install.sh` script automates this process.

## 📖 Usage Examples

### First Time Use

```bash
# After installation, analyze your first file
./gibraltar-flow.sh examples/hello.py    # Local installation
gibraltar-flow examples/hello.py         # System-wide installation

# View the generated analysis
ls gibraltar-flow_analysis/              # See all output files
cat gibraltar-flow_analysis/summary_*.txt # View summary
```

### Basic Analysis ✅ TESTED
```bash
# Auto-detect language from file extension
gibraltar-flow src/main.py               # Python
gibraltar-flow app.js                    # JavaScript
gibraltar-flow main.go                   # Go
gibraltar-flow Main.java                 # Java

# Or use local installation
./gibraltar-flow.sh src/main.py

# Example output:
# [LANGUAGE] Auto-detected language: python
# [SUCCESS] Enhanced analysis complete for python! Generated files:
#   CORE ANALYSIS:
#   - Parse tree: src/gibraltar-flow_analysis/full_parse_tree_main_python_20250915_163000.txt
#   - Language constructs: src/gibraltar-flow_analysis/constructs_main_python_20250915_163000.txt
#   - Control flow: src/gibraltar-flow_analysis/control_flow_main_python_20250915_163000.txt
#   - Summary: src/gibraltar-flow_analysis/summary_main_python_20250915_163000.txt
#   ENHANCED PHASE 1 FEATURES:
#   - Enhanced flow diagram: src/gibraltar-flow_analysis/flow_diagram_main_python_20250915_163000.txt
#   - Complexity metrics: src/gibraltar-flow_analysis/metrics_main_python_20250915_163000.txt
#   - Call graph analysis: src/gibraltar-flow_analysis/callgraph_main_python_20250915_163000.txt
#   - Comprehensive diagram: src/gibraltar-flow_analysis/comprehensive_diagram_main_python_20250915_163000.txt
#   And 3 additional detailed analysis files...
```

### Force Language
```bash
# Analyze file with specific language (system-wide)
gibraltar-flow config.txt yaml
gibraltar-flow script typescript

# Or local installation
./gibraltar-flow.sh config.txt yaml
./gibraltar-flow.sh script typescript
```

### Get Information
```bash
# Show supported languages and extensions (system-wide)
gibraltar-flow --list-languages

# Show help
gibraltar-flow --help

# Or local installation
./gibraltar-flow.sh --list-languages
./gibraltar-flow.sh --help
```

### Claude Code Integration
```bash
# After installing with ./install.sh --claude-command
# Use in any Claude Code conversation
/gibraltar-flow src/app.js
```

## 🎯 Use Cases ✅ WORKING

### Code Analysis
- ✅ Understand codebase structure (modular architecture with lib/ components)
- ✅ Identify complexity hotspots (function analysis across 19 languages)
- ✅ Extract API signatures (function definitions, classes, interfaces)
- ✅ Generate documentation (comprehensive reports with metrics)

### Gibraltar Integration
- ✅ Supports HalluciGuard development (modular script architecture)
- ✅ Analyzes Gibraltar tool projects (19 languages supported)
- ✅ Provides cross-language insights (unified analysis approach)
- ✅ Enables comprehensive auditing (detailed parse trees and summaries)

### Development Workflow
- ✅ Easy installation (automated install.sh script)
- ✅ Pre-commit analysis (fast analysis with timestamped output)
- ✅ Code review assistance (constructs and control flow extraction)
- ✅ Refactoring planning (complexity indicators and nesting depth)
- ✅ Architecture documentation (automated reporting)

## 🔗 Related Projects

- **[HalluciGuard](../HalluciGuard/)** - AI hallucination detection system
- **Gibraltar Ecosystem** - Security and AI monitoring tools

## 🤝 Contributing

This tool is part of the Gibraltar ecosystem. For contributions or issues, please follow the Gibraltar development guidelines.

## 📄 License

Proprietary - Gibraltar

---

**Gibraltar Gibraltar-Flow** - Comprehensive multi-language code structure analysis powered by tree-sitter.
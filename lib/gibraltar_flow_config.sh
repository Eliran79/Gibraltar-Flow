#!/bin/bash

# Gibraltar Gibraltar-Flow - Configuration Module
# Language configurations and global constants

# Configuration
TREE_SITTER_BASE_DIR="/data/git"
# OUTPUT_DIR will be set dynamically relative to analyzed file
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
AUTO_DETECT_LANG="${AUTO_DETECT_LANG:-true}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Language configuration mapping (only languages with available grammars)
declare -A LANGUAGE_CONFIG=(
    # Programming Languages
    ["rust"]="tree-sitter-rust:function_item,struct_item,impl_item:rs"
    ["python"]="tree-sitter-python:function_definition,class_definition:py"
    ["javascript"]="tree-sitter-javascript:function_declaration,class_declaration,method_definition:js,mjs"
    ["typescript"]="tree-sitter-typescript:function_declaration,class_declaration,interface_declaration:ts,tsx"
    ["go"]="tree-sitter-go:function_declaration,type_declaration,method_declaration:go"
    ["java"]="tree-sitter-java:method_declaration,class_declaration,interface_declaration:java"
    ["cpp"]="tree-sitter-cpp:function_definition,class_specifier,namespace_definition:cpp,cxx,cc,c++"
    ["c"]="tree-sitter-c:function_definition,struct_specifier:c,h"
    ["csharp"]="tree-sitter-c-sharp:method_declaration,class_declaration,namespace_declaration:cs"
    ["php"]="tree-sitter-php:function_definition,class_declaration,method_declaration:php"
    ["ruby"]="tree-sitter-ruby:method,class,module:rb"
    ["swift"]="tree-sitter-swift:function_declaration,class_declaration,struct_declaration:swift"
    ["scala"]="tree-sitter-scala:function_definition,class_definition,object_definition:scala"
    ["haskell"]="tree-sitter-haskell:function,type_signature:hs"

    # Web Technologies
    ["html"]="tree-sitter-html:element,script_element:html,htm"
    ["css"]="tree-sitter-css:rule_set,at_rule:css"

    # Configuration & Data
    ["json"]="tree-sitter-json:object,array:json"
    ["toml"]="tree-sitter-toml:table,array:toml"

    # Shell & Scripts
    ["bash"]="tree-sitter-bash:function_definition,for_statement:sh,bash"
)
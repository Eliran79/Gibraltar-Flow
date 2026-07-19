# Phase 2: Output Consolidation

## Overview
Merge multiple analysis output files into a single concise report with unified formatting.

## Dependencies
- **Requires Phase 1** - Enhanced diagrams provide richer content to consolidate

## Target Files
- `gibraltar-flow.sh` - Add consolidation option
- `lib/gibraltar-flow_utils.sh` - Add merge utilities
- New: `lib/gibraltar-flow_consolidator.sh` - Consolidation logic

## Key Features to Add

### Unified Report Generation
- Single consolidated output file
- Structured sections (summary, diagrams, details)
- Cross-references between sections
- Configurable detail levels

### Content Merging
- Combine parse trees, diagrams, and metrics
- Remove duplicate information
- Smart content prioritization
- Format normalization

### Summary Statistics
- File-level metrics overview
- Language distribution
- Complexity summaries
- Key findings highlights

## Implementation Steps
1. Create consolidation module
2. Add merge logic for different output types
3. Implement unified formatting
4. Add CLI options for consolidated output
5. Create template system for reports

## Success Criteria
- ✅ Single comprehensive output file
- ✅ No information loss during merge
- ✅ Configurable consolidation levels
- ✅ Maintains individual file outputs as option

## Estimated Effort
**Low-Medium** - 1-2 days of development
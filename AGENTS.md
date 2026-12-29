## Critical Rules When Modifying Files

### Small Changes Over Large Rewrites
- Always run `git diff` before and after making changes.
- Aim to minimize the size of the resulting `git diff` while completing the assigned task.
- Preserve the existing code style within each file unless a more specific rule applies.
- **NEVER** commit or stage changes in git.

### NEVER Overwrite Entire Files
### Use edit Instead of write
- **DO**: Use the `edit` tool to find and replace specific lines/text within a file. Use precise `before` and `after` patterns to avoid overwriting existing files.
- **NEVER**: Use the `write` tool unless explicitly requested; it overwrites the entire file.

### Read First, Write Last
- Always read the full file first using tree or cat before attempting modifications
- Understand the complete structure and context of what you're modifying
- Never make changes without reading the original file from disk


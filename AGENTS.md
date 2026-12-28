# Agent Working Context - Do Not Delete
# This file contains instructions for agents working with this repository

## Critical Rules When Modifying Files

### NEVER Overwrite Entire Files
- **DO**: Use edit tool to find and replace specific lines/text within a file
- **NEVER**: Write the entire file content over existing files unless explicitly requested
- The edit tool uses exact matching before making changes, so avoid write operations on complex configurations

### Use edit Instead of write
- For configuration files (especially nix), ALWAYS use the `edit` tool with precise `before` and `after` patterns
- Never use `write` to modify existing large files - it overwrites everything
- If you must use write, create parent directories first and provide complete file content only when sure

### Read First, Write Last
- Always read the full file first using tree or cat before attempting modifications
- Understand the complete structure and context of what you're modifying
- Never make changes without reading the original file from disk

### Backup Before Modifying
- Check git status before writing files that are tracked
- Use `git diff` to see what will change before committing
- Keep previous versions safe in case of mistakes

### Small Changes Over Large Rewrites
- Break large modifications into multiple small, focused changes
- Test each change individually before proceeding
- Larger rewrite operations have higher risk of introducing new errors

## Files to Be Careful With
- `/home/daneb/my_nixos/users/*/home.nix` - Do not overwrite entire files
- `/home/daneb/my_nixos/hm-modules/*.nix` - Complex nested structures
- `/home/daneb/my_nixos/modules/*.nix` - Use edit tool with precise patterns

## Common Mistakes to Avoid
1. Deleting entire sections that should be preserved (like librewolf settings)
2. Overwriting home.nix completely when just adding new configuration
3. Using write when edit would be more appropriate for incremental changes
4. Not reading the file before modifying

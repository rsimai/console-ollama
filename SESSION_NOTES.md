# Ollama Console Client - Session Notes

## Current State
- **Pure bash script** with minimal dependencies (curl, sed, grep, cut, tr)
- **Real-time streaming** output from Ollama API
- **Interactive model selection** with defaults
- **Persistent configuration** (`~/.ollama-console`)
- **Persistent context storage** (`~/.ollama-context`)
- **Command interface** (`/help`, `models`, `context`, `clear`, `quit`)
- **Think tag formatting** with line breaks
- **JSON parsing** using only sed (no Python/jq dependency)
- **Process substitution** to avoid subshell issues with variables

## Outstanding Issues
1. **Newline formatting** - `\n` sequences from JSON aren't converting to actual line breaks properly
2. **Code readability** - Multi-line code blocks appear on single lines
3. **Text formatting** - General formatting issues with structured content

## Key Technical Details
- Uses `printf '%b'` for escape sequence interpretation
- Streams via `while IFS= read -r line` with process substitution `< <(...)`
- Context persists between sessions automatically
- Pure shell JSON extraction with sed patterns
- Think tags get proper line breaks via placeholder replacement

## What We Tried for Newlines
- `echo -ne "$chunk"` - didn't work
- `printf '%s' "$chunk"` - didn't interpret escapes
- `printf '%b' "$chunk"` - still not working properly
- `sed 's/\\n/\n/g'` - converts but doesn't display as newlines
- Various combinations of the above

## Next Steps
The script is functional for basic chat but needs the newline formatting resolved for proper display of formatted content like code blocks. The core issue seems to be that `\n` sequences from the JSON response aren't being converted to actual line breaks in the terminal output.

## Files
- `ollama-chat.sh` - Main script
- `~/.ollama-console` - Config file (server, model)
- `~/.ollama-context` - Persistent conversation context
- `README.md` - Documentation
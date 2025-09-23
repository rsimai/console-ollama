# Ollama Console Client

Minimal console applications to interact with a local Ollama instance. Available in both Bash and Python versions.

## Versions

### Bash Version (`ollama-chat.sh`)
**Requirements:**
- `bash` shell
- `curl` command
- Running Ollama container

**Features:**
- Pure bash implementation
- Minimal dependencies
- Real-time streaming output
- Works on any Unix-like system

### Python Version (`ollama-chat.py`)
**Requirements:**
- Python 3.x
- Running Ollama container

**Features:**
- Smoother streaming output
- Better newline handling
- More reliable JSON parsing
- Uses only Python standard library

## Usage

Make scripts executable:
```bash
chmod +x ollama-chat.sh ollama-chat.py
```

Start chatting (either version):
```bash
./ollama-chat.sh
# or
./ollama-chat.py
```

Use specific model:
```bash
./ollama-chat.sh llama2
./ollama-chat.py llama2
```

Select model interactively:
```bash
./ollama-chat.sh -m
./ollama-chat.py -m
```

List available models:
```bash
./ollama-chat.sh --models
./ollama-chat.py --models
```

## Shared Features

Both versions provide identical functionality:
- **Real-time streaming** responses from Ollama
- **Interactive model selection** with defaults
- **Persistent conversation context** across sessions
- **Think tag formatting** with proper line breaks
- **Command interface** with help and context management
- **Configuration persistence** for server and model settings

## Configuration

Both scripts share the same config files:

**Config file** (`~/.ollama-console`):
```
server=http://localhost:11434
model=llama2
```

**Context file** (`~/.ollama-context`):
Stores conversation history automatically.

**Environment variable** (bash version only):
```bash
export OLLAMA_URL="http://localhost:11434"
./ollama-chat.sh
```

## Commands (Both Versions)

- `/help` - Show available commands
- `models` - List and select models
- `context` - Show conversation context
- `clear` - Clear conversation context
- `quit`, `exit`, `q` - Exit the application
- Any other text - Send as prompt to Ollama

## Which Version to Choose?

**Use Bash version if:**
- You prefer minimal dependencies
- Working on systems without Python
- Need maximum portability

**Use Python version if:**
- You want smoother streaming output
- Need better formatted text display
- Prefer more reliable JSON handling

## Podman Setup

If you need to start Ollama in a container:
```bash
podman run -d -v ollama:/root/.ollama -p 11434:11434 --name ollama ollama/ollama
podman exec -it ollama ollama pull llama2
```
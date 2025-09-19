# Ollama Console Client

Minimal console application to interact with a local Ollama instance running in a container.

## Requirements

- `bash` shell
- `curl` command
- Running Ollama container

## Usage

Make the script executable:
```bash
chmod +x ollama-chat.sh
```

Start chatting:
```bash
./ollama-chat.sh
```

Use specific model:
```bash
./ollama-chat.sh llama2
```

Select model interactively:
```bash
./ollama-chat.sh -m
```

List available models:
```bash
./ollama-chat.sh --models
```

## Configuration

The script creates a config file at `~/.ollama-console`:
```
server=http://localhost:11434
```

After first model selection:
```
server=http://localhost:11434
model=llama2
```

You can also set environment variables:
```bash
export OLLAMA_URL="http://localhost:11434"
./ollama-chat.sh
```

## Commands

- `/help` - Show available commands
- `models` - List and select models
- `context` - Show conversation context
- `clear` - Clear conversation context
- `quit`, `exit`, `q` - Exit the application
- Any other text - Send as prompt to Ollama

## Docker Setup

If you need to start Ollama in a container:
```bash
docker run -d -v ollama:/root/.ollama -p 11434:11434 --name ollama ollama/ollama
docker exec -it ollama ollama pull llama2
```
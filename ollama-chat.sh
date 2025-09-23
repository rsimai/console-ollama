#!/bin/bash

# Ollama Console Client
CONFIG_FILE="$HOME/.ollama-console"
CONTEXT_FILE="$HOME/.ollama-context"
CONTEXT=""

# Load/create config
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "server=http://localhost:11434" > "$CONFIG_FILE"
fi

# Ensure server setting exists
if ! grep -q "^server=" "$CONFIG_FILE" 2>/dev/null; then
    echo "server=http://localhost:11434" >> "$CONFIG_FILE"
fi

# Load config
OLLAMA_URL=$(grep "^server=" "$CONFIG_FILE" | cut -d'=' -f2)
OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"

# Load context from file
load_context() {
    if [[ -f "$CONTEXT_FILE" ]]; then
        CONTEXT=$(cat "$CONTEXT_FILE")
    fi
}

# Save context to file
save_context() {
    echo "$CONTEXT" > "$CONTEXT_FILE"
}

# Check if Ollama is running
check_ollama() {
    if ! curl -s "$OLLAMA_URL/api/version" >/dev/null 2>&1; then
        echo "Error: Cannot connect to Ollama at $OLLAMA_URL"
        echo "Make sure Ollama container is running"
        exit 1
    fi
}

# Get available models
get_models() {
    curl -s "$OLLAMA_URL/api/tags" | grep -o '"name":"[^"]*"' | cut -d'"' -f4
}

# List available models
list_models() {
    echo "Available models:"
    get_models | sed 's/^/  /'
}

# Select model
select_model() {
    local models=($(get_models))
    local default_model=$(grep "^model=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2)
    
    if [[ ${#models[@]} -eq 0 ]]; then
        echo "No models available. Pull a model first."
        exit 1
    fi
    
    echo "Available models:"
    for i in "${!models[@]}"; do
        local marker=""
        if [[ -n "$default_model" && "${models[i]}" == "$default_model" ]]; then
            marker=" (default)"
        fi
        echo "  $((i+1)). ${models[i]}$marker"
    done
    
    if [[ -n "$default_model" ]]; then
        echo -n "Select model [default: $default_model]: "
    else
        echo -n "Select model: "
    fi
    read -r choice
    
    if [[ -z "$choice" && -n "$default_model" ]]; then
        MODEL="$default_model"
    elif [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le ${#models[@]} ]]; then
        MODEL="${models[$((choice-1))]}"
    else
        MODEL="$choice"
    fi
    
    # Update config file
    grep -v "^model=" "$CONFIG_FILE" > "$CONFIG_FILE.tmp" 2>/dev/null || true
    echo "model=$MODEL" >> "$CONFIG_FILE.tmp"
    mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    echo "Using model: $MODEL"
}

# Send prompt to Ollama
send_prompt() {
    local prompt="$1"
    local full_prompt="$CONTEXT$prompt"
    
    # Escape quotes and newlines for JSON
    local escaped_prompt=$(echo "$full_prompt" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')
    
    local full_response=""
    

    
    while IFS= read -r line; do
        if [[ -n "$line" ]]; then
            # Extract response using sed only
            local chunk=$(echo "$line" | sed -n 's/.*"response":"\([^"]*\)".*/\1/p' | sed 's/\\u003c/</g; s/\\u003e/>/g')
            if [[ -n "$chunk" ]]; then
                # Convert \n to actual newlines and add breaks around think tags
                local display_chunk="$chunk"
                display_chunk=$(echo "$display_chunk" | sed 's/<think>/<think>\n/g' | sed 's/<\/think>/<\/think>\n/g')
                
                # Store displayed output for context
                full_response="$full_response$display_chunk"
                
                # Output with proper newline handling
                printf '%b' "$display_chunk"
            fi
        fi
    done < <(curl -s "$OLLAMA_URL/api/generate" \
        -H "Content-Type: application/json" \
        -d "{\"model\":\"$MODEL\",\"prompt\":\"$escaped_prompt\",\"stream\":true}")
    echo
    

    
    CONTEXT="${CONTEXT}Human: $prompt

Assistant: $full_response

"
}

# Main chat loop
chat() {
    echo
    echo "Ollama Console Chat"
    echo "Host: $OLLAMA_URL"
    echo "Model: $MODEL"
    echo "Type '/help' for commands"
    echo "----------------------------------------"
    
    while true; do
        echo -n "> "
        read -r input
        
        case "$input" in
            "quit"|"exit"|"q")
                echo "Goodbye!"
                break
                ;;
            "models")
                select_model
                ;;
            "clear")
                CONTEXT=""
                save_context
                echo "Context cleared."
                ;;
            "context")
                if [[ -z "$CONTEXT" ]]; then
                    echo "No context."
                else
                    echo "Current context:"
                    echo "$CONTEXT"
                fi
                ;;
            "/help")
                echo "Commands:"
                echo "  /help     - Show this help"
                echo "  models    - List available models"
                echo "  context   - Show conversation context"
                echo "  clear     - Clear conversation context"
                echo "  quit/exit - Exit the application"
                ;;
            "")
                continue
                ;;
            *)
                echo "Thinking..."
                send_prompt "$input"
                save_context
                echo
                ;;
        esac
    done
}

# Main execution
main() {
    load_context
    check_ollama
    
    if [[ "$1" == "--models" ]]; then
        list_models
        exit 0
    fi
    
    if [[ "$1" == "-m" ]]; then
        select_model
    elif [[ -n "$1" ]]; then
        MODEL="$1"
        # Update config file
        grep -v "^model=" "$CONFIG_FILE" > "$CONFIG_FILE.tmp" 2>/dev/null || true
        echo "model=$MODEL" >> "$CONFIG_FILE.tmp"
        mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    else
        # Check if model is set in config
        MODEL=$(grep "^model=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2)
        if [[ -z "$MODEL" ]]; then
            select_model
        fi
    fi
    
    chat
}

main "$@"
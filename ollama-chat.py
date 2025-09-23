#!/usr/bin/env python3

import json
import os
import sys
import urllib.request
import urllib.parse
import urllib.error

CONFIG_FILE = os.path.expanduser("~/.ollama-console")
CONTEXT_FILE = os.path.expanduser("~/.ollama-context")

class OllamaClient:
    def __init__(self):
        self.context = ""
        self.config = {}
        self.load_config()
        self.load_context()
    
    def load_config(self):
        if not os.path.exists(CONFIG_FILE):
            with open(CONFIG_FILE, 'w') as f:
                f.write("server=http://localhost:11434\n")
        
        with open(CONFIG_FILE, 'r') as f:
            for line in f:
                if '=' in line:
                    key, value = line.strip().split('=', 1)
                    self.config[key] = value
        
        if 'server' not in self.config:
            self.config['server'] = "http://localhost:11434"
    
    def load_context(self):
        if os.path.exists(CONTEXT_FILE):
            with open(CONTEXT_FILE, 'r') as f:
                self.context = f.read()
    
    def save_context(self):
        with open(CONTEXT_FILE, 'w') as f:
            f.write(self.context)
    
    def save_config(self):
        with open(CONFIG_FILE, 'w') as f:
            for key, value in self.config.items():
                f.write(f"{key}={value}\n")
    
    def check_ollama(self):
        try:
            url = f"{self.config['server']}/api/version"
            urllib.request.urlopen(url, timeout=5)
            return True
        except:
            return False
    
    def get_models(self):
        try:
            url = f"{self.config['server']}/api/tags"
            response = urllib.request.urlopen(url)
            data = json.loads(response.read().decode())
            return [model['name'] for model in data.get('models', [])]
        except:
            return []
    
    def list_models(self):
        models = self.get_models()
        print("Available models:")
        for model in models:
            print(f"  {model}")
    
    def select_model(self):
        models = self.get_models()
        if not models:
            print("No models available. Pull a model first.")
            sys.exit(1)
        
        default_model = self.config.get('model', '')
        
        print("Available models:")
        for i, model in enumerate(models, 1):
            marker = " (default)" if model == default_model else ""
            print(f"  {i}. {model}{marker}")
        
        if default_model:
            prompt = f"Select model [default: {default_model}]: "
        else:
            prompt = "Select model: "
        
        choice = input(prompt).strip()
        
        if not choice and default_model:
            model = default_model
        elif choice.isdigit() and 1 <= int(choice) <= len(models):
            model = models[int(choice) - 1]
        else:
            model = choice
        
        self.config['model'] = model
        self.save_config()
        print(f"Using model: {model}")
        return model
    
    def send_prompt(self, prompt):
        full_prompt = self.context + prompt
        
        data = {
            "model": self.config['model'],
            "prompt": full_prompt,
            "stream": True
        }
        
        req = urllib.request.Request(
            f"{self.config['server']}/api/generate",
            data=json.dumps(data).encode(),
            headers={'Content-Type': 'application/json'}
        )
        
        full_response = ""
        
        try:
            with urllib.request.urlopen(req) as response:
                for line in response:
                    if line.strip():
                        chunk_data = json.loads(line.decode())
                        chunk = chunk_data.get('response', '')
                        if chunk:
                            # Add breaks around think tags
                            if '<think>' in chunk:
                                chunk = chunk.replace('<think>', '<think>\n')
                            if '</think>' in chunk:
                                chunk = chunk.replace('</think>', '</think>\n')
                            
                            full_response += chunk
                            print(chunk, end='', flush=True)
        except Exception as e:
            print(f"\nError: {e}")
            return
        
        print()  # Final newline
        
        self.context += f"Human: {prompt}\n\nA: {full_response}\n\n"
        self.save_context()
    
    def clear_context(self):
        self.context = ""
        self.save_context()
        print("Context cleared.")
    
    def show_context(self):
        if not self.context:
            print("No context.")
        else:
            print("Current context:")
            print(self.context)
    
    def show_help(self):
        print("Commands:")
        print("  /help     - Show this help")
        print("  models    - List available models")
        print("  context   - Show conversation context")
        print("  clear     - Clear conversation context")
        print("  quit/exit - Exit the application")
    
    def chat(self):
        print()
        print("Ollama Console Chat")
        print(f"Host: {self.config['server']}")
        print(f"Model: {self.config.get('model', 'Not set')}")
        print("Type '/help' for commands")
        print("----------------------------------------")
        
        while True:
            try:
                user_input = input("> ").strip()
                
                if user_input.lower() in ['quit', 'exit', 'q']:
                    print("Goodbye!")
                    break
                elif user_input == 'models':
                    self.select_model()
                elif user_input == 'clear':
                    self.clear_context()
                elif user_input == 'context':
                    self.show_context()
                elif user_input == '/help':
                    self.show_help()
                elif user_input == '':
                    continue
                else:
                    print("Thinking...")
                    self.send_prompt(user_input)
                    print()
            except KeyboardInterrupt:
                print("\nGoodbye!")
                break
            except EOFError:
                print("\nGoodbye!")
                break
    
    def run(self, args):
        if not self.check_ollama():
            print(f"Error: Cannot connect to Ollama at {self.config['server']}")
            print("Make sure Ollama container is running")
            sys.exit(1)
        
        if len(args) > 1 and args[1] == '--models':
            self.list_models()
            return
        
        if len(args) > 1 and args[1] == '-m':
            self.select_model()
        elif len(args) > 1:
            self.config['model'] = args[1]
            self.save_config()
        elif 'model' not in self.config:
            self.select_model()
        
        self.chat()

if __name__ == "__main__":
    client = OllamaClient()
    client.run(sys.argv)
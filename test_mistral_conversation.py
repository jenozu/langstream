"""Test Mistral conversation SLM"""
import sys
import os

sys.path.insert(0, os.path.abspath('french_a1_tutor_mvp/french_a1_tutor'))

from modules.slm.conversation_slm import ConversationSLM

def test_conversation():
    print("Testing Mistral Conversation SLM...")
    slm = ConversationSLM()
    
    print(f"Model: {slm.model_name}")
    print(f"Path: {slm.model_path}")
    
    if not slm.load_model():
        print("Failed to load model")
        return
    
    print("Model loaded successfully\n")
    
    # Test 1: Simple greeting
    print("Test 1: Simple greeting")
    history = []
    reply = slm.generate_reply(history, "Bonjour!", "Meeting new friend in Montreal cafe")
    print(f"User: Bonjour!")
    print(f"Tutor: {reply}\n")
    
    # Test 2: With conversation history
    print("Test 2: With history")
    history = [("user", "Bonjour!"), ("assistant", "Bonjour! Je vais bien, et toi?")]
    reply = slm.generate_reply(history, "Je m'appelle Marie", "Meeting new friend")
    print(f"User: Je m'appelle Marie")
    print(f"Tutor: {reply}\n")
    
    # Test 3: Cafe scenario
    print("Test 3: Cafe scenario")
    history = []
    reply = slm.generate_reply(history, "Je voudrais un café, s'il vous plaît", "At a cafe")
    print(f"User: Je voudrais un café, s'il vous plaît")
    print(f"Tutor: {reply}\n")
    
    print("All tests completed!")

if __name__ == "__main__":
    test_conversation()


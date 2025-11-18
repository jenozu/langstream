# SLM Integration Quick Start Example
## Implementing Quiz Generation SLM (Phase 1.1)

This guide shows you exactly how to implement the first SLM (Quiz Generation) as a proof of concept.

---

## Step 1: Install Dependencies

```bash
pip install llama-cpp-python  # For GGUF models (CPU/GPU)
# OR
pip install transformers accelerate bitsandbytes  # For HuggingFace models
```

---

## Step 2: Download TinyLlama Model

```bash
# Download quantized TinyLlama-1.1B (Q4, ~650MB)
# Option A: Using huggingface-hub
python -c "from huggingface_hub import hf_hub_download; hf_hub_download(repo_id='TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF', filename='tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf', local_dir='models/slm')"

# Option B: Manual download
# Visit: https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF
# Download: tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf
# Place in: french_a1_tutor_mvp/french_a1_tutor/models/slm/
```

---

## Step 3: Create Base SLM Module

Create `french_a1_tutor_mvp/french_a1_tutor/modules/slm/__init__.py`:
```python
from modules.slm.quiz_slm import QuizSLM
from modules.slm.base_slm import BaseSLM

__all__ = ['QuizSLM', 'BaseSLM']
```

---

## Step 4: Create Base SLM Class

Create `french_a1_tutor_mvp/french_a1_tutor/modules/slm/base_slm.py`:
```python
from abc import ABC, abstractmethod
from typing import Optional, Dict, Any

class BaseSLM(ABC):
    """Base class for all specialized SLMs"""
    
    def __init__(self, model_name: str, model_path: Optional[str] = None):
        self.model_name = model_name
        self.model_path = model_path
        self.model = None
        self.tokenizer = None
        self.loaded = False
    
    @abstractmethod
    def load_model(self):
        """Load the SLM model"""
        pass
    
    @abstractmethod
    def generate(self, prompt: str, **kwargs) -> str:
        """Generate text from prompt"""
        pass
    
    def is_available(self) -> bool:
        """Check if model is loaded and ready"""
        return self.loaded and self.model is not None
    
    def unload_model(self):
        """Unload model to free memory"""
        self.model = None
        self.tokenizer = None
        self.loaded = False
```

---

## Step 5: Implement Quiz SLM

Create `french_a1_tutor_mvp/french_a1_tutor/modules/slm/quiz_slm.py`:
```python
import os
from typing import Dict, Any, Optional
from modules.slm.base_slm import BaseSLM

try:
    from llama_cpp import Llama
    LLAMA_CPP_AVAILABLE = True
except ImportError:
    LLAMA_CPP_AVAILABLE = False

class QuizSLM(BaseSLM):
    """Specialized SLM for generating quiz questions"""
    
    def __init__(self):
        model_path = "models/slm/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf"
        super().__init__("TinyLlama-1.1B", model_path)
        self.max_tokens = 150
        self.temperature = 0.7
    
    def load_model(self):
        """Load TinyLlama model using llama-cpp-python"""
        if not LLAMA_CPP_AVAILABLE:
            return False
        
        if not os.path.exists(self.model_path):
            print(f"Model not found at {self.model_path}")
            return False
        
        try:
            self.model = Llama(
                model_path=self.model_path,
                n_ctx=512,  # Context window
                n_threads=4,  # CPU threads
                verbose=False
            )
            self.loaded = True
            return True
        except Exception as e:
            print(f"Failed to load model: {e}")
            return False
    
    def generate(self, prompt: str, **kwargs) -> str:
        """Generate quiz question from prompt"""
        if not self.is_available():
            return ""
        
        # Format prompt for TinyLlama chat format
        formatted_prompt = f"<|user|>\n{prompt}\n<|assistant|>\n"
        
        try:
            response = self.model(
                formatted_prompt,
                max_tokens=kwargs.get('max_tokens', self.max_tokens),
                temperature=kwargs.get('temperature', self.temperature),
                stop=["<|user|>", "\n\n\n"],
                echo=False
            )
            
            generated_text = response['choices'][0]['text'].strip()
            return generated_text
        except Exception as e:
            print(f"Generation error: {e}")
            return ""
    
    def generate_quiz_question(self, word: Dict[str, str], question_type: str = "multiple_choice") -> Dict[str, Any]:
        """Generate a quiz question for a vocabulary word"""
        
        if question_type == "multiple_choice":
            prompt = f"""Generate a multiple-choice French quiz question in this exact format:

Question: What does '{word['french']}' mean in English?
A) [correct translation]
B) [wrong option 1]
C) [wrong option 2]
D) [wrong option 3]

The word '{word['french']}' means '{word['english']}'.
Generate 3 plausible wrong answers related to French A1 vocabulary.
Only output the question and options, nothing else."""
        
        elif question_type == "translation":
            prompt = f"""Generate a French translation question:

Translate to French: "{word['english']}"
The correct answer is: {word['french']}

Provide a brief hint if needed."""
        
        else:
            prompt = f"Generate a quiz question about the French word '{word['french']}' which means '{word['english']}'."
        
        generated = self.generate(prompt)
        
        # Parse the generated text (simple parsing - improve this)
        # For now, return structured format
        return {
            'generated_text': generated,
            'word': word,
            'type': question_type,
            'source': 'slm'
        }
```

---

## Step 6: Integrate into Quiz Engine

Update `french_a1_tutor_mvp/french_a1_tutor/modules/quiz/quiz_engine.py`:

Add at the top:
```python
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), '..'))

# Try to import SLM, but don't fail if unavailable
try:
    from modules.slm.quiz_slm import QuizSLM
    SLM_AVAILABLE = True
except ImportError:
    SLM_AVAILABLE = False
    QuizSLM = None
```

Add to `__init__` method:
```python
def __init__(self, data_dir: str = "data"):
    # ... existing code ...
    
    # Initialize SLM if available (lazy loading)
    self.slm = None
    self.slm_enabled = False
    if SLM_AVAILABLE:
        try:
            self.slm = QuizSLM()
            # Don't load model yet - load on first use
            self.slm_enabled = True
        except Exception as e:
            print(f"SLM initialization failed: {e}")
            self.slm_enabled = False
```

Update `generate_multiple_choice_question` method:
```python
def generate_multiple_choice_question(self) -> Dict[str, Any]:
    """Generate a multiple choice question (with SLM fallback to templates)"""
    
    # Try SLM generation first if available
    if self.slm_enabled and self.slm:
        # Ensure model is loaded
        if not self.slm.is_available():
            if not self.slm.load_model():
                # Fall back to template method
                return self._generate_template_question()
        
        # Get random word
        correct_word = random.choice(self.vocabulary)
        
        # Generate question with SLM
        slm_result = self.slm.generate_quiz_question(correct_word, "multiple_choice")
        
        if slm_result.get('generated_text'):
            # Parse SLM output (you'll need to implement parsing)
            # For now, fall back if parsing fails
            try:
                # TODO: Implement parser for SLM output
                parsed_question = self._parse_slm_question(slm_result)
                if parsed_question:
                    return parsed_question
            except:
                pass
    
    # Fall back to original template method
    return self._generate_template_question()

def _generate_template_question(self) -> Dict[str, Any]:
    """Original template-based question generation (fallback)"""
    correct_word = random.choice(self.vocabulary)
    
    same_category = [w for w in self.vocabulary 
                    if w.get("category") == correct_word.get("category") 
                    and w != correct_word]
    if len(same_category) >= 3:
        wrong_answers = random.sample(same_category, 3)
    else:
        wrong_answers = random.sample([w for w in self.vocabulary if w != correct_word], 3)
    
    options = [correct_word["english"]] + [w["english"] for w in wrong_answers]
    random.shuffle(options)
    
    return {
        "question": f"What does '{correct_word['french']}' mean?",
        "options": options,
        "correct": options.index(correct_word["english"]),
        "french_word": correct_word["french"],
        "source": "template"  # Track which method was used
    }

def _parse_slm_question(self, slm_result: Dict[str, Any]) -> Optional[Dict[str, Any]]:
    """Parse SLM-generated question into structured format"""
    # TODO: Implement proper parsing
    # This is a placeholder - you'll need to parse the generated text
    # and extract question, options, and correct answer
    
    generated_text = slm_result['generated_text']
    word = slm_result['word']
    
    # Simple parsing example (improve this):
    if "Question:" in generated_text:
        # Extract question
        # Extract options (A, B, C, D)
        # Determine correct answer
        pass
    
    return None  # Return None to trigger fallback
```

---

## Step 7: Test the Integration

Create test script `test_quiz_slm.py`:
```python
import sys
sys.path.append('french_a1_tutor_mvp/french_a1_tutor')

from modules.slm.quiz_slm import QuizSLM
from modules.quiz.quiz_engine import QuizEngine

# Test SLM directly
print("Testing QuizSLM...")
slm = QuizSLM()

if slm.load_model():
    print("✅ Model loaded successfully")
    
    test_word = {
        'french': 'bonjour',
        'english': 'hello',
        'category': 'greetings'
    }
    
    result = slm.generate_quiz_question(test_word, "multiple_choice")
    print(f"Generated: {result['generated_text']}")
else:
    print("❌ Failed to load model")

# Test integrated QuizEngine
print("\nTesting QuizEngine with SLM...")
engine = QuizEngine()

question = engine.generate_multiple_choice_question()
print(f"Question: {question['question']}")
print(f"Options: {question['options']}")
print(f"Source: {question.get('source', 'unknown')}")
```

Run:
```bash
cd french_a1_tutor_mvp/french_a1_tutor
python test_quiz_slm.py
```

---

## Step 8: Monitor and Iterate

1. **Track Usage:**
   - Log when SLM is used vs template fallback
   - Measure latency (target: <100ms)

2. **Quality Assessment:**
   - Manually review generated questions
   - Check grammar and relevance
   - Collect user feedback

3. **Improve:**
   - Fine-tune on quiz-specific dataset
   - Better prompt engineering
   - Improve parsing logic

---

## Next Steps After This Proof of Concept

Once Quiz SLM is working:
1. ✅ Move to Phase 1.2 (Grammar Tips with RAG)
2. ✅ Then Phase 2 (Conversation Partner)
3. ✅ Continue following the main roadmap

---

## Troubleshooting

### Model won't load
- Check file path: `models/slm/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf`
- Verify llama-cpp-python installed: `pip install llama-cpp-python`
- Try CPU-only build: `CMAKE_ARGS="-DLLAMA_BLAS=ON" pip install llama-cpp-python`

### Slow inference
- Reduce `n_ctx` (context window)
- Use quantized Q4 or Q8 models
- Consider GPU acceleration (if available)

### Poor quality output
- Improve prompts (few-shot examples)
- Fine-tune on quiz-specific dataset
- Use larger model (Mistral-7B) if quality is critical

---

## Quick Reference

**Model Download:**
```bash
# Using huggingface-cli
pip install huggingface-hub
huggingface-cli download TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf --local-dir models/slm
```

**Check Installation:**
```python
from llama_cpp import Llama
print("✅ llama-cpp-python installed")
```

**Test Model:**
```python
from llama_cpp import Llama
llm = Llama(model_path="models/slm/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf")
response = llm("Hello, how are you?", max_tokens=50)
print(response['choices'][0]['text'])
```

---

This example gets you started with your first SLM integration. Once this works, you can expand to other use cases following the same pattern!


# SLM Migration Roadmap for LangStream
## Replacing Planned LLMs with Specialized Small Language Models

**Date:** January 2025  
**Based on:** ["Small Language Models are the Future of Agentic AI"](https://arxiv.org/pdf/2506.02153) by NVIDIA Research

---

## Executive Summary

Your LangStream app currently has **zero LLMs implemented** - it's entirely rule-based. This is a perfect opportunity to build an **SLM-first architecture** from the ground up, avoiding the costly migration that many apps will need later.

**Key Finding:** Based on the NVIDIA paper's analysis and your codebase audit, we estimate **85-95% of planned LLM tasks can be handled by specialized SLMs** - significantly more cost-effective, faster, and privacy-preserving than centralized LLM APIs.

---

## Current State Analysis

### ✅ What's Already Optimized
- **TTS/STT**: Using `faster-whisper` (Whisper models are already SLMs: 39M-1.5B params)
- **Voice Pipeline**: Already using efficient local models
- **No LLM Dependencies**: Clean codebase with no OpenAI/Anthropic API calls

### 📋 Planned LLM Use Cases (From Documentation)
Based on `Pasted_content_01.txt` and `Pasted_content_02.txt`, planned LLM usage includes:

1. **Dynamic Quiz Generation** (Currently: template-based)
2. **AI Conversation Partner** (Currently: fixed script dialogues)
3. **Story Generation** (Currently: static JSON files)
4. **Grammar/Culture Tips** (Currently: static JSON)
5. **Content Personalization** (Not yet implemented)
6. **Ambient Mode - Free Conversation** (Mentioned but not implemented)

---

## SLM Replacement Strategy

### Philosophy
Following the NVIDIA paper's recommendations:
- **Task-Specific Models**: Each specialized task gets its own fine-tuned SLM
- **Heterogeneous System**: Multiple small models working together (vs one large model)
- **Default SLM, LLM as Fallback**: Use SLMs by default, fall back to LLMs only for edge cases

### Task Categorization & SLM Suitability

| Task | Current Method | LLM Planned? | SLM Suitable? | Replacement Potential |
|------|---------------|--------------|----------------|----------------------|
| Quiz Generation | Template-based | ✅ Yes | ✅ **95%** | High - very constrained domain |
| Conversation Partner | Fixed scripts | ✅ Yes | ✅ **90%** | High - A1 level is constrained |
| Grammar Tips | Static JSON | ✅ Yes | ✅ **100%** | Very High - can use RAG or tiny model |
| Story Generation | Static JSON | ✅ Yes | ⚠️ **80%** | Moderate - needs creative generation |
| Content Personalization | None | ✅ Planned | ✅ **85%** | High - can use embeddings + small model |
| Pronunciation Scoring | Rule-based | ❌ No | ✅ N/A | Already using Whisper (SLM) |

**Overall Replacement Potential: ~90%**

---

## Recommended SLM Models by Task

### 1. Conversation Partner (Highest Priority)
**Recommended:** Mistral-7B-Instruct-v0.2 or Phi-3-mini-4k-instruct

**Why:**
- Mistral-7B: Excellent French capabilities, 7B params (runs on 8GB+ VRAM)
- Phi-3-mini: 3.8B params, very efficient, good multilingual support
- Both support instruction following and can be fine-tuned for A1-level French

**Implementation:**
```python
# modules/slm/conversation_slm.py
Model: Mistral-7B-Instruct (quantized Q4_GGUF)
Use Case: Generate French conversation responses for A1 learners
Input: User message + conversation context + A1 level constraint
Output: Appropriate French response at A1 level
Latency Target: <200ms
```

**Fine-Tuning Data Needed:**
- French A1 conversation pairs (2000+ examples)
- A1-appropriate vocabulary only
- Quebec-specific expressions (optional)

---

### 2. Quiz Generation (High Priority - Quick Win)
**Recommended:** TinyLlama-1.1B or GPT-2-small (124M)

**Why:**
- TinyLlama: Very fast inference (~50ms), sufficient for templated quiz generation
- GPT-2-small: Even smaller, perfect for fill-in-the-blank questions
- These tasks are highly constrained - perfect for small models

**Implementation:**
```python
# modules/slm/quiz_slm.py
Model: TinyLlama-1.1B (fine-tuned on quiz templates)
Use Case: Generate multiple-choice, fill-in-blank, translation questions
Input: Vocabulary word + category + difficulty level
Output: Question with options and correct answer
Latency Target: <100ms
```

**Fine-Tuning Data Needed:**
- Quiz question templates (1000+ examples)
- A1 vocabulary-focused questions
- Multiple question types (MCQ, fill-blank, translation)

---

### 3. Grammar Tips (Medium Priority - Easy Win)
**Recommended:** GPT-2-small (124M) or Retrieval-Augmented Generation (RAG)

**Why:**
- Very constrained task - explaining A1 grammar points
- Can use tiny model or even retrieval from static database
- RAG approach: Embed grammar tips, retrieve based on user context

**Implementation:**
```python
# modules/slm/grammar_slm.py
Model: GPT-2-small OR RAG (sentence-transformers + static DB)
Use Case: Generate contextual grammar explanations
Input: User's current word/phrase + error context
Output: A1-appropriate grammar tip
Latency Target: <150ms
```

**Alternative Approach (Recommended):**
- Use RAG with sentence-transformers (embedding model ~100MB)
- Retrieve relevant grammar tips from curated database
- No generation needed - more reliable, instant responses

---

### 4. Story Generation (Lower Priority)
**Recommended:** Mistral-7B-Instruct or keep static for now

**Why:**
- More creative task requires larger model
- Lower frequency use case
- Could start with static + LLM fallback, migrate to SLM later

**Implementation:**
```python
# modules/slm/story_slm.py
Model: Mistral-7B-Instruct (quantized)
Use Case: Generate A1-level French stories with vocabulary constraints
Input: Theme + vocabulary list + length target
Output: Simple story at A1 level
Latency Target: <500ms (acceptable for story generation)
```

**Consideration:** May want to keep static stories for Phase 1, add SLM generation in Phase 2

---

## Implementation Architecture

### Directory Structure
```
french_a1_tutor_mvp/french_a1_tutor/
├── modules/
│   ├── slm/                          # NEW: SLM module directory
│   │   ├── __init__.py
│   │   ├── base_slm.py               # Base class for all SLMs
│   │   ├── conversation_slm.py       # Mistral-7B for dialogue
│   │   ├── quiz_slm.py               # TinyLlama for questions
│   │   ├── grammar_slm.py            # GPT-2-small or RAG
│   │   ├── story_slm.py              # Mistral-7B for narratives
│   │   ├── model_manager.py          # Model loading/caching
│   │   └── inference_engine.py      # Unified inference interface
│   ├── quiz/                         # EXISTING: Update to use SLM
│   ├── conversation/                 # EXISTING: Update to use SLM
│   └── ...
```

### Base SLM Interface
```python
# modules/slm/base_slm.py
from abc import ABC, abstractmethod

class BaseSLM(ABC):
    """Base class for all specialized SLMs"""
    
    def __init__(self, model_name: str, quantized: bool = True):
        self.model_name = model_name
        self.quantized = quantized
        self.model = None
        self.tokenizer = None
    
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
        return self.model is not None
```

### Model Manager (Singleton Pattern)
```python
# modules/slm/model_manager.py
class SLMManager:
    """Manages loading and caching of multiple SLMs"""
    
    _instance = None
    
    def __init__(self):
        self.models = {}
        self.load_strategy = "lazy"  # or "eager"
    
    def get_model(self, model_type: str) -> BaseSLM:
        """Get or load a specific SLM model"""
        if model_type not in self.models:
            self.models[model_type] = self._load_model(model_type)
        return self.models[model_type]
```

---

## Phased Implementation Plan

### Phase 1: Quick Wins (Weeks 1-3)
**Goal:** Prove SLM value with low-risk, high-impact implementations

#### 1.1 Quiz Generation SLM ⭐ HIGH PRIORITY
- **Model:** TinyLlama-1.1B (quantized)
- **Integration:** `modules/quiz/quiz_engine.py`
- **Effort:** 1 week
- **Impact:** Immediate variety in quiz questions, zero API costs
- **Fallback:** Current template system if SLM unavailable

**Tasks:**
- [ ] Download TinyLlama-1.1B quantized model
- [ ] Create fine-tuning dataset (500+ quiz examples)
- [ ] Fine-tune model with LoRA
- [ ] Integrate into `QuizEngine.generate_multiple_choice_question()`
- [ ] A/B test: SLM vs templates
- [ ] Update `app.py` to use SLM quiz generation

#### 1.2 Grammar Tips with RAG ⭐ EASY WIN
- **Model:** sentence-transformers/all-MiniLM-L6-v2 (~80MB)
- **Integration:** Create new `modules/slm/grammar_slm.py`
- **Effort:** 3 days
- **Impact:** Contextual grammar tips, no generation needed

**Tasks:**
- [ ] Install sentence-transformers
- [ ] Embed existing grammar tips database
- [ ] Create retrieval function based on user context
- [ ] Replace static `get_grammar_tip()` calls
- [ ] Test retrieval quality

---

### Phase 2: Core Features (Weeks 4-8)
**Goal:** Replace main conversation functionality

#### 2.1 Conversation Partner SLM ⭐ HIGHEST PRIORITY
- **Model:** Mistral-7B-Instruct-v0.2 (Q4 quantized)
- **Integration:** `components/conversation/conversation_mode.py`
- **Effort:** 3-4 weeks
- **Impact:** True free-form conversation practice

**Tasks:**
- [ ] Download Mistral-7B-Instruct (quantized)
- [ ] Create French A1 conversation training dataset (2000+ pairs)
- [ ] Fine-tune with LoRA/QLoRA for A1-appropriate responses
- [ ] Implement conversation context management
- [ ] Add grammar correction capability
- [ ] Update `ConversationMode` to use SLM instead of fixed scripts
- [ ] Implement fallback to script-based for offline/low-power
- [ ] Add A1 level enforcement (vocabulary constraints)
- [ ] Test conversation quality and appropriateness

**Fine-Tuning Data Requirements:**
```
Format: JSONL
{
  "instruction": "You are a French tutor. Respond to A1 learners simply.",
  "input": "Bonjour! Comment allez-vous?",
  "output": "Bonjour! Je vais très bien, merci! Et vous?"
}
```

#### 2.2 Ambient Mode with SLM
- **Model:** Same as Conversation Partner (Mistral-7B)
- **Integration:** Implement full ambient mode
- **Effort:** 1 week
- **Impact:** Continuous conversation practice

**Tasks:**
- [ ] Implement real-time voice-to-voice conversation
- [ ] Add pause detection and response triggering
- [ ] Integrate with existing STT/TTS pipeline
- [ ] Add conversation history management

---

### Phase 3: Enhancements (Weeks 9-12)
**Goal:** Advanced features and optimization

#### 3.1 Story Generation SLM
- **Model:** Mistral-7B-Instruct (shared with conversation)
- **Integration:** New story generation endpoint
- **Effort:** 2 weeks
- **Impact:** Dynamic story creation based on learned vocabulary

**Tasks:**
- [ ] Fine-tune Mistral-7B on A1 French stories
- [ ] Add vocabulary constraint injection
- [ ] Implement story generation API
- [ ] Add comprehension question generation

#### 3.2 Content Personalization
- **Model:** Embeddings (sentence-transformers) + small generation model
- **Integration:** Adaptive content selection
- **Effort:** 1 week
- **Impact:** Personalized lesson paths

**Tasks:**
- [ ] Embed all lessons/vocabulary
- [ ] Implement similarity-based content recommendation
- [ ] Add difficulty adjustment based on performance

---

### Phase 4: Optimization (Weeks 13-16)
**Goal:** Performance and cost optimization

#### 4.1 Model Optimization
- **Tasks:**
  - [ ] Quantize all models to Q4/Q8 for faster inference
  - [ ] Implement model caching strategies
  - [ ] Add batch inference where possible
  - [ ] Profile and optimize hot paths

#### 4.2 Performance Monitoring
- **Tasks:**
  - [ ] Add latency monitoring
  - [ ] Track model accuracy metrics
  - [ ] Implement user feedback collection
  - [ ] A/B testing framework

---

## Technical Requirements

### Hardware Requirements
- **Minimum:** CPU-only inference (slower but functional)
  - Recommended: 16GB RAM, 4+ CPU cores
  - Models: Quantized Q4 (smaller, faster)
  
- **Recommended:** GPU acceleration
  - NVIDIA GPU with 8GB+ VRAM (for Mistral-7B)
  - Or: CPU with 32GB+ RAM for large models

### Software Dependencies
```python
# Add to requirements.txt
# SLM Framework Options (choose one):
llama-cpp-python>=0.2.0        # For GGUF models (CPU/GPU)
# OR
transformers>=4.30.0            # HuggingFace models
accelerate>=0.20.0
bitsandbytes>=0.41.0            # For quantization
# OR
vllm>=0.2.0                     # Fast inference server

# For fine-tuning:
peft>=0.5.0                     # LoRA/QLoRA
datasets>=2.12.0

# For RAG (grammar tips):
sentence-transformers>=2.2.0
faiss-cpu>=1.7.4                # Vector search
```

### Model Storage
- **Location:** `models/slm/` directory
- **Size Estimates:**
  - TinyLlama-1.1B (Q4): ~650MB
  - Mistral-7B-Instruct (Q4): ~4.2GB
  - GPT-2-small: ~500MB
  - Embedding models: ~80-200MB each

**Total Storage Needed:** ~6-7GB for all models

---

## Fine-Tuning Strategy

### Data Collection
1. **Conversation Data:**
   - Extract from existing fixed scripts
   - Generate variations with templates
   - Collect real A1 learner conversations (if available)
   - Target: 2000+ conversation pairs

2. **Quiz Data:**
   - Convert existing template quizzes to training format
   - Generate variations programmatically
   - Target: 1000+ question examples

3. **Story Data:**
   - Use existing static stories as base
   - Create variations at A1 level
   - Target: 500+ story examples

### Fine-Tuning Process
```python
# Using LoRA for efficient fine-tuning
from peft import LoraConfig, get_peft_model

lora_config = LoraConfig(
    r=16,                          # Rank
    lora_alpha=32,
    target_modules=["q_proj", "v_proj"],
    lora_dropout=0.05,
    bias="none",
    task_type="CAUSAL_LM"
)

# Apply LoRA to base model
model = get_peft_model(base_model, lora_config)

# Fine-tune on specialized dataset
# Much faster than full fine-tuning, requires less GPU memory
```

### Quality Metrics
- **Conversation SLM:**
  - A1 vocabulary compliance (>95%)
  - Response appropriateness (human evaluation)
  - Latency (<200ms)

- **Quiz SLM:**
  - Question grammatical correctness (>98%)
  - Question relevance to vocabulary
  - Answer accuracy (correct answer key)

---

## Cost Analysis

### Current State (Rule-Based)
- **Cost:** $0 (local processing)
- **Latency:** <50ms (templates)
- **Limitation:** Low variety, no personalization

### Hypothetical LLM Approach
- **Cost:** ~$0.03 per 1K tokens × 1000 users × 50 queries/day = **$1,500/day**
- **Latency:** 500-2000ms (API roundtrip)
- **Dependency:** Internet required, privacy concerns

### SLM Approach (Recommended)
- **One-time Cost:** 
  - Model downloads: Free (open source)
  - Fine-tuning compute: ~$50-200 (one-time, cloud GPU rental)
  - **Total: ~$200 one-time**
  
- **Ongoing Cost:** $0 (local inference)
- **Latency:** 50-200ms (local processing)
- **Privacy:** Complete (all processing local)

**ROI:** Pays for itself in <1 day compared to LLM API approach

---

## Migration Checklist

### Pre-Migration
- [x] Audit current codebase for LLM usage
- [x] Identify all planned LLM use cases
- [ ] Determine hardware capabilities (GPU vs CPU)
- [ ] Allocate storage for model files (~7GB)
- [ ] Set up fine-tuning environment (if doing custom training)

### Phase 1 Checklist
- [ ] Install SLM inference libraries (llama-cpp-python or vLLM)
- [ ] Download TinyLlama-1.1B quantized model
- [ ] Create `modules/slm/` directory structure
- [ ] Implement base SLM interface
- [ ] Integrate quiz generation SLM
- [ ] Test and validate quiz quality
- [ ] Deploy with fallback to templates

### Phase 2 Checklist
- [ ] Download Mistral-7B-Instruct quantized model
- [ ] Collect/create conversation training data
- [ ] Fine-tune Mistral-7B for A1 French conversations
- [ ] Implement conversation SLM
- [ ] Update ConversationMode component
- [ ] Test conversation quality
- [ ] Implement ambient mode

### Phase 3 Checklist
- [ ] Implement story generation (optional)
- [ ] Add content personalization
- [ ] Performance optimization
- [ ] User feedback collection

### Phase 4 Checklist
- [ ] Model quantization optimization
- [ ] Caching strategies
- [ ] Monitoring and analytics
- [ ] Documentation updates

---

## Risk Mitigation

### Risks & Solutions

1. **Risk:** SLM quality not matching LLM
   - **Mitigation:** Fine-tuning on high-quality datasets, extensive testing, fallback to rule-based

2. **Risk:** Hardware requirements too high
   - **Mitigation:** Offer multiple model sizes (TinyLlama for low-end, Mistral-7B for high-end), CPU fallback

3. **Risk:** Fine-tuning complexity
   - **Mitigation:** Use pre-trained models first, add fine-tuning later. Start with RAG for grammar tips (no training needed)

4. **Risk:** Model download/storage
   - **Mitigation:** Progressive model loading, optional model downloads, cloud storage option

---

## Success Metrics

Track these to measure SLM migration success:

1. **Performance:**
   - Latency: <200ms for conversation, <100ms for quiz
   - Memory usage: <8GB VRAM for all models
   
2. **Quality:**
   - User satisfaction score: >4.0/5.0
   - Grammar correctness: >95%
   - A1 level compliance: >95%

3. **Cost:**
   - $0 ongoing costs (vs $1,500+/day with LLM APIs)
   - One-time setup: <$500

4. **Adoption:**
   - SLM-powered features usage: >80%
   - Fallback to rule-based: <5%

---

## Recommended Next Steps

1. **Start with Phase 1.1 (Quiz SLM)** - Quick win, low risk, high impact
2. **Set up development environment** - Install llama-cpp-python or vLLM
3. **Download TinyLlama-1.1B** - Test basic inference
4. **Create fine-tuning dataset** - Convert existing quiz templates
5. **Fine-tune and integrate** - Follow Phase 1.1 checklist

---

## Resources & References

- **NVIDIA Paper:** [Small Language Models are the Future of Agentic AI](https://arxiv.org/pdf/2506.02153)
- **Model Sources:**
  - HuggingFace: https://huggingface.co/models
  - Mistral AI: https://mistral.ai/
  - TinyLlama: https://huggingface.co/TinyLlama/TinyLlama-1.1B-Chat-v1.0
- **Fine-Tuning Guides:**
  - LoRA: https://huggingface.co/docs/peft
  - QLoRA: https://github.com/artidoro/qlora
- **Inference Libraries:**
  - llama.cpp: https://github.com/ggerganov/llama.cpp
  - vLLM: https://github.com/vllm-project/vllm

---

## Conclusion

Your LangStream app is in an ideal position to adopt an **SLM-first architecture**. With zero existing LLM dependencies, you can build the optimal system from the start - specialized models for specialized tasks, faster responses, zero ongoing costs, and complete privacy.

The NVIDIA research paper's case studies show **40-70% LLM replacement potential** for general agents, but for your **A1 French learning domain**, we estimate **85-95% replacement potential** because the domain is highly constrained and perfect for specialized models.

**Recommended Starting Point:** Phase 1.1 (Quiz Generation) - implement this first to prove the concept, then move to conversation partner (Phase 2) for maximum impact.

---

**Document Version:** 1.0  
**Last Updated:** January 2025  
**Status:** Ready for Implementation


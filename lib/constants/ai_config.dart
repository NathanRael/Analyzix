import 'package:flutter_dotenv/flutter_dotenv.dart'; // Retained for dotenv.env access

// =========================================================================
// 1. UPDATED MODEL CLASSES
// =========================================================================

class AIConfig {
  final _ApiKey apiKey;
  final _BaseUrl baseUrl;
  final _Models models;

  AIConfig({
    required this.apiKey,
    required this.baseUrl,
    required this.models,
  });

  factory AIConfig.fromMap(Map<String, dynamic> map) {
    return AIConfig(
      apiKey: _ApiKey.fromMap(map['apiKey']),
      baseUrl: _BaseUrl.fromMap(map['baseUrl']),
      models: _Models.fromMap(map['models']),
    );
  }
}

class _ApiKey {
  final String? groq;
  final String? ollama;

  _ApiKey({
    this.groq,
    this.ollama,
  });

  factory _ApiKey.fromMap(Map<String, dynamic> map) {
    return _ApiKey(
      groq: map['groq'],
      ollama: map['ollama'],
    );
  }
}

class _BaseUrl {
  final String groq;
  final String ollama;

  _BaseUrl({
    required this.groq,
    required this.ollama,
  });

  factory _BaseUrl.fromMap(Map<String, dynamic> map) {
    return _BaseUrl(
      groq: map['groq'],
      ollama: map['ollama'],
    );
  }
}

class _Models {
  final _GroqModels groq;
  final _OllamaModels ollama;

  _Models({
    required this.groq,
    required this.ollama,
  });

  factory _Models.fromMap(Map<String, dynamic> map) {
    return _Models(
      groq: _GroqModels.fromMap(map['groq']),
      ollama: _OllamaModels.fromMap(map['ollama']),
    );
  }
}

// --- UPDATED _GroqModels ---
class _GroqModels {
  final String openai_gpt_oss_120b;
  final String llama_3_1_8b_instant;
  final String whisper_large_v3_turbo;
  final String playai_tts;
  final String meta_llama_guard_4_12b;
  final String moonshotai_kimi_k2_instruct;
  final String meta_llama_prompt_guard_2_86m;
  final String qwen_qwen3_32b;
  final String meta_llama_4_scout_17b_16e_instruct;
  final String groq_compound_mini;
  final String openai_gpt_oss_20b;
  final String meta_llama_prompt_guard_2_22m;
  final String whisper_large_v3;
  final String moonshotai_kimi_k2_instruct_0905;
  final String groq_compound;
  final String allam_2_7b;
  final String meta_llama_4_maverick_17b_128e_instruct;
  final String playai_tts_arabic;
  final String llama_3_3_70b_versatile;

  _GroqModels({
    required this.openai_gpt_oss_120b,
    required this.llama_3_1_8b_instant,
    required this.whisper_large_v3_turbo,
    required this.playai_tts,
    required this.meta_llama_guard_4_12b,
    required this.moonshotai_kimi_k2_instruct,
    required this.meta_llama_prompt_guard_2_86m,
    required this.qwen_qwen3_32b,
    required this.meta_llama_4_scout_17b_16e_instruct,
    required this.groq_compound_mini,
    required this.openai_gpt_oss_20b,
    required this.meta_llama_prompt_guard_2_22m,
    required this.whisper_large_v3,
    required this.moonshotai_kimi_k2_instruct_0905,
    required this.groq_compound,
    required this.allam_2_7b,
    required this.meta_llama_4_maverick_17b_128e_instruct,
    required this.playai_tts_arabic,
    required this.llama_3_3_70b_versatile,
  });

  factory _GroqModels.fromMap(Map<String, dynamic> map) {
    return _GroqModels(
      openai_gpt_oss_120b: map['openai_gpt_oss_120b']!,
      llama_3_1_8b_instant: map['llama_3_1_8b_instant']!,
      whisper_large_v3_turbo: map['whisper_large_v3_turbo']!,
      playai_tts: map['playai_tts']!,
      meta_llama_guard_4_12b: map['meta_llama_guard_4_12b']!,
      moonshotai_kimi_k2_instruct: map['moonshotai_kimi_k2_instruct']!,
      meta_llama_prompt_guard_2_86m: map['meta_llama_prompt_guard_2_86m']!,
      qwen_qwen3_32b: map['qwen_qwen3_32b']!,
      meta_llama_4_scout_17b_16e_instruct:
      map['meta_llama_4_scout_17b_16e_instruct']!,
      groq_compound_mini: map['groq_compound_mini']!,
      openai_gpt_oss_20b: map['openai_gpt_oss_20b']!,
      meta_llama_prompt_guard_2_22m: map['meta_llama_prompt_guard_2_22m']!,
      whisper_large_v3: map['whisper_large_v3']!,
      moonshotai_kimi_k2_instruct_0905: map['moonshotai_kimi_k2_instruct_0905']!,
      groq_compound: map['groq_compound']!,
      allam_2_7b: map['allam_2_7b']!,
      meta_llama_4_maverick_17b_128e_instruct:
      map['meta_llama_4_maverick_17b_128e_instruct']!,
      playai_tts_arabic: map['playai_tts_arabic']!,
      llama_3_3_70b_versatile: map['llama_3_3_70b_versatile']!,
    );
  }
}

class _OllamaModels {
  final String llama_3_2;
  final String llama_3;

  _OllamaModels({
    required this.llama_3_2,
    required this.llama_3,
  });

  factory _OllamaModels.fromMap(Map<String, dynamic> map) {
    return _OllamaModels(
      llama_3_2: map['llama_3_2'],
      llama_3: map['llama_3'],
    );
  }
}

// =========================================================================
// 2. UPDATED RAW CONFIGURATION MAP
// =========================================================================

final Map<String, dynamic> _rawAiConfig = {
  // --- API Keys (Runtime loaded) ---
  "apiKey": {
    "groq": dotenv.env['GROQ_API_KEY'],
    "ollama": dotenv.env['OLLAMA_API_KEY'], // Assuming Ollama key is also an env variable
  },

  // --- Base URLs ---
  "baseUrl": const {
    "groq": 'https://api.groq.com/openai/v1',
    "ollama": 'http://10.0.2.2:11434/v1',
    // "ollama": 'http://localhost:11434/v1',
  },

  // --- Model Names (Comp  ile-time constants from Groq's new list) ---
  "models": const {
    "groq": {
      "openai_gpt_oss_120b": 'openai/gpt-oss-120b',
      "llama_3_1_8b_instant": 'llama-3.1-8b-instant',
      "whisper_large_v3_turbo": 'whisper-large-v3-turbo',
      "playai_tts": 'playai-tts',
      "meta_llama_guard_4_12b": 'meta-llama/llama-guard-4-12b',
      "moonshotai_kimi_k2_instruct": 'moonshotai/kimi-k2-instruct',
      "meta_llama_prompt_guard_2_86m": 'meta-llama/llama-prompt-guard-2-86m',
      "qwen_qwen3_32b": 'qwen/qwen3-32b',
      "meta_llama_4_scout_17b_16e_instruct":
      'meta-llama/llama-4-scout-17b-16e-instruct',
      "groq_compound_mini": 'groq/compound-mini',
      "openai_gpt_oss_20b": 'openai/gpt-oss-20b',
      "meta_llama_prompt_guard_2_22m": 'meta-llama/llama-prompt-guard-2-22m',
      "whisper_large_v3": 'whisper-large-v3',
      "moonshotai_kimi_k2_instruct_0905": 'moonshotai/kimi-k2-instruct-0905',
      "groq_compound": 'groq/compound',
      "allam_2_7b": 'allam-2-7b',
      "meta_llama_4_maverick_17b_128e_instruct":
      'meta-llama/llama-4-maverick-17b-128e-instruct',
      "playai_tts_arabic": 'playai-tts-arabic',
      "llama_3_3_70b_versatile": 'llama-3.3-70b-versatile',
    },
    "ollama": {
      "llama_3_2": 'llama3.2',
      "llama_3": 'llama3',
    },
  },
};

// =========================================================================
// 3. FINAL CONFIG INSTANCE
// =========================================================================

final aiConfig = AIConfig.fromMap(_rawAiConfig);
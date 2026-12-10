// Logit lens : lit ce que le modèle prédirait s'il s'arrêtait après LENS_LAYERS couches.
// Usage : LENS_LAYERS=k lens <modele.gguf> <prompts.tsv> <threads>
// prompts.tsv : une ligne par prompt : texte (\n autorisé) <TAB> cible1|cible2...
#include "llama.h"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <string>
#include <vector>

static std::string unescape(const std::string & s) {
    std::string o;
    for (size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '\\' && i + 1 < s.size() && s[i + 1] == 'n') { o += '\n'; ++i; }
        else o += s[i];
    }
    return o;
}

static std::string jesc(const std::string & s) {
    std::string o;
    for (unsigned char c : s) {
        if (c == '"' || c == '\\') { o += '\\'; o += c; }
        else if (c == '\n') o += "\\n";
        else if (c < 0x20) { char b[8]; snprintf(b, sizeof b, "\\u%04x", c); o += b; }
        else o += c;
    }
    return o;
}

static std::vector<llama_token> tok(const llama_vocab * v, const std::string & t, bool bos) {
    int n = -llama_tokenize(v, t.c_str(), t.size(), nullptr, 0, bos, true);
    std::vector<llama_token> r(n);
    llama_tokenize(v, t.c_str(), t.size(), r.data(), n, bos, true);
    return r;
}

static std::string piece(const llama_vocab * v, llama_token t) {
    char b[256];
    int n = llama_token_to_piece(v, t, b, sizeof b, 0, true);
    return n > 0 ? std::string(b, n) : std::string();
}

int main(int argc, char ** argv) {
    if (argc < 4) { fprintf(stderr, "usage: lens model prompts threads\n"); return 1; }
    const char * env = getenv("LENS_LAYERS");
    int layers = env ? atoi(env) : -1;
    llama_backend_init();
    llama_model_params mp = llama_model_default_params();
    mp.n_gpu_layers = 0;
    llama_model * model = llama_model_load_from_file(argv[1], mp);
    if (!model) { fprintf(stderr, "chargement impossible\n"); return 1; }
    const llama_vocab * vocab = llama_model_get_vocab(model);
    llama_context_params cp = llama_context_default_params();
    cp.n_ctx = 512; cp.n_batch = 512; cp.n_ubatch = 512;
    cp.n_threads = cp.n_threads_batch = atoi(argv[3]);
    llama_context * ctx = llama_init_from_model(model, cp);
    const int nv = llama_vocab_n_tokens(vocab);

    std::ifstream f(argv[2]);
    std::string line;
    int idx = 0;
    while (std::getline(f, line)) {
        if (line.empty() || line[0] == '#') continue;
        size_t tab = line.find('\t');
        std::string prompt = unescape(line.substr(0, tab));
        std::vector<std::string> targets;
        if (tab != std::string::npos) {
            std::string rest = line.substr(tab + 1);
            size_t p = 0;
            while (true) {
                size_t q = rest.find('|', p);
                targets.push_back(rest.substr(p, q == std::string::npos ? std::string::npos : q - p));
                if (q == std::string::npos) break;
                p = q + 1;
            }
        }
        llama_memory_clear(llama_get_memory(ctx), true);
        auto toks = tok(vocab, prompt, true);
        if (llama_decode(ctx, llama_batch_get_one(toks.data(), toks.size()))) { fprintf(stderr, "decode\n"); return 1; }
        const float * lg = llama_get_logits_ith(ctx, -1);
        float mx = *std::max_element(lg, lg + nv);
        double z = 0; for (int i = 0; i < nv; ++i) z += std::exp((double) lg[i] - mx);
        std::vector<int> ord(nv); for (int i = 0; i < nv; ++i) ord[i] = i;
        std::partial_sort(ord.begin(), ord.begin() + 10, ord.end(), [&](int a, int b) { return lg[a] > lg[b]; });
        printf("{\"couches\":%d,\"prompt\":%d,\"top\":[", layers, idx);
        for (int k = 0; k < 10; ++k) {
            double p = std::exp((double) lg[ord[k]] - mx) / z;
            printf("%s{\"t\":\"%s\",\"p\":%.6f}", k ? "," : "", jesc(piece(vocab, ord[k])).c_str(), p);
        }
        printf("],\"cibles\":[");
        for (size_t k = 0; k < targets.size(); ++k) {
            auto tt = tok(vocab, targets[k], false);
            int t0 = tt.empty() ? 0 : tt[0];
            int rank = 1; for (int i = 0; i < nv; ++i) if (lg[i] > lg[t0]) ++rank;
            double p = std::exp((double) lg[t0] - mx) / z;
            printf("%s{\"cible\":\"%s\",\"jeton\":\"%s\",\"p\":%.6f,\"rang\":%d}", k ? "," : "",
                   jesc(targets[k]).c_str(), jesc(piece(vocab, t0)).c_str(), p, rank);
        }
        printf("]}\n");
        fflush(stdout);
        ++idx;
    }
    llama_free(ctx);
    llama_model_free(model);
    return 0;
}

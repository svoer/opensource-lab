"""Ajoute la variable LENS_LAYERS au modèle qwen4exp de llama.cpp (commit 94c8dd3).
Usage : python3 patch.py <dossier llama.cpp>/src/models/qwen4exp.cpp"""
import sys
p = sys.argv[1]
s=open(p).read()
old='    for (int il = 0; il < n_layer; ++il) {\n        if ((size_t) il < cparams.embeddings_layer_inp.size()'
assert s.count(old)==1
s=s.replace(old,'    // logit lens : LENS_LAYERS=k arrete le passage apres k couches, puis applique la tete de sortie\n    int n_run = n_layer;\n    if (const char * lens = getenv("LENS_LAYERS")) { n_run = std::max(1, std::min((int) n_layer, atoi(lens))); }\n    for (int il = 0; il < n_run; ++il) {\n        if ((size_t) il < cparams.embeddings_layer_inp.size()')
old2='if (il == n_layer - 1 && crop_before_nextn(inp_out_ids))'
assert s.count(old2)==1
s=s.replace(old2,'if (il == n_run - 1 && crop_before_nextn(inp_out_ids))')
if '#include <cstdlib>' not in s: s='#include <cstdlib>\n#include <algorithm>\n'+s
open(p,'w').write(s)
print('ok')

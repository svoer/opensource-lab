"""Relais compteur de tokens, commun à tous les harness du banc.

Il se place entre un harness et Strata (API compatible OpenAI), transmet chaque requête telle quelle et note dans
un journal JSONL, pour chaque appel : l'essai en cours, l'heure, la durée, les tokens d'entrée et de sortie.

Usage : python3 relais_compteur.py --amont http://127.0.0.1:8080 --port 8090 \
            --journal relais.jsonl --essai-courant essai-courant.txt

- Le harness pointe sur http://127.0.0.1:8090/v1 au lieu de Strata.
- Le lanceur écrit le nom de l'essai (ex. « M-T05 ») dans essai-courant.txt avant chaque essai.
- En mode flux (stream), le relais demande à Strata le compte final (stream_options.include_usage) et le lit dans
  le dernier morceau. Si Strata ne le donne pas, la ligne du journal porte "usage": null : on le saura dès le premier
  essai de contrôle.
"""
import argparse
import json
import threading
import time
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

VERROU = threading.Lock()


def lire_essai(chemin):
    try:
        with open(chemin, encoding="utf-8") as f:
            return f.read().strip() or None
    except FileNotFoundError:
        return None


def extraire_usage(d):
    """Compte de tokens normalisé (prompt_tokens / completion_tokens), API chat ou API responses."""
    if not isinstance(d, dict):
        return None
    u = d.get("usage")
    if not u and isinstance(d.get("response"), dict):
        u = d["response"].get("usage")
    if not isinstance(u, dict):
        return None
    if "input_tokens" in u and "prompt_tokens" not in u:
        u = dict(u, prompt_tokens=u.get("input_tokens"), completion_tokens=u.get("output_tokens"))
    return u


class Relais(BaseHTTPRequestHandler):
    cfg = None

    def log_message(self, *args):
        pass

    def _noter(self, entree):
        with VERROU, open(self.cfg.journal, "a", encoding="utf-8") as f:
            f.write(json.dumps(entree, ensure_ascii=False) + "\n")

    def _transmettre(self, methode):
        debut = time.time()
        longueur = int(self.headers.get("Content-Length") or 0)
        corps = self.rfile.read(longueur) if longueur else None
        flux = False
        if corps and self.headers.get("Content-Type", "").startswith("application/json"):
            try:
                donnees = json.loads(corps)
                if isinstance(donnees, dict) and donnees.get("stream"):
                    flux = True
                    if "/chat/completions" in self.path:  # l'API responses donne le compte d'office
                        donnees.setdefault("stream_options", {})["include_usage"] = True
                        corps = json.dumps(donnees).encode()
            except ValueError:
                pass
        entetes = {k: v for k, v in self.headers.items() if k.lower() not in ("host", "content-length", "connection")}
        req = urllib.request.Request(self.cfg.amont + self.path, data=corps, method=methode, headers=entetes)
        usage, statut = None, None
        try:
            with urllib.request.urlopen(req, timeout=3600) as rep:
                statut = rep.status
                self.send_response(rep.status)
                for k, v in rep.headers.items():
                    if k.lower() not in ("transfer-encoding", "connection", "content-length"):
                        self.send_header(k, v)
                if flux:
                    self.send_header("Transfer-Encoding", "chunked")
                    self.end_headers()
                    for ligne in rep:
                        if ligne.startswith(b"data:") and b'"usage"' in ligne:
                            try:
                                usage = extraire_usage(json.loads(ligne[5:].strip())) or usage
                            except ValueError:
                                pass
                        self.wfile.write(b"%x\r\n%s\r\n" % (len(ligne), ligne))
                        self.wfile.flush()
                    self.wfile.write(b"0\r\n\r\n")
                else:
                    contenu = rep.read()
                    self.send_header("Content-Length", str(len(contenu)))
                    self.end_headers()
                    self.wfile.write(contenu)
                    try:
                        usage = extraire_usage(json.loads(contenu))
                    except (ValueError, AttributeError):
                        pass
        except urllib.error.HTTPError as e:
            statut = e.code
            contenu = e.read()
            self.send_response(e.code)
            self.send_header("Content-Length", str(len(contenu)))
            self.end_headers()
            self.wfile.write(contenu)
        if self.path.rstrip("/").endswith(("/chat/completions", "/completions", "/responses")):
            self._noter({"essai": lire_essai(self.cfg.essai_courant), "debut": round(debut, 3),
                         "duree_s": round(time.time() - debut, 3), "chemin": self.path, "statut": statut,
                         "flux": flux, "usage": usage})

    def do_POST(self):
        self._transmettre("POST")

    def do_GET(self):
        self._transmettre("GET")


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--amont", default="http://127.0.0.1:8080")
    p.add_argument("--port", type=int, default=8090)
    p.add_argument("--journal", default="relais.jsonl")
    p.add_argument("--essai-courant", default="essai-courant.txt")
    Relais.cfg = p.parse_args()
    Relais.cfg.amont = Relais.cfg.amont.rstrip("/")
    ThreadingHTTPServer(("127.0.0.1", Relais.cfg.port), Relais).serve_forever()


if __name__ == "__main__":
    main()

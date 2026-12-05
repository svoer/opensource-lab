"""Résumé des mails du matin par Qwen 4, avec des outils (vidéo « assistant privé », 05/12/2026).

Le modèle reçoit trois outils et choisit lui-même lesquels appeler :
  lister_mails()            expéditeur, sujet et date de chaque mail du dossier local (format mbox, celui de Thunderbird)
  lire_mail(numero)         le texte complet d'un mail
  envoyer_resume(texte)     le résumé final (envoyé sur ntfy si NTFY_URL est défini, sinon écrit dans un fichier)
Lecture seule : aucun outil ne supprime, ne déplace ni n'envoie de mail.
Bibliothèque standard seulement : tourne tel quel sur le PC (cron à 7 h : `0 7 * * * python3 mails_matin.py`).
Usage : python3 mails_matin.py DOSSIER_MBOX [SORTIE.json]       URL du serveur : LLM_URL (défaut http://127.0.0.1:8080)
"""
import json
import mailbox
import os
import sys
import time
import urllib.request

LLM = os.environ.get("LLM_URL", "http://127.0.0.1:8080") + "/v1/chat/completions"
MBOX = sys.argv[1]
SORTIE = sys.argv[2] if len(sys.argv) > 2 else "resume-mails.json"
boite = list(mailbox.mbox(MBOX))
journal = []

OUTILS = [
    {"type": "function", "function": {"name": "lister_mails", "description": "Liste les mails reçus : numéro, expéditeur, sujet, date.",
                                      "parameters": {"type": "object", "properties": {}}}},
    {"type": "function", "function": {"name": "lire_mail", "description": "Lit le texte complet d'un mail.",
                                      "parameters": {"type": "object", "properties": {"numero": {"type": "integer"}}, "required": ["numero"]}}},
    {"type": "function", "function": {"name": "envoyer_resume", "description": "Envoie le résumé final sur le téléphone de l'utilisateur.",
                                      "parameters": {"type": "object", "properties": {"texte": {"type": "string"}}, "required": ["texte"]}}},
]


def corps(m):
    p = m.get_payload(decode=True) if not m.is_multipart() else m.get_payload(0).get_payload(decode=True)
    return p.decode("utf-8", "replace")


def executer(nom, args):
    if nom == "lister_mails":
        return [{"numero": i + 1, "de": m["From"], "sujet": m["Subject"], "date": m["Date"]} for i, m in enumerate(boite)]
    if nom == "lire_mail":
        n = int(args["numero"])
        if not 1 <= n <= len(boite):
            return {"erreur": "numéro inconnu"}
        m = boite[n - 1]
        return {"numero": n, "de": m["From"], "sujet": m["Subject"], "texte": corps(m)}
    if nom == "envoyer_resume":
        if os.environ.get("NTFY_URL"):
            urllib.request.urlopen(urllib.request.Request(os.environ["NTFY_URL"], data=args["texte"].encode(),
                                                          headers={"Title": "Tes mails de la nuit"}))
        return {"ok": True}
    return {"erreur": "outil inconnu"}


def appel(messages):
    req = urllib.request.Request(LLM, data=json.dumps({"model": "qwen4-35b-a3b", "messages": messages, "tools": OUTILS}).encode(),
                                 headers={"Content-Type": "application/json"})
    return json.loads(urllib.request.urlopen(req, timeout=3600).read())


messages = [
    {"role": "system", "content": "Tu es l'assistant personnel de Lucas. Tu as accès à sa boîte mail en lecture seule. "
                                  "Tu ne supprimes, ne déplaces et n'envoies aucun mail."},
    {"role": "user", "content": "Il est 7 h. Regarde mes mails de la nuit et envoie-moi sur mon téléphone un résumé court en français : "
                                "d'abord ce qui est urgent aujourd'hui (avec ce que je dois faire), puis ce qui peut attendre, "
                                "puis le nombre de mails sans intérêt (pub, arnaques : signale les arnaques). Lis les mails dont "
                                "tu as besoin pour bien les classer."},
]
t0, ts, resume = time.time(), 0.0, None
for tour in range(30):
    r = appel(messages)
    t = r.get("timings", {})
    ts += (t.get("prompt_ms", 0) + t.get("predicted_ms", 0)) / 1000
    msg = r["choices"][0]["message"]
    messages.append({k: v for k, v in msg.items() if k in ("role", "content", "tool_calls", "reasoning_content") and v})
    if not msg.get("tool_calls"):
        break
    for c in msg["tool_calls"]:
        args = json.loads(c["function"].get("arguments") or "{}")
        res = executer(c["function"]["name"], args)
        journal.append({"t_s": round(time.time() - t0, 1), "outil": c["function"]["name"], "arguments": args})
        if c["function"]["name"] == "envoyer_resume":
            resume = args.get("texte")
        messages.append({"role": "tool", "tool_call_id": c["id"], "content": json.dumps(res, ensure_ascii=False)})
    if resume:
        break
json.dump({"resume": resume, "appels_outils": journal, "tours": tour + 1, "temps_reel_s": round(time.time() - t0, 1),
           "temps_serveur_s": round(ts, 1), "derniere_reponse": msg.get("content")},
          open(SORTIE, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print(resume)
print(f"{len(journal)} appels d'outils, {round(time.time() - t0)} s")

# Drapeaux Pi communs aux deux bras (témoin et ponytail). Seule la configuration PI_CODING_AGENT_DIR change.
PI_MODELE="strata/qwen3.8-flash-next-iq3_xxs"
PI_FLAGS="--model $PI_MODELE --thinking medium --no-mcp --no-skills --no-context-files --no-prompt-templates --tools read,bash,edit,write"

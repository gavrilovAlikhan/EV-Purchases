#!/bin/sh
set -e
uvicorn ev_purchases.service:app --host 127.0.0.1 --port 8000 &
# wait for the API before the UI accepts traffic
python - <<'EOF'
import time, urllib.request
for _ in range(60):
    try:
        urllib.request.urlopen("http://127.0.0.1:8000/postcodes"); break
    except Exception:
        time.sleep(1)
EOF
exec streamlit run frontend/app.py \
  --server.address=0.0.0.0 --server.port="${PORT:-8501}" \
  --server.headless=true --browser.gatherUsageStats=false
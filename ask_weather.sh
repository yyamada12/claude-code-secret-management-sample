#!/usr/bin/env bash
set -euo pipefail

curl -sS https://api.openai.com/v1/chat/completions \
  -H "Authorization: Bearer ${OPENAI_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-4o-mini",
    "messages": [
      {"role": "user", "content": "今日の東京の天気を教えて"}
    ]
  }' \
  | jq -r '.choices[0].message.content'

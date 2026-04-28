#!/bin/bash

API_KEY="${WPP_API_KEY:-wppf_567741e259bf59f361e4eb3ba8543725642a4b5a}"
BASE_URL="https://flow.wppmonitor.net"
OUT_FILE="wppmonitor-api-docs.md"

header() {
  echo ""
  echo "=================================================="
  echo "  $1"
  echo "=================================================="
}

call() {
  local method="$1"
  local path="$2"
  local body="$3"
  local label="$4"

  echo ""
  echo "### $label"
  echo '```'
  echo "$method $BASE_URL$path"
  echo '```'
  echo ""

  if [ -n "$body" ]; then
    response=$(curl -s -w "\n__STATUS__%{http_code}" \
      -X "$method" \
      -H "X-API-Key: $API_KEY" \
      -H "Content-Type: application/json" \
      -d "$body" \
      "$BASE_URL$path")
  else
    response=$(curl -s -w "\n__STATUS__%{http_code}" \
      -X "$method" \
      -H "X-API-Key: $API_KEY" \
      "$BASE_URL$path")
  fi

  status=$(echo "$response" | grep "__STATUS__" | sed 's/__STATUS__//')
  body_out=$(echo "$response" | sed '/__STATUS__/d')

  echo "**Status:** $status"
  echo ""
  echo '```json'
  echo "$body_out" | python3 -m json.tool 2>/dev/null || echo "$body_out"
  echo '```'
}

{
  echo "# WPP Monitor API — Documentação"
  echo ""
  echo "> Gerado em: $(date)"
  echo "> Base URL: \`$BASE_URL\`"
  echo "> Auth: \`X-API-Key: <sua-chave>\`"
  echo ""

  header "FLOWS"
  call GET "/api/flows"                        ""  "Listar todos os flows"
  call GET "/api/flows/active"                 ""  "Listar flows ativos"
  call GET "/api/flows/inactive"               ""  "Listar flows inativos"

  header "MENSAGENS / META"
  call GET "/api/messages"                     ""  "Listar mensagens"
  call GET "/api/meta"                         ""  "Dados da Meta"
  call GET "/api/meta/accounts"                ""  "Contas Meta conectadas"
  call GET "/api/meta/whatsapp"                ""  "Configurações WhatsApp"
  call GET "/api/whatsapp"                     ""  "Status WhatsApp"
  call GET "/api/whatsapp/accounts"            ""  "Contas WhatsApp"

  header "CONTATOS"
  call GET "/api/contacts"                     ""  "Listar contatos"
  call GET "/api/contacts/groups"              ""  "Grupos de contatos"

  header "CAMPANHAS"
  call GET "/api/campaigns"                    ""  "Listar campanhas"

  header "CONFIGURAÇÕES"
  call GET "/api/settings"                     ""  "Configurações gerais"
  call GET "/api/account"                      ""  "Dados da conta"
  call GET "/api/integrations"                 ""  "Integrações ativas"

} | tee "$OUT_FILE"

echo ""
echo "=================================================="
echo "  Documentação salva em: $OUT_FILE"
echo "=================================================="

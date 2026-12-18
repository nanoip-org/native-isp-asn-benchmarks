#!/usr/bin/env bash
# Native Carrier Static ISP 4-Layer Audit Script (MIT License)
# Checks: (1) Authoritative RIR RDAP, (2) RIPEstat BGP Origin ASN & Prefix,
#         (3) Geolocation & Anycast (ipinfo.io), (4) Reverse DNS PTR.
#
# Usage:
#   bash verify_native_isp.sh --ip 1.34.0.10
#   bash verify_native_isp.sh --proxy socks5h://user:pass@host:port --markdown
#   bash verify_native_isp.sh --ip 61.124.0.1 --markdown
#
# Full 4-layer + RFC 1928 SOCKS5 UDP verifier (Node.js):
#   npx github:nanoip-org/native-isp-proxy-verifier --proxy socks5://user:pass@host:port
# Online web checker (single + 10-IP batch):
#   https://www.nanoip.net/tools/ip-native-checker

set -euo pipefail

TARGET_IP=""
PROXY_URL=""
MARKDOWN_MODE=0
TIMEOUT_SEC=12

usage() {
  cat <<'EOF'
Usage: verify_native_isp.sh [OPTIONS]

Options:
  --ip <IP>            Audit a specific public IPv4/IPv6 address directly
  --proxy <URL>        Resolve exit IP through proxy (http:// or socks5h://user:pass@host:port)
  --markdown           Output a copy-paste Markdown table for Reddit/NodeSeek/V2EX/Qiita/GitHub
  --timeout <SECONDS>  HTTP timeout per lookup (default: 12)
  -h, --help           Show this help message

Examples:
  verify_native_isp.sh --ip 1.34.0.10
  verify_native_isp.sh --proxy socks5h://user:pass@1.2.3.4:1080 --markdown
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ip)
      TARGET_IP="${2:-}"
      shift 2
      ;;
    --proxy)
      PROXY_URL="${2:-}"
      shift 2
      ;;
    --markdown)
      MARKDOWN_MODE=1
      shift
      ;;
    --timeout)
      TIMEOUT_SEC="${2:-12}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is required." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to parse JSON responses cleanly." >&2
  exit 1
fi

# Resolve exit IP if not provided explicitly
if [[ -z "$TARGET_IP" ]]; then
  if [[ -n "$PROXY_URL" ]]; then
    TARGET_IP="$(curl -fsSL --max-time "$TIMEOUT_SEC" --proxy "$PROXY_URL" https://api.ipify.org 2>/dev/null || true)"
  else
    TARGET_IP="$(curl -fsSL --max-time "$TIMEOUT_SEC" https://api.ipify.org 2>/dev/null || true)"
  fi
fi

TARGET_IP="$(printf '%s' "$TARGET_IP" | tr -d '[:space:]')"
if [[ -z "$TARGET_IP" ]]; then
  echo "Error: Could not resolve target IP. Pass --ip <IP> or verify --proxy connectivity." >&2
  exit 1
fi

IPINFO_JSON="$(curl -fsSL --max-time "$TIMEOUT_SEC" "https://ipinfo.io/${TARGET_IP}/json" 2>/dev/null || echo '{}')"
BGP_JSON="$(curl -fsSL --max-time "$TIMEOUT_SEC" "https://stat.ripe.net/data/prefix-overview/data.json?resource=${TARGET_IP}" 2>/dev/null || echo '{}')"
RDAP_JSON="$(curl -fsSL --max-time "$TIMEOUT_SEC" -L "https://rdap.org/ip/${TARGET_IP}" 2>/dev/null || echo '{}')"

PTR_HOST=""
if command -v dig >/dev/null 2>&1; then
  PTR_HOST="$(dig +short +time=4 +tries=1 -x "$TARGET_IP" 2>/dev/null | sed 's/\.$//' | paste -sd ', ' - || true)"
elif command -v host >/dev/null 2>&1; then
  PTR_HOST="$(host -W 4 "$TARGET_IP" 2>/dev/null | awk '/domain name pointer/ {sub(/\.$/, "", $NF); print $NF}' | paste -sd ', ' - || true)"
fi

export TARGET_IP IPINFO_JSON BGP_JSON RDAP_JSON PTR_HOST MARKDOWN_MODE

python3 - <<'PY'
import json
import os
import re

ip = os.environ["TARGET_IP"]
ptr = os.environ.get("PTR_HOST", "").strip()
md_mode = os.environ.get("MARKDOWN_MODE", "0") == "1"

def load_json(raw: str):
    try:
        return json.loads(raw)
    except Exception:
        return {}

ipinfo = load_json(os.environ.get("IPINFO_JSON", "{}"))
bgp = load_json(os.environ.get("BGP_JSON", "{}"))
rdap = load_json(os.environ.get("RDAP_JSON", "{}"))

# Layer 1: RIR RDAP (with ARIN/RIR vCard adr fallback when top-level `country` is omitted)
VCARD_COUNTRY_TO_ISO2 = {
    "united states": "US",
    "united states of america": "US",
    "usa": "US",
    "canada": "CA",
    "puerto rico": "PR",
    "mexico": "MX",
    "united kingdom": "GB",
    "great britain": "GB",
    "germany": "DE",
    "france": "FR",
    "netherlands": "NL",
    "the netherlands": "NL",
    "italy": "IT",
    "spain": "ES",
    "poland": "PL",
    "sweden": "SE",
    "switzerland": "CH",
    "ireland": "IE",
    "belgium": "BE",
    "austria": "AT",
    "norway": "NO",
    "denmark": "DK",
    "finland": "FI",
    "portugal": "PT",
    "romania": "RO",
    "czechia": "CZ",
    "czech republic": "CZ",
    "ukraine": "UA",
    "russia": "RU",
    "russian federation": "RU",
    "turkey": "TR",
    "united arab emirates": "AE",
    "israel": "IL",
    "saudi arabia": "SA",
    "south africa": "ZA",
    "brazil": "BR",
    "brasil": "BR",
    "argentina": "AR",
    "chile": "CL",
    "colombia": "CO",
    "peru": "PE",
    "taiwan": "TW",
    "taiwan, province of china": "TW",
    "japan": "JP",
    "south korea": "KR",
    "korea, republic of": "KR",
    "republic of korea": "KR",
    "singapore": "SG",
    "hong kong": "HK",
    "china": "CN",
    "india": "IN",
    "australia": "AU",
    "new zealand": "NZ",
    "vietnam": "VN",
    "viet nam": "VN",
    "thailand": "TH",
    "malaysia": "MY",
    "indonesia": "ID",
    "philippines": "PH",
}

def normalize_country_token(raw: str):
    cleaned = str(raw or "").strip().rstrip(".,")
    if not cleaned:
        return None
    if re.fullmatch(r"[A-Za-z]{2}", cleaned):
        return cleaned.upper()
    return VCARD_COUNTRY_TO_ISO2.get(cleaned.lower())

def ordered_entities(entities):
    if not isinstance(entities, list):
        return []
    reg = [e for e in entities if isinstance(e, dict) and "registrant" in (e.get("roles") or [])]
    rest = [e for e in entities if isinstance(e, dict) and "registrant" not in (e.get("roles") or [])]
    return reg + rest

def extract_vcard_fn(entities):
    for ent in ordered_entities(entities):
        vcard = ent.get("vcardArray")
        if isinstance(vcard, list) and len(vcard) > 1 and isinstance(vcard[1], list):
            for field in vcard[1]:
                if isinstance(field, list) and len(field) >= 4 and field[0] == "fn" and str(field[3]).strip():
                    return str(field[3]).strip()
        nested = extract_vcard_fn(ent.get("entities"))
        if nested:
            return nested
    return None

def extract_vcard_country(entities):
    for ent in ordered_entities(entities):
        vcard = ent.get("vcardArray")
        if isinstance(vcard, list) and len(vcard) > 1 and isinstance(vcard[1], list):
            for field in vcard[1]:
                if not isinstance(field, list) or len(field) < 4 or field[0] != "adr":
                    continue
                params = field[1] if isinstance(field[1], dict) else {}
                if isinstance(params.get("cc"), str):
                    cc = normalize_country_token(params["cc"])
                    if cc:
                        return cc
                if isinstance(field[3], list) and len(field[3]) >= 7 and isinstance(field[3][6], str):
                    cc = normalize_country_token(field[3][6])
                    if cc:
                        return cc
                if isinstance(params.get("label"), str):
                    lines = [line.strip() for line in params["label"].splitlines() if line.strip()]
                    for line in reversed(lines):
                        cc = normalize_country_token(line)
                        if cc:
                            return cc
        nested = extract_vcard_country(ent.get("entities"))
        if nested:
            return nested
    return None

rir_country = (rdap.get("country") or "").upper() or extract_vcard_country(rdap.get("entities")) or "N/A"
rir_name = rdap.get("name") or rdap.get("handle") or "N/A"
rir_org = extract_vcard_fn(rdap.get("entities")) or rir_name

# Layer 2: RIPEstat BGP
bgp_data = bgp.get("data") or {}
asns = bgp_data.get("asns") or []
bgp_asn = f"AS{asns[0]['asn']}" if asns and asns[0].get("asn") else "N/A"
bgp_holder = asns[0].get("holder") if asns and asns[0].get("holder") else "N/A"
bgp_prefix = bgp_data.get("resource") or "N/A"

# Layer 3: ipinfo Geolocation & Anycast
geo_country = (ipinfo.get("country") or "").upper() or "N/A"
geo_city = ", ".join([x for x in [ipinfo.get("city"), ipinfo.get("region")] if x]) or "N/A"
geo_org = ipinfo.get("org") or "N/A"
is_anycast = bool(ipinfo.get("anycast"))

# Simple hosting/cloud heuristic on BGP holder & org
HOSTING_RE = re.compile(
    r"\b(amazon|aws|google\s+cloud|microsoft|azure|digitalocean|hetzner|ovh|vultr|choopa|linode|akamai\s+connected|m247|leaseweb|alibaba|tencent|oracle\s+cloud|cloudflare|datacamp|cogent)\b",
    re.I,
)
looks_hosting = bool(HOSTING_RE.search(f"{bgp_holder} {geo_org} {rir_org}"))

if is_anycast or looks_hosting:
    verdict = "WARN: Anycast / Hosting Network Detected"
elif rir_country != "N/A" and geo_country != "N/A" and rir_country != geo_country:
    verdict = f"WARN: Broadcast Country Mismatch (RIR {rir_country} != Geo {geo_country})"
elif rir_country != "N/A" and geo_country != "N/A" and bgp_asn != "N/A":
    verdict = f"PASS: Native Carrier Aligned ({rir_country} / {bgp_asn})"
else:
    verdict = "INFO: Partial Lookup Data (Re-check with RIR WHOIS)"

ptr_display = ptr or "None (verify via RIR + BGP)"
share_url = f"https://www.nanoip.net/tools/ip-native-checker?ip={ip}"

def esc(val: str) -> str:
    return str(val).replace("|", "\\|").replace("\n", " ").strip()

if md_mode:
    print(f"### 4-Layer Native ISP Audit: `{ip}`\n")
    print("| Layer | Observed Value |")
    print("| --- | --- |")
    print(f"| **Verdict** | **{esc(verdict)}** |")
    print(f"| **1. RIR RDAP** | {esc(rir_country)} · {esc(rir_org)} (`{esc(rir_name)}`) |")
    print(f"| **2. BGP Origin** | `{esc(bgp_asn)}` · {esc(bgp_holder)} · `{esc(bgp_prefix)}` |")
    print(f"| **3. Geolocation** | {esc(geo_city)}, {esc(geo_country)} · Anycast: `{str(is_anycast).lower()}` |")
    print(f"| **4. Reverse DNS (PTR)** | `{esc(ptr_display)}` |")
    print("")
    print(f"> Verified via [NanoIP 4-Layer Native IP & ASN Checker]({share_url}) · Repo: `github.com/nanoip-org/native-isp-asn-benchmarks`")
else:
    print("=" * 68)
    print(f" 4-Layer Native Static ISP Audit :: {ip}")
    print("=" * 68)
    print(f" Verdict       : {verdict}")
    print(f" 1. RIR RDAP   : Country={rir_country} | Org={rir_org} | Handle={rir_name}")
    print(f" 2. BGP Origin : {bgp_asn} ({bgp_holder}) | Prefix={bgp_prefix}")
    print(f" 3. Geo / Org  : {geo_city}, {geo_country} | Anycast={is_anycast} | ipinfo={geo_org}")
    print(f" 4. rDNS (PTR) : {ptr_display}")
    print("-" * 68)
    print(f" Shareable Web Audit : {share_url}")
    print(f" SOCKS5 UDP Audit    : npx github:nanoip-org/native-isp-proxy-verifier --proxy socks5://USER:PASS@HOST:PORT")
    print("=" * 68)
PY

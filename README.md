# Native Carrier Static ISP Proxy Benchmarks & 4-Layer Verification (2026)

[![DOI](https://zenodo.org/badge/github/1501607183.svg)](https://doi.org/10.5281/zenodo.25370449)
[![Hugging Face Dataset](https://img.shields.io/badge/Hugging%20Face-Dataset-ffd21e?logo=huggingface&logoColor=000)](https://huggingface.co/datasets/NanoIP/native-carrier-isp-verification-2026)
[![Kaggle Dataset](https://img.shields.io/badge/Kaggle-Dataset-20beff?logo=kaggle&logoColor=fff)](https://www.kaggle.com/datasets/nanoip/native-carrier-static-isp-verification-2026)
[![License: CC BY 4.0 (Data)](https://img.shields.io/badge/Data-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![License: MIT (Scripts)](https://img.shields.io/badge/Scripts-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Online Checker](https://img.shields.io/badge/Free%20Web%20Checker-4--Layer%20RDAP%20%2B%20BGP-10b981)](https://www.nanoip.net/tools/ip-native-checker)

**Languages:** English · [简体中文 / 繁體中文](./README.zh.md) · [日本語（IIJ AS2497 検証）](./README.ja.md)

Open, reproducible **4-layer verification methodology, CLI scripts, and CC BY 4.0 datasets** for distinguishing **genuine native local-carrier static ISP proxies** from **broadcast IPs, leased cloud blocks, and datacenter ranges marketed as "ISP" or "Static Residential"**.

Maintained by [NanoIP (`nanoip.net`)](https://www.nanoip.net) — carrier-grade native static ISP & BGP-verified residential proxy infrastructure.

---

## Why This Benchmark Exists

Many proxy buyers searching for regional native static IPs (e.g., Taiwan HiNet `AS3462`, US AT&T `AS7018`, US Verizon `AS701`, South Korea Sejong `AS9848`, Japan Tokyo IIJ `AS2497`, Brazil ML Telecom `AS10704`) receive **broadcast or datacenter IPs** whose geolocation database entry was overridden to a target country while their authoritative RIR record or BGP Origin ASN still points to a hosting provider or foreign registry.

This repository provides:
1. **Zero-dependency verification scripts** (`scripts/verify_native_isp.sh` + MIT CLI [`native-isp-proxy-verifier`](https://github.com/nanoip-org/native-isp-proxy-verifier)) to audit any IP or proxy in seconds.
2. **Verified 6-Carrier Native Static ISP Reference Dataset** (`data/native-carrier-isp-verification-2026.json` / `.csv`, CC BY 4.0).
3. **5-Factor Static ISP TCO & Hidden-Fee Comparison Dataset** (`data/static-isp-tco-tiers-2026.json` / `.csv`, CC BY 4.0).

---

## Quickstart: Verify Any IP or Proxy in One Command

### Option A — Zero-Dependency Bash One-Liner (Linux / macOS / VPS)

```bash
# Audit any public IP directly (prints terminal summary — e.g., Taiwan HiNet AS3462 or US AT&T AS7018)
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) --ip 108.192.0.10

# Audit a live HTTP or SOCKS5 proxy exit IP and output a Markdown table for Reddit/NodeSeek/GitHub
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) \
  --proxy socks5h://USER:PASS@HOST:PORT --markdown
```

### Option B — Full 4-Layer + RFC 1928 SOCKS5 UDP ASSOCIATE Verifier (Node.js 18+)

```bash
npx github:nanoip-org/native-isp-proxy-verifier --proxy socks5://USER:PASS@HOST:PORT
```

### Option C — Browser-Based Free Web Tool (Single & 10-IP Batch Audit, Credentials Stripped Locally)

- **Web Checker**: [https://www.nanoip.net/tools/ip-native-checker](https://www.nanoip.net/tools/ip-native-checker)
- Supports direct shareable links (`?ip=1.34.0.10`) and 1-click **Forum Markdown** export.

---

## The 4-Layer Native Carrier Verification Standard

A static ISP IP is classified as **Native Carrier Aligned** only when all four independent layers agree without cloud/anycast contamination:

| Layer | Authoritative Data Source | Pass Criteria (Genuine Native ISP) | Red Flag (Broadcast / Fake ISP) |
| :--- | :--- | :--- | :--- |
| **1. RIR Registration** | TWNIC/APNIC, ARIN, KRNIC, JPNIC, Registro.br RDAP | Registry country matches target country; registrant is a local telecom/ISP | Foreign RIR country (e.g., RIPE/ARIN block geolocated in Asia) or cloud host handle |
| **2. BGP Origin ASN** | RIPEstat / Team Cymru BGP | Announced by the local carrier's own ASN (`AS3462`, `AS7018`, `AS701`, `AS9848`, `AS2497`, `AS10704`, etc.) | Announced by datacenter/hosting ASN (AWS, OVH, DigitalOcean, M247, Choopa, Leaseweb) |
| **3. Geolocation & Anycast** | ipinfo.io / GeoIP cross-check | City/country aligns with RIR & BGP; `anycast: false`; non-hosting classification | `anycast: true`, country mismatch vs RIR, or `hosting` type |
| **4. rDNS PTR & Protocol Audit** | `dig -x` + RFC 1928 `UDP ASSOCIATE` | Clean carrier PTR (e.g., `...hinet-ip.hinet.net`, `...lightspeed.irvnca.sbcglobal.net`) or intentionally unset PTR; SOCKS5 UDP works without add-ons | Recycled third-party corporate PTR, VPS hostname (`*.vultr.com`), or blocked UDP |

---

## Verified 6-Carrier Native Static ISP Matrix (`data/native-carrier-isp-verification-2026.json`)

Every row below is verified across authoritative RIR RDAP, RIPEstat/Team Cymru BGP Origin, ipinfo geolocation, and reverse DNS hygiene. All 6 carriers are available as 100% single-tenant dedicated static ISP allocations on [NanoIP](https://www.nanoip.net/products/isp) with **20 Mbps dedicated bandwidth, unlimited traffic, HTTP(S) + SOCKS5, default SOCKS5 UDP included ($0 add-on), and $0 payment fees**:

| Market | Selectable Native Carrier | Verified ASN & Org | Authoritative RIR | Verified Location | rDNS Pattern | List Price (30d) | Full Audit Study |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- |
| **Taiwan (TW)** | **Chunghwa Telecom (HiNet)** | `AS3462` (Data Communication Business Group) | TWNIC / APNIC (`HINET-NET`) | Taipei, Taiwan | `…hinet-ip.hinet.net` | $25.00/IP | [Taiwan Guide](https://www.nanoip.net/blog/chunghwa-telecom) |
| **United States (US)** | **AT&T** | `AS7018` (AT&T Enterprises, LLC · Dual-ISP) | ARIN (`SBCIS-SBIS`, `108.192.0.0/10`) | Irvine, CA, USA | `…lightspeed.irvnca.sbcglobal.net` (FCrDNS) | $20.00/IP | [AT&T AS7018 Guide](https://www.nanoip.net/blog/att-as7018-isp-proxy) |
| **United States (US)** | **Verizon** | `AS701` (Verizon Business) | ARIN (`UUNET63`) | Ashburn, VA, USA | None (verify via `AS701` + ARIN) | $13.60/IP | [Verizon AS701 Guide](https://www.nanoip.net/blog/verizon-as701-isp-proxy) |
| **South Korea (KR)** | **Sejong Networks (Sejong Telecom)** | `AS9848` (`SEJONG NETWORKS`) | KRNIC | Seoul, South Korea | None (verify via `AS9848` + KRNIC) | $10.20/IP | [Sejong AS9848 Guide](https://www.nanoip.net/blog/sejong-as9848-isp-proxy) |
| **Japan (JP)** | **Internet Initiative Japan (IIJ)** | `AS2497` (Internet Initiative Japan Inc.) | APNIC / JPNIC (Dual-ISP) | Tokyo, Japan | None (verify via `AS2497` + JPNIC) | $10.20/IP | [IIJ AS2497 Guide](https://www.nanoip.net/blog/iij-as2497-japan-isp-proxy) |
| **Brazil (BR)** | **ML Telecom** | `AS10704` (ML Telecom) | Registro.br / LACNIC (`200.234.128.0/18`, since 2000) | Rio de Janeiro, Brazil | None (verify via `AS10704` + Registro.br) | $10.20/IP | [ML Telecom AS10704 Guide](https://www.nanoip.net/blog/ml-telecom-as10704-brazil-isp-proxy) |

> **Important policy note**: NanoIP does **not** offer a free trial pool (to prevent IP abuse/pollution) and uses username/password authentication (no IP whitelisting). Teams validate a carrier line by testing a single 30-day dedicated IP (20% off first order for new accounts: e.g., $8.16/IP standard, $10.88/IP US Verizon AS701, $16.00/IP US AT&T AS7018).

---

## Normalized 5-Factor Static ISP TCO Benchmark (`data/static-isp-tco-tiers-2026.json`)

Headline "$3–$5/IP" static ISP prices often mask **5 Mbps caps, paid UDP add-ons, broadcast origins, or checkout fees**. When normalized to a production baseline (**20 Mbps sustained, unlimited traffic, single-tenant native carrier IP, HTTP(S) + SOCKS5 + UDP**):

| Market Tier | IP Origin | Default Bandwidth | Protocols & UDP | Checkout Fees | Normalized TCO Multiplier |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Tier 1: Budget Headline ($3–$8/IP)** | Often broadcast or unstated | Frequently capped at 5 Mbps | Often SOCKS5-only; no UDP | +2% to +5% + fixed fee | Cannot meet 20 Mbps native UDP baseline |
| **Tier 2: Modular Add-On Providers** | Native sold as +50%–100% upgrade | 5 Mbps default; 20 Mbps adds +60%–450% | 1 protocol; UDP is a paid add-on | Often adds card/Alipay fee | **1.7× – 5.0×** headline price once normalized |
| **Tier 3: Carrier-Grade All-Inclusive (NanoIP Standard)** | Verifiable native carrier ASN + RIR | **20 Mbps default**, unlimited traffic | **HTTP(S) + SOCKS5 + free default UDP** | **$0 fee** | **1.0× transparent price** (from $10.20/IP list) |

---

## Repository Contents

- `data/native-carrier-isp-verification-2026.json` & `.csv` — 6-carrier 4-layer verification dataset (CC BY 4.0)
- `data/static-isp-tco-tiers-2026.json` & `.csv` — Normalized 5-factor TCO tier dataset (CC BY 4.0)
- `scripts/verify_native_isp.sh` — Zero-dependency Bash/curl 4-layer audit script with `--markdown` export (MIT)
- `CITATION.cff` — Machine-readable academic/benchmark citation metadata
- `HUGGINGFACE_DATASET_CARD.md` — Hugging Face Datasets & Kaggle card

---

## Related Open-Source Tools by NanoIP

- **4-Layer + SOCKS5 UDP Verifier CLI (MIT)**: [github.com/nanoip-org/native-isp-proxy-verifier](https://github.com/nanoip-org/native-isp-proxy-verifier)
- **Dynamic Residential Proxy MCP Server (`@nanoip/residential-mcp`, MIT)**: [github.com/nanoip-org/nanoip-residential-mcp](https://github.com/nanoip-org/nanoip-residential-mcp)
- **Free Web Tools Hub** (IP Checker, Proxy Format Converter, 1,390-ASN Directory, Cost Calculator): [www.nanoip.net/tools](https://www.nanoip.net/tools)

---

## Community Verification Walkthroughs

- **English (Dev.to — US AT&T `AS7018`)**: [Auditing US AT&T (AS7018) Static ISP Proxies Across 4 Network Layers — Plus a Real MaxMind vs. Multi-Feed GeoIP Gotcha](https://dev.to/nanoipnet/auditing-us-att-as7018-static-isp-proxies-across-4-network-layers-plus-a-real-maxmind-vs-10fb)
- **English (Dev.to — 4-Layer CLI)**: [How to Verify Native Static ISP Proxies Programmatically: 4-Layer RDAP, BGP Origin ASN, rDNS & SOCKS5 UDP Audit](https://dev.to/nanoipnet/how-to-verify-native-static-isp-proxies-programmatically-4-layer-rdap-bgp-origin-asn-rdns--29l)
- **日本語 (Zenn)**: [日本の静的ISPプロキシが国内ネイティブ（IIJ AS2497等）か検証する4層手法（RDAP・BGP・UDP・OSS公開）](https://zenn.dev/jonas/articles/9d3f8c0453cf4f)
- **日本語 (Note)**: [Amazon日本・楽天の複数アカウント運用で「偽の日本住宅IP」に引っかからないための10秒チェック手順](https://note.com/jonasvon/n/n826380e904db)
- **한국어 (Velog)**: [한국 고정 ISP 프록시(세종네트웍스 AS9848) 10초 4계층 검증 가이드](https://velog.io/@nanoip-net/korea-native-static-isp-proxy-4-layer-verification-as9848)
- **中文 (NodeSeek)**: [静态住宅 / 原生 ISP 代理 10 秒四层验货脚本与实测讨论](https://www.nodeseek.com/post-1140262-1)

---

## Citation (CC BY 4.0 · Zenodo DOI)

- **Zenodo Archive (OpenAIRE / Software Heritage)**: [https://doi.org/10.5281/zenodo.25370449](https://doi.org/10.5281/zenodo.25370449) (Concept DOI — always resolves to the latest release)
- **Hugging Face Datasets**: [huggingface.co/datasets/NanoIP/native-carrier-isp-verification-2026](https://huggingface.co/datasets/NanoIP/native-carrier-isp-verification-2026)
- **Kaggle Datasets**: [kaggle.com/datasets/nanoip/native-carrier-static-isp-verification-2026](https://www.kaggle.com/datasets/nanoip/native-carrier-static-isp-verification-2026)

```bibtex
@dataset{nanoip_native_isp_2026,
  author       = {NanoIP Network Research},
  title        = {Native Carrier Static ISP Proxy 4-Layer Verification and TCO Datasets (2026)},
  year         = {2026},
  version      = {v2026.12.2},
  publisher    = {Zenodo / NanoIP},
  doi          = {10.5281/zenodo.25370449},
  url          = {https://doi.org/10.5281/zenodo.25370449}
}
```

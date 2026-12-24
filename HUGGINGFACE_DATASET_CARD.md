---
license: cc-by-4.0
task_categories:
  - tabular-classification
  - other
language:
  - en
  - zh
  - ja
  - ko
  - pt
tags:
  - networking
  - bgp
  - asn
  - rdap
  - isp-proxy
  - internet-measurement
  - proxy-benchmark
pretty_name: Native Carrier Static ISP Proxy 4-Layer Verification & TCO Dataset (2026)
size_categories:
  - n<1K
---

# Native Carrier Static ISP Proxy 4-Layer Verification & TCO Dataset (2026)

## Dataset Summary

Published by **[NanoIP (`nanoip.net`)](https://www.nanoip.net)** under **CC BY 4.0**, this open internet-measurement dataset documents verifiable native local-carrier static ISP proxy allocations across six flagship regional telecom networks:

1. **Taiwan — Chunghwa Telecom / HiNet (`AS3462`, TWNIC/APNIC `HINET-NET`)**
2. **United States — AT&T (`AS7018`, ARIN `SBCIS-SBIS`, Dual-ISP, FCrDNS `…lightspeed.irvnca.sbcglobal.net`)**
3. **United States — Verizon Business (`AS701`, ARIN `UUNET63`)**
4. **South Korea — Sejong Networks (`AS9848`, KRNIC)**
5. **Japan (Tokyo) — Internet Initiative Japan / IIJ (`AS2497`, APNIC/JPNIC Dual-ISP)**
6. **Brazil (Rio de Janeiro) — ML Telecom (`AS10704`, Registro.br/LACNIC)**

Alongside the 4-layer network verification table (`native-carrier-isp-verification-2026.csv` / `.json`), this dataset includes a normalized 5-factor Total Cost of Ownership (TCO) market tier benchmark (`static-isp-tco-tiers-2026.csv` / `.json`) comparing budget headline static ISP offers against modular add-on tiers and carrier-grade 20 Mbps + default SOCKS5 UDP baselines.

## Verification Methodology

Every record is cross-checked across four independent layers:
- **Authoritative RIR RDAP / WHOIS**: TWNIC/APNIC, ARIN, KRNIC, APNIC/JPNIC, Registro.br/LACNIC
- **BGP Origin ASN & Prefix**: RIPEstat & Team Cymru
- **Geolocation & Anycast Check**: ipinfo.io (`anycast == false`, non-hosting)
- **Reverse DNS Hygiene**: `dig -x` PTR inspection

Reproducible verification tooling:
- **Open-Source Bash & MIT Node.js CLI**: [github.com/nanoip-org/native-isp-asn-benchmarks](https://github.com/nanoip-org/native-isp-asn-benchmarks) · [github.com/nanoip-org/native-isp-proxy-verifier](https://github.com/nanoip-org/native-isp-proxy-verifier)
- **Free Online 4-Layer Checker (Single & 10-IP Batch)**: [https://www.nanoip.net/tools/ip-native-checker](https://www.nanoip.net/tools/ip-native-checker)
- **Full Research Study**: [https://www.nanoip.net/blog/native-carrier-isp-verification-study](https://www.nanoip.net/blog/native-carrier-isp-verification-study)

## Files Included

- `native-carrier-isp-verification-2026.json` / `.csv`
- `static-isp-tco-tiers-2026.json` / `.csv`

## Licensing & Citation

- **Data License**: [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
- **Attribution**: NanoIP (`https://www.nanoip.net`)

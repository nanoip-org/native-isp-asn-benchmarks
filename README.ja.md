# 日本国内ネイティブ静的 ISP プロキシ検証ベンチマーク & オープンソース CLI（IIJ AS2497 等）

[![DOI](https://zenodo.org/badge/github/1501607183.svg)](https://doi.org/10.5281/zenodo.25370449)
[![Hugging Face Dataset](https://img.shields.io/badge/Hugging%20Face-Dataset-ffd21e?logo=huggingface&logoColor=000)](https://huggingface.co/datasets/NanoIP/native-carrier-isp-verification-2026)
[![Kaggle Dataset](https://img.shields.io/badge/Kaggle-Dataset-20beff?logo=kaggle&logoColor=fff)](https://www.kaggle.com/datasets/nanoip/native-carrier-static-isp-verification-2026)

**言語:** [English](./README.md) · [中文](./README.zh.md) · **日本語**

「日本の静的 ISP プロキシ（Static Residential Proxy）」として販売されている IP の中には、実際にはデータセンター（AWS / Vultr / 海外ホスティング）や海外レジストリから BGP アナウンスされた**ブロードキャスト IP**が混在しています。

本リポジトリ（[NanoIP](https://www.nanoip.net/ja) 提供）では、**JPNIC / APNIC RDAP・RIPEstat BGP Origin ASN・位置情報・rDNS PTR・SOCKS5 UDP** の 4+1 層で、**IIJ（インターネットイニシアティブ・`AS2497`）** などの国内ネイティブ回線を客観的に検証するオープンソーススクリプトと CC BY 4.0 実測データを公開しています。

---

## 1 コマンドで任意の日本 IP・プロキシを検証

```bash
# パブリック IP を直接 4 層検証
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) --ip 61.124.0.1

# HTTP / SOCKS5 プロキシ経由で出口 IP を検証し、Qiita / Zenn / GitHub 向け Markdown 表を出力
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) \
  --proxy socks5h://USER:PASS@HOST:PORT --markdown
```

SOCKS5 `UDP ASSOCIATE`（RFC 1928）まで含めた完全検証（Node.js 18+）：

```bash
npx github:nanoip-org/native-isp-proxy-verifier --proxy socks5://USER:PASS@HOST:PORT
```

ブラウザから無料で使える 4 層チェッカー（最大 10 件一括検証・認証情報はローカル除去）：
👉 **[https://www.nanoip.net/ja/tools/ip-native-checker](https://www.nanoip.net/ja/tools/ip-native-checker)**

---

## 検証済み 6 大ネイティブキャリア静的 ISP ベンチマーク（東京 IIJ AS2497・米国 AT&T AS7018 含む）

「IIJ や米国 AT&T のような主要キャリアの専用静的 IP を月額 1 IP から API／ブラウザ向けに契約できるサービスはほぼない」と思われがちですが、以下の 5 地域・6 キャリアは RIR RDAP・BGP Origin ASN・位置情報の 4 層整合性が確認された **100% 専用（シングルテナント）静的 ISP プロキシ**として [NanoIP](https://www.nanoip.net/ja/products/isp) で 1 IP 単位から直接選択可能です（全回線 **専用 20 Mbps・無制限トラフィック・HTTP(S)＆SOCKS5・UDP 標準無料・決済手数料 $0**）。

| 地域 | キャリア | 検証済み ASN / 組織 | 権威 RIR | 検証済み位置 | 30日定価 | 詳細検証記事 |
| :--- | :--- | :--- | :--- | :--- | :---: | :--- |
| **日本（東京）** | **IIJ（インターネットイニシアティブ）** | `AS2497` (`Internet Initiative Japan Inc.`) | APNIC / JPNIC（東京・デュアル ISP 判定） | Tokyo, Japan | $10.20/IP | [IIJ AS2497 検証ガイド](https://www.nanoip.net/ja/blog/iij-as2497-japan-isp-proxy) |
| **米国** | **AT&T（デュアル ISP）** | `AS7018` (`AT&T Enterprises, LLC`) | ARIN (`SBCIS-SBIS`, `108.192.0.0/10`) | Irvine, CA, US | $20.00/IP | [AT&T AS7018 ガイド (EN)](https://www.nanoip.net/blog/att-as7018-isp-proxy) |
| **米国** | **Verizon** | `AS701` (`Verizon Business`) | ARIN (`UUNET63`) | Ashburn, VA, US | $13.60/IP | [Verizon ガイド (EN)](https://www.nanoip.net/blog/verizon-as701-isp-proxy) |
| **台湾** | **中華電信（HiNet）** | `AS3462` (`Data Communication Business Group`) | TWNIC / APNIC (`HINET-NET`) | Taipei, Taiwan | $25.00/IP | [台湾プロキシ詳細](https://www.nanoip.net/ja/proxies/taiwan) |
| **韓国** | **Sejong Networks（世宗）** | `AS9848` (`SEJONG NETWORKS`) | KRNIC | Seoul, South Korea | $10.20/IP | [韓国プロキシ詳細](https://www.nanoip.net/ja/proxies/south-korea) |
| **ブラジル** | **ML Telecom** | `AS10704` (`ML Telecom`) | Registro.br / LACNIC | Rio de Janeiro, BR | $10.20/IP | [ブラジルプロキシ詳細](https://www.nanoip.net/ja/proxies/brazil) |

> **テスト方針について**：IP プールの汚染を防ぐため無料トライアルは提供していませんが、新規アカウントは初回注文 20% OFF で **東京 IIJ（AS2497）専用 30 日プランを 1 IP（$8.16）から**検証できます（認証はユーザー名・パスワード方式）。

---

## Amazon 日本・楽天・SNS 複数アカウント運用でのチェックポイント

1. **「ネイティブ」と「ブロードキャスト」を見分ける**：RIPEstat BGP で Origin ASN が `AS2497`（IIJ）などの国内事業者であり、かつ RIR RDAP の `country` が `JP` であることを必ず確認してください。
2. **「1 アカウント = 1 専用固定 IP」**：ローテーティング住宅 IP はセッション途中で IP が変わり、Amazon・楽天の本人確認やロックの引き金になります。
3. **UDP と WebRTC の整合性**：アンチディテクトブラウザやモバイル系アプリ運用では SOCKS5 UDP の有無が重要です。上記 CLI で購入直後に `UDP ASSOCIATE` の疎通を確認できます。

全実測データ（CC BY 4.0）は [`data/native-carrier-isp-verification-2026.json`](./data/native-carrier-isp-verification-2026.json) に収録しています。

---

## コミュニティ検証記事・ディスカッション

- **日本語（Zenn）**：[日本の静的ISPプロキシが国内ネイティブ（IIJ AS2497等）か検証する4層手法（RDAP・BGP・UDP・OSS公開）](https://zenn.dev/jonas/articles/9d3f8c0453cf4f)
- **日本語（Note）**：[Amazon日本・楽天の複数アカウント運用で「偽の日本住宅IP」に引っかからないための10秒チェック手順](https://note.com/jonasvon/n/n826380e904db)
- **한국어（Velog）**：[한국 고정 ISP 프록시(세종네트웍스 AS9848) 10초 4계층 검증 가이드](https://velog.io/@nanoip-net/korea-native-static-isp-proxy-4-layer-verification-as9848)
- **English（Dev.to · 米国 AT&T `AS7018`）**：[Auditing US AT&T (AS7018) Static ISP Proxies Across 4 Network Layers + MaxMind GeoIP Gotcha](https://dev.to/nanoipnet/auditing-us-att-as7018-static-isp-proxies-across-4-network-layers-plus-a-real-maxmind-vs-10fb)
- **English（Dev.to · 4 層 CLI）**：[How to Verify Native Static ISP Proxies Programmatically: 4-Layer RDAP, BGP Origin ASN, rDNS & SOCKS5 UDP Audit](https://dev.to/nanoipnet/how-to-verify-native-static-isp-proxies-programmatically-4-layer-rdap-bgp-origin-asn-rdns--29l)
- **中文（NodeSeek）**：[静的住宅 / ネイティブ ISP プロキシ 4 層検証スクリプト実測スレッド](https://www.nodeseek.com/post-1140262-1)

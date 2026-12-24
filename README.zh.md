# 2026 原生运营商静态住宅 ISP 代理四层验真基准与开源脚本（TW / US / KR / JP / BR）

[![DOI](https://zenodo.org/badge/github/1501607183.svg)](https://doi.org/10.5281/zenodo.25370449)
[![Hugging Face Dataset](https://img.shields.io/badge/Hugging%20Face-Dataset-ffd21e?logo=huggingface&logoColor=000)](https://huggingface.co/datasets/NanoIP/native-carrier-isp-verification-2026)
[![Kaggle Dataset](https://img.shields.io/badge/Kaggle-Dataset-20beff?logo=kaggle&logoColor=fff)](https://www.kaggle.com/datasets/nanoip/native-carrier-static-isp-verification-2026)

**语言版本:** [English](./README.md) · **简体中文 / 繁體中文** · [日本語（IIJ AS2497）](./README.ja.md)

本仓库由 [NanoIP (`nanoip.net`)](https://www.nanoip.net/zh) 维护，提供 **100% 可复现、零依赖的静态住宅 ISP 四层验真脚本**（MIT 协议）与 **CC BY 4.0 开放实测数据集**，帮助跨境电商（Shopee 台湾、Amazon、TikTok Shop、Coupang、日本乐天）、社媒矩阵与指纹浏览器团队一眼识破“机房 IP 套壳 / 跨区广播 IP / 假双 ISP”。

---

## 一键终端四层验真脚本（支持直查 IP 或实测代理出口）

不想只听商家口头宣传“原生双 ISP”？直接用命令行交叉核验 **权威 RIR RDAP + RIPEstat BGP Origin ASN + 地理归属/Anycast + 反向 DNS (PTR)**：

```bash
# 1. 直接查验任意公网 IP（输出终端报告，例如美国 AT&T AS7018 或台湾 HiNet AS3462）
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) --ip 108.192.0.10

# 2. 直接通过 HTTP 或 SOCKS5 代理实测出口 IP，并输出可直接粘贴到 NodeSeek / V2EX / Reddit 的 Markdown 表格
bash <(curl -fsSL https://raw.githubusercontent.com/nanoip-org/native-isp-asn-benchmarks/main/scripts/verify_native_isp.sh) \
  --proxy socks5h://USER:PASS@HOST:PORT --markdown
```

如需同时验证 **RFC 1928 SOCKS5 `UDP ASSOCIATE`**（WebRTC / HTTP/3 / 云手机刚需）：

```bash
npx github:nanoip-org/native-isp-proxy-verifier --proxy socks5://USER:PASS@HOST:PORT
```

在线免安装网页版（支持一次批量粘贴 10 条代理，账密纯本地剥离不上传，一键复制论坛 Markdown 表）：
👉 **[https://www.nanoip.net/zh/tools/ip-native-checker](https://www.nanoip.net/zh/tools/ip-native-checker)**

---

## 为什么很多“双 ISP / 原生住宅”经不起四层核验？

| 核验层级 | 权威数据源 | 真原生静态 ISP 特征 | 常见坑（广播 IP / 伪住宅） |
| :--- | :--- | :--- | :--- |
| **第 1 层：RIR 权威注册库** | TWNIC/APNIC、ARIN、KRNIC、JPNIC、Registro.br RDAP | 注册国家与目标国一致，持有人为本土电信商 | 欧美 RIR 注册段被 BGP 广播到亚洲，或归属云服务器商 |
| **第 2 层：BGP 源自治系统号** | RIPEstat / Team Cymru BGP | 由本地运营商自有 ASN 直接宣告（如 `AS3462` / `AS7018` / `AS701` / `AS9848` / `AS2497` / `AS10704`） | 源 ASN 为数据中心/托管机房（OVH、DigitalOcean、M247、Choopa 等） |
| **第 3 层：地理定位 & Anycast** | ipinfo.io 交叉比对 | 定位城市与 RIR/BGP 一致、`anycast: false`、非 `hosting` | 跨国偏移、`anycast: true` 或被判为 `hosting` |
| **第 4 层：rDNS PTR & UDP** | `dig -x` + SOCKS5 UDP 握手 | 干净运营商 PTR（如 `…hinet-ip.hinet.net`、`…lightspeed.irvnca.sbcglobal.net`）或干净无残留；默认通 UDP | 残留他司企业域名/VPS 主机名，或阉割 SOCKS5 UDP |

---

## 六大原生运营商静态 ISP 实测基准矩阵（CC BY 4.0 数据集）

完整原始 JSON/CSV 位于 [`data/native-carrier-isp-verification-2026.json`](./data/native-carrier-isp-verification-2026.json)。以下 6 条线路均可在 [NanoIP 静态 ISP 后台](https://www.nanoip.net/zh/products/isp) 直接按运营商选购，全系标配 **100% 单客户独享、20 Mbps 不限流量、HTTP(S)+SOCKS5 双协议、默认免费 UDP、0 支付手续费**：

| 地区 | 可直选原生运营商 | 实测 ASN 与机构 | 权威 RIR 注册机构 | 实测定位 | rDNS 特征 | 30天标价 | 深度验真指南 |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- |
| **台湾 (TW)** | **中华电信（HiNet）** | `AS3462` (Data Communication Business Group) | TWNIC / APNIC (`HINET-NET`) | 台北 | `…hinet-ip.hinet.net` | $25.00/IP | [中华电信指南](https://www.nanoip.net/zh/blog/chunghwa-telecom) · [代理 vs VPS](https://www.nanoip.net/zh/blog/chunghwa-isp-proxy-vs-vps) |
| **美国 (US)** | **AT&T（双 ISP）** | `AS7018` (`AT&T Enterprises, LLC`) | ARIN (`SBCIS-SBIS`, `108.192.0.0/10`) | 加州尔湾 (Irvine) | `…lightspeed.irvnca.sbcglobal.net`（FCrDNS） | $20.00/IP | [AT&T AS7018 指南](https://www.nanoip.net/zh/blog/att-as7018-isp-proxy) |
| **美国 (US)** | **Verizon** | `AS701` (Verizon Business) | ARIN (`UUNET63`) | 弗吉尼亚 Ashburn | 无 PTR（按 `AS701`+ARIN 核验） | $13.60/IP | [Verizon AS701 指南](https://www.nanoip.net/zh/blog/verizon-as701-isp-proxy) |
| **韩国 (KR)** | **世宗电信（Sejong Networks）** | `AS9848` (`SEJONG NETWORKS`) | KRNIC | 首尔 | 无 PTR（按 `AS9848`+KRNIC 核验） | $10.20/IP | [世宗 AS9848 指南](https://www.nanoip.net/zh/blog/sejong-as9848-isp-proxy) |
| **日本 (JP)** | **IIJ (Internet Initiative Japan)** | `AS2497` (Internet Initiative Japan Inc.) | APNIC / JPNIC（东京双 ISP） | 东京 | 无 PTR（按 `AS2497`+JPNIC 核验） | $10.20/IP | [东京 IIJ AS2497 指南](https://www.nanoip.net/zh/blog/iij-as2497-japan-isp-proxy) |
| **巴西 (BR)** | **ML Telecom** | `AS10704` (ML Telecom) | Registro.br / LACNIC（2000年直分） | 里约热内卢 | 无 PTR（按 `AS10704`+Registro.br） | $10.20/IP | [巴西 ML Telecom 指南](https://www.nanoip.net/zh/blog/ml-telecom-as10704-brazil-isp-proxy) |

> **透明政策说明**：NanoIP **不设免费试用池**（避免羊毛脚本污染独享段），仅支持账密认证（无 IP 白名单）。团队实测可直接用新客首单 8 折单买 1 条 30 天独享 IP（标准区首单 $8.16/IP，美区 Verizon AS701 首单 $10.88/IP，美区 AT&T AS7018 首单 $16.00/IP）或 1 GB 动态住宅入门包（$4.50）自行跑脚本验真。

---

## 客观对比：原生静态 ISP 代理 vs 自购家宽 VPS（如台湾 HiNet / 韩国 / 日本 VDS）

在 NodeSeek / 跨境圈经常有人纠结：做多账号（Shopee、TikTok Shop、亚马逊、Coupang）到底买现成原生静态 ISP 代理，还是自己买台湾/美区/日韩家宽 VPS（如 PQS、LisaHost 等）搭节点？

| 对比维度 | 现成原生静态 ISP 代理（如 NanoIP） | 自购家宽 VPS / VDS 搭代理节点 |
| :--- | :--- | :--- |
| **1–3 个账号** | 直接填进 AdsPower / 比特浏览器，3 分钟上线 | 单台 VPS 费用通常偏高，但适合需要远程 Windows 桌面的人 |
| **10–100 个多账号矩阵** | 每号 1 条独立 IP（$8.16–$25/IP），零运维、不共用宿主机、可按需随时增减 | 每增 1 个独立干净 IP 往往需加购多台 VPS 或高价附加 IP，且要自己维护 Xray/SOCKS5/防火墙/中转 |
| **SOCKS5 UDP & 双协议** | 开箱自带 HTTP(S)+SOCKS5 与默认免费 UDP | 需自行配置 UDP 转发与防火墙放行，排障成本高 |
| **IP 卫生风险** | 100% 单租户独享，下单前明确展示运营商 ASN | 部分动态拨号 VPS 重启换 IP 会触发电商二次验证，选错易买到广播段 |

详细测算与 5 维度隐性成本拆解见：[`data/static-isp-tco-tiers-2026.json`](./data/static-isp-tco-tiers-2026.json) 与 [中华电信静态 ISP 代理 vs 家宽 VPS 对比报告](https://www.nanoip.net/zh/blog/chunghwa-isp-proxy-vs-vps)。

---

## 社区实测与讨论汇总

- **中文（NodeSeek）**：[买完静态住宅 / ISP 代理如何 10 秒四层验货与实测讨论](https://www.nodeseek.com/post-1140262-1)
- **English（Dev.to · 美国 AT&T `AS7018`）**：[Auditing US AT&T (AS7018) Static ISP Proxies Across 4 Network Layers + MaxMind GeoIP Gotcha](https://dev.to/nanoipnet/auditing-us-att-as7018-static-isp-proxies-across-4-network-layers-plus-a-real-maxmind-vs-10fb)
- **English（Dev.to · 四层 CLI）**：[How to Verify Native Static ISP Proxies Programmatically (4-Layer RDAP / BGP / UDP Audit)](https://dev.to/nanoipnet/how-to-verify-native-static-isp-proxies-programmatically-4-layer-rdap-bgp-origin-asn-rdns--29l)
- **日本語（Zenn）**：[日本の静的ISPプロキシが国内ネイティブ（IIJ AS2497等）か検証する4層手法](https://zenn.dev/jonas/articles/9d3f8c0453cf4f)
- **日本語（Note）**：[Amazon日本・楽天の複数アカウント運用で「偽の日本住宅IP」に引っかからないための10秒チェック手順](https://note.com/jonasvon/n/n826380e904db)
- **한국어（Velog）**：[한국 고정 ISP 프록시(세종네트웍스 AS9848) 10초 4계층 검증 가이드](https://velog.io/@nanoip-net/korea-native-static-isp-proxy-4-layer-verification-as9848)

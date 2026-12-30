---
name: network-diagnostics
description: Runs structured bottom-up network diagnostics across L3 routing, DNS, TCP ports, TLS/mTLS certificates, HTTP/gRPC/proxies, and Kubernetes networking. Use when debugging connection refused, timeouts, DNS failures, TLS errors, CORS/proxy issues, packet loss, or Kubernetes service reachability problems.
---

# Network Diagnostics

Isolate network failures systematically **from the bottom layer up** so you pinpoint the exact failing hop (routing, DNS, port, firewall, TLS, proxy, or app) in minutes instead of guessing.

## Layered Troubleshooting Playbook

Start at the lowest unverified layer and stop as soon as a layer fails:

| Layer | Question | Primary Commands |
|-------|----------|------------------|
| **L1–L3 (Routing & MTU)** | Does traffic reach the host/subnet without loss or fragmentation? | `ip addr`, `ip route get <ip>`, `ping -c 4 <host>`, `mtr -rwzbc 10 <host>`, `ping -M do -s 1472 <host>` (Linux) / `ping -D -s 1472 <host>` (macOS) |
| **DNS** | Does the name resolve to the expected IP with sane TTL? | `dig +short <host>`, `dig +trace <host>`, `dig @<dns-ip> <host>`, check `/etc/resolv.conf` & `/etc/hosts` |
| **TCP / Ports** | Is the target listening and reachable past firewalls/SGs? | `nc -vz -w 3 <host> <port>`, `ss -lntp` (Linux) / `lsof -nP -iTCP:<port> -sTCP:LISTEN` (macOS) |
| **TLS / mTLS** | Valid chain, SNI, SAN, expiry, protocol, cipher, client cert? | `openssl s_client -connect <host>:<port> -servername <host> -showcerts </dev/null` |
| **HTTP / gRPC / Proxy** | Exact status, redirects, CORS, proxy env vars, latency breakdown? | `curl -sS -i -w '\ndns=%{time_namelookup} tcp=%{time_connect} tls=%{time_appconnect} ttfb=%{time_starttransfer} total=%{time_total}\n' <url>`, `grpcurl -v` |
| **Kubernetes / Containers** | Service selector, Endpoints, NetworkPolicy, CoreDNS, Ingress? | `kubectl get svc,endpoints,pods -o wide`, `kubectl describe ingress`, `kubectl get networkpolicy`, `kubectl logs -n kube-system -l k8s-app=kube-dns` |

## Fast Error-Signature Triage

| Symptom | Most Likely Root Cause | Check First |
|---------|------------------------|-------------|
| `NXDOMAIN` / `Could not resolve host` | Typo, missing record, wrong DNS server, split-horizon VPN, K8s `ndots:5` | `dig` against default resolver vs. `8.8.8.8` / CoreDNS |
| `Connection refused` (fast) | Process down, bound to `127.0.0.1` instead of `0.0.0.0`, wrong port | `ss -lntp` / `lsof` inside target host/pod |
| `Connection timed out` (hangs) | Firewall / Security Group / NACL / `NetworkPolicy` silent drop, missing route | `nc -vz -w 3`, SG/NACL egress+ingress, `mtr` |
| `TLS handshake failure` / `x509` | Expired cert, missing intermediate CA, SNI/SAN mismatch, clock skew, corporate MITM CA | `openssl s_client` dates, subject/SAN, verify chain, `date -u` |
| `502 Bad Gateway` / `504 Gateway Timeout` | Upstream crashed/unreachable (502) or LB idle timeout < app duration (504) | Upstream logs + LB/Ingress timeout vs. app p99 |
| Intermittent stalls on large payloads | Path MTU black hole (VPN/overlay/VXLAN dropping ICMP Frag Needed) | `ping -M do -s 1400/1300` |
| `CORS` blocked in browser (works in `curl`) | Missing `Access-Control-Allow-*` or preflight `OPTIONS` rejected | `curl -X OPTIONS -H "Origin: ..." -H "Access-Control-Request-Method: ..." -i` |

## Safety & Hygiene Rules

- Check `env | grep -i proxy` (`HTTP_PROXY`, `HTTPS_PROXY`, `NO_PROXY`) before assuming the app is broken.
- Never "fix" TLS errors by disabling verification (`curl -k`, `rejectUnauthorized: false`) in production — fix the CA chain or cert.
- Never open `0.0.0.0/0` security group rules to "test if it's a firewall" — allow only the exact source CIDR/SG and port.
- Redact tokens, `Authorization` headers, cookies, and session IDs before pasting `curl -v` output into tickets or logs.

## Diagnostic Report Format

```markdown
## Network Diagnosis: <Source> -> <Target:Port>
- **Failing Layer:** L3 | DNS | TCP | TLS | HTTP/Proxy | Kubernetes
- **Exact Error & Timing:** <dns / tcp / tls / ttfb / total>
- **Evidence:** <trimmed command + key output line>
- **Root Cause:** <single verified cause>
- **Fix & Rollback:** <exact change + how to verify + how to revert>
```

## Anti-Patterns to Avoid

- Jumping straight to app code when `dig` or `nc -vz` hasn't even confirmed connectivity.
- Debugging inside a browser only without isolating via `curl` (hides CORS vs. TLS vs. proxy differences).
- Ignoring egress rules, return routes, NAT gateways, or `NO_PROXY` mismatches.
- Pasting full unredacted `curl -v` headers containing bearer tokens or cookies.

## Verification

1. Confirm each layer below the failure passed (routing -> DNS -> TCP -> TLS -> HTTP).
2. Re-run the exact failing probe after the fix and capture timing + status code.
3. Confirm no temporary permissive firewall rules or disabled TLS flags remain.

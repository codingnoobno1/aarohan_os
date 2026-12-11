# 17 — Agent and MCP API architecture

## Principles

- Agents are **ordinary unprivileged userspace processes**. They never get kernel memory, raw devices or root.
- Every agent action goes through `aarohan-agentd`, a userspace broker that checks capabilities, asks for approval where required, enforces limits and writes an audit log.
- The broker exposes the same functions as an **MCP server** (for external AI clients) and as JSON-RPC on a Unix socket (for local agents).
- Untrusted agent tools run as **WebAssembly components** (Wasmtime) with only the WASI capabilities their grant allows.

## Function catalogue (v1)

| Area | Functions | Default scope | Approval |
|---|---|---|---|
| Process | `process.list`, `process.inspect`, `process.signal` (own processes only) | read / own | `signal` on others: yes |
| Filesystem | `fs.read`, `fs.list`, `fs.write` (within granted roots) | path-scoped | outside roots: denied |
| SDK | `sdk.list`, `sdk.doctor`, `sdk.install`, `sdk.remove` | `sdk.read` / `sdk.admin` | install/remove: yes |
| Build | `build.run` (in a sandbox), `compiler.exec` | project-scoped | first run per project: yes |
| Apps | `app.run` (sandboxed), `app.stop` | own | network access: yes |
| Diagnostics | `diag.logs`, `diag.runtime` (capability matrix, syscall coverage) | read | no |
| Monitoring | `monitor.cpu`, `monitor.mem`, `monitor.disk` | read | no |
| Network | `net.status`, `net.configure` | read / admin | configure: yes |
| Services | `service.status`, `service.restart` | read / admin | restart: yes |
| Dependencies | `deps.resolve`, `deps.fetch` | project-scoped | fetch from new origin: yes |

## Security model

| Mechanism | Design |
|---|---|
| Identity | Each agent runs as its own Linux uid; the broker authenticates callers with `SO_PEERCRED` on the Unix socket. MCP remote clients use OAuth 2.1 per the MCP spec |
| Capability tokens | Signed, short-lived tokens: `{agent, scopes[], roots[], limits, expiry}`; scopes like `fs.read:/home/u/project` |
| Authorization | Deny by default; scope match plus a per-function policy |
| Approval gates | Functions marked "yes" above block until the human approves in the UI/CLI; approvals are per action, never standing |
| Resource limits | `prlimit` (CPU, memory, files), cgroups when available, wall-clock timeouts in the broker |
| Isolation | Separate uid, mount namespace / chroot for builds when the kernel supports it; WebAssembly for third-party tools |
| Audit | Append-only log: time, agent, function, arguments hash, decision, approver, result |
| Versioning | Function names carry the major version (`fs.v1.read`); the MCP tool list advertises versions |

## Kernel requirements this adds

Unix sockets with `SO_PEERCRED`, per-uid permissions, `prlimit`, and later namespaces/cgroups. All are Linux interfaces, so they
are requirements on StarryOS's Linux compatibility, not new kernel APIs. Status: NOT TESTED; design only.

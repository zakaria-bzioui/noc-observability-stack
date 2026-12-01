# NOC Observability Stack

A production-style monitoring stack for a Network Operations Center, fully provisioned from code:

- **Zabbix 7.0** (server + web frontend + agent 2) for infrastructure and network monitoring
- **Prometheus** for metrics collection with ready-made alert rules
- **Alertmanager** for alert routing, grouping and inhibition
- **Grafana** as the single pane of glass, with datasources and dashboards provisioned as code

Everything runs on Docker Compose. No manual clicking in UIs: datasources, dashboards, scrape configs and alert rules all live in this repository.

## Architecture

```mermaid
flowchart LR
    subgraph Hosts
        NE[node-exporter]
        ZA[zabbix-agent2]
    end
    subgraph Stack
        P[Prometheus] --> AM[Alertmanager]
        ZS[Zabbix server] --> DB[(PostgreSQL)]
        ZS --> ZW[Zabbix web]
        G[Grafana]
    end
    NE --> P
    ZA --> ZS
    P --> G
    ZS --> G
    AM -->|webhook| OPS[On-call / chat]
```

## Components

| Component    | URL                   | Default login          |
| ------------ | --------------------- | ---------------------- |
| Grafana      | http://localhost:3000 | `admin` / see `.env`   |
| Zabbix web   | http://localhost:8080 | `Admin` / `zabbix`     |
| Prometheus   | http://localhost:9090 | -                      |
| Alertmanager | http://localhost:9093 | -                      |

## Quick start

```bash
cp .env.example .env   # adjust passwords before exposing anything
docker compose up -d
./scripts/smoke.sh     # checks every web endpoint
```

Grafana comes up with two datasources (Prometheus, Zabbix) and a Node Exporter
dashboard already loaded. Prometheus scrapes `node-exporter` and evaluates the
rules in `prometheus/rules/`. Zabbix auto-registers the local `zabbix-agent2`
container; add your own hosts from the frontend or via the Zabbix API.

## Repository layout

```text
.
├── docker-compose.yml          # the whole stack
├── .env.example                # versions, ports, credentials (copy to .env)
├── Makefile                    # up / down / logs / validate / smoke
├── grafana/
│   ├── provisioning/           # datasources + dashboard provider
│   └── dashboards/             # JSON dashboards loaded at startup
├── prometheus/
│   ├── prometheus.yml          # scrape configs + alertmanager wiring
│   └── rules/                  # alert rules (node down, CPU, memory, disk)
├── alertmanager/
│   └── alertmanager.yml        # routing tree, inhibition, webhook receiver
├── zabbix/                     # (compose-driven; templates live in my zabbix-templates repo)
├── scripts/smoke.sh            # endpoint health checks
└── docs/operations.md          # day-2 operations
```

Related repositories: [zabbix-templates](https://github.com/zakaria-bzioui/zabbix-templates),
[grafana-dashboards](https://github.com/zakaria-bzioui/grafana-dashboards),
[ansible-playbooks](https://github.com/zakaria-bzioui/ansible-playbooks).

## Alerting flow

1. Prometheus evaluates `prometheus/rules/node-alerts.yml` and fires to Alertmanager.
2. Alertmanager groups, routes by severity and inhibits warnings shadowed by a critical alert.
3. Zabbix handles host/network alerting with its own triggers and media types.

## CI

Every push runs yamllint, `docker compose config` validation, dashboard JSON
validation and shellcheck (see `.github/workflows/ci.yml`).

## Notes

- This stack is meant for a lab or as a starting point: test before production use.
- Default credentials are lab-only. Change everything in `.env`.
- All versions are pinned in `.env.example` so upgrades are explicit.

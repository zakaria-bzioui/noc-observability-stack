# Operations

## Start / stop

```bash
make up       # docker compose up -d
make ps       # container status
make logs     # follow logs
make down     # stop everything (volumes are kept)
```

Data lives in three named volumes: `pgdata` (Zabbix database), `grafana-data`
(Grafana state) and `prometheus-data` (metrics, 15-day retention). Remove them
with `docker compose down -v` only if you want a full reset.

## First login

- Grafana: `admin` / value of `GRAFANA_ADMIN_PASSWORD` in `.env`.
- Zabbix web: `Admin` / `zabbix` (change it right away under Users).

## Add a host to Zabbix

1. Data collection -> Hosts -> Create host.
2. Attach a template, for example one from the
   [zabbix-templates](https://github.com/zakaria-bzioui/zabbix-templates) repo.
3. Point the host's agent at `zabbix-server` (port 10051) or use active checks.

## Add a Prometheus scrape target

Edit `prometheus/prometheus.yml`, add a job under `scrape_configs`, then:

```bash
docker compose restart prometheus
```

## Wire real alert notifications

`alertmanager/alertmanager.yml` ships with a placeholder webhook receiver
(`http://127.0.0.1:5001/`). Replace it with your Slack/Teams/PagerDuty
endpoint, then `docker compose restart alertmanager`. Validate the config
first with `amtool check-config alertmanager/alertmanager.yml` if you have it.

## Backup

Back up the volumes, for example:

```bash
docker run --rm -v noc-observability-stack_pgdata:/data -v "$PWD":/backup \
  alpine tar czf /backup/pgdata-$(date +%F).tar.gz -C /data .
```

## Upgrade

Bump versions in `.env`, then `docker compose pull && docker compose up -d`.
Check each component's release notes first, especially Zabbix.

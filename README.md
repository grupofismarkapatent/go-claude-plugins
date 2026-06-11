# go-claude-plugins

Battle-tested Claude Code plugins from a real software team — distilled from months of daily multi-machine, multi-agent use. Everything here is generic and configurable: no company internals, no hard-coded schedules, no infrastructure assumptions.

> 🇹🇷 Türkçe özet aşağıda.

## Install

```
/plugin marketplace add grupofismarkapatent/go-claude-plugins
```

Then install individual plugins:

```
/plugin install working-hours@go-claude-plugins
```

## Plugins

| Plugin | Description |
|---|---|
| [working-hours](plugins/working-hours/) | Time-aware greetings + business-hours guard for risky production actions. Schedule fully configurable via `working-hours.json`. |

More on the way: Jenkins REST API patterns (CSRF crumb, multibranch pipelines), MCP server starter, Teams webhook notifications, incident triage runbooks, and a 4-stage ticket pipeline (Planner → Coder → Tester → Reviewer).

## Philosophy

Each plugin started life as an internal skill solving a real, recurring problem. Before publishing, we:

1. **Genericize** — schedules, URLs, and conventions become configuration, not constants.
2. **Sanitize** — no internal hostnames, credentials, ticket keys, or team specifics.
3. **Keep the scars** — the "anti-patterns" sections document the actual mistakes that motivated each rule.

## Türkçe

Bu repo, Grup Ofis'in günlük Claude Code kullanımından damıtılmış, jenerikleştirilmiş skill/plugin paketlerini içerir. Her paket gerçek bir tekrarlayan problemi çözmek için doğdu; yayınlanmadan önce firma-spesifik her şey (saatler, URL'ler, konvansiyonlar) konfigürasyona taşındı. Kurulum yukarıdaki komutlarla yapılır; her plugin'in kendi README'si vardır.

## License

MIT

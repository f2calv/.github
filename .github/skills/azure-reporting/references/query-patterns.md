# Cost, Usage and Retail Query Patterns

Load the section matching the selected data source before invoking its read-only script.

## Subscription Costs

```powershell
$scripts = './.github/skills/azure-reporting/scripts'
& "$scripts/Get-AzureCostSummary.ps1" -Subscription '<subscription>'                       # month to date by service
& "$scripts/Get-AzureCostSummary.ps1" -Subscription '<subscription>' -GroupBy ResourceGroupName
& "$scripts/Get-AzureCostSummary.ps1" -Subscription '<subscription>' -GroupBy ServiceName, Meter -ServiceName 'Storage'
& "$scripts/Get-AzureCostSummary.ps1" -Subscription '<subscription>' -From 2026-01-01 -To 2026-01-31 -Granularity Daily
```

- Group by `ServiceName` first; its values (for example `Foundry Models`, `Azure Kubernetes Service`,
  `Storage`, `Bandwidth`) are what `-ServiceName` filters accept. Other useful dimensions are
  `MeterCategory`, `MeterSubCategory`, `Meter`, `ResourceGroupName`, `ResourceType` and
  `ResourceLocation`; the API allows two per query.
- Use `-CostType AmortizedCost` when reservations or savings plans should be spread over their term.
- AKS cost appears under the node pool's virtual machines, disks, load balancer and public IPs, often
  in the managed `MC_*` resource group; group by `ResourceGroupName` to attribute it.
- The API throttles hard per scope (429 after a few queries a minute). The script retries with
  backoff from 30 seconds; batch questions into fewer, wider queries rather than many narrow ones.

## Model Token Usage

```powershell
& "$scripts/Get-AzureModelUsage.ps1" -Subscription '<subscription>' -Start (Get-Date).AddDays(-2) -Interval PT1H |
    Where-Object Total | Format-Table Account, Deployment, Metric, TimeStamp, Total
```

- The script lists every Azure AI account in the subscription and splits metrics by
  `ModelDeploymentName`. Speech, Document Intelligence and other kinds publish different metrics and
  are skipped with a warning; read their names with `az monitor metrics list-definitions`.
- Default metrics: `InputTokens` and `OutputTokens` are **text** tokens; `AudioInputTokens` and
  `AudioOutputTokens` are counted separately; together the four match the provider's own
  `response.done` usage total. Text input dominates realtime calls because instructions, tool schemas
  and history are re-sent for every response.
- `cacheReadInputTokens` is often empty for realtime deployments even when the provider reports
  cached input; take cache hits from application-side usage when the estimate depends on them.
- Intervals align to `-Start`. Pass a UTC-midnight start (`[datetime]::UtcNow.Date.AddDays(-7)`) for
  calendar-day buckets, and `PT1H` to line usage up with application logs.
- Metrics cover a deployment, not a user or call. For per-call cost, the application must log or
  persist the provider's usage per call; check how long it keeps that record before relying on it.

## List Prices

```powershell
& "$scripts/Get-AzureRetailPrice.ps1" -CurrencyCode EUR -Region swedencentral -MeterNameContains 'gpt rt aud 0828', 'gpt rt txt 0828'
& "$scripts/Get-AzureRetailPrice.ps1" -Region westeurope -ServiceName 'Storage' -ProductNameContains 'Blob'
```

- Meter names are abbreviated and inconsistent between model generations, for example
  `gpt rt aud 0828 Inp glbl` (`gpt-realtime` 2025-08-28 audio input, Global) beside
  `gpt-realtime-2 Audio inp Gl`. `contains` is case-sensitive; search a short fragment of the model
  version first, then narrow.
- Match the deployment SKU: `glbl`/`Gl` is Global Standard, `DZ`/`DZone` is Data Zone, `regn` is
  regional. Read the SKU with `az cognitiveservices account deployment list`.
- Converted currencies are rounded to four decimals, so a per-1K meter loses precision (EUR
  `0.0287` per 1K becomes 28.70 per million instead of 28.73). Prefer an equivalent per-1M meter from
  the same model family, or the USD price, when the last digits matter. `PricePerMillion` normalizes
  1K and 1M token units.
- The public API also throttles; the script retries with backoff from 10 seconds.

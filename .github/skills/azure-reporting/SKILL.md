---
name: azure-reporting
description: 'Report Azure costs, usage and list prices from the command line: subscription cost by service, resource group or meter (AKS, storage, AI and others), Azure OpenAI and Foundry token usage per deployment from Azure Monitor, retail prices in any currency, and per-call or per-feature cost estimates. Use when asked what something costs or will cost, why a bill changed, or how many tokens a model deployment used.'
compatibility: 'The scripts require PowerShell 7.6 and an authenticated Azure CLI; the retail price script needs neither credentials nor the CLI.'
---

# Azure Reporting

Before running bundled PowerShell scripts, follow the [runtime preflight](../skill-library/references/powershell-runtime.md).

## Overview

Three sources answer different questions. Pick by the question, then combine them:

| Question | Source | Script |
| --- | --- | --- |
| What did we pay, and for what? | Cost Management query API | `Get-AzureCostSummary.ps1` |
| How much did a model deployment process? | Azure Monitor platform metrics | `Get-AzureModelUsage.ps1` |
| What does a unit cost at list price? | Azure Retail Prices API (public) | `Get-AzureRetailPrice.ps1` |

- **Billed cost** is in the billing currency, after negotiated rates and credits, and lags usage by
  8 to 24 hours. A same-day test never shows up there yet.
- **Metrics** arrive within minutes, are kept for 93 days and need no diagnostic setting, but carry
  counts, not money.
- **Retail prices** are list prices only. Multiply metric counts by them for an estimate that is
  current today, then reconcile against billed cost once it lands.

All three are read-only. Script output contains subscription, account and deployment names; treat it
as private and keep it out of public repositories, issues and pull requests.

## Subscription Costs

Use `Get-AzureCostSummary.ps1` for billed or amortized cost. Read the [cost query patterns](references/query-patterns.md#subscription-costs) for dimensions, AKS attribution and throttling; batch questions into fewer queries.

## Model Token Usage

Use `Get-AzureModelUsage.ps1` for deployment-level counts, not money or per-user attribution. Follow the [metric and time-bucket rules](references/query-patterns.md#model-token-usage), keeping text/audio classes and application-reported cache usage distinct.

## List Prices

Use `Get-AzureRetailPrice.ps1` for public list rates. Match model version, region and SKU, and follow the [meter naming and precision rules](references/query-patterns.md#list-prices); converted per-1K prices can lose precision.

## Estimating A Feature's Cost

1. Read the deployment's model, version, region and SKU.
2. Read token metrics per hour around a known test, and the application's own per-call usage if it
   records one.
3. Price each token class (text/audio, input/cached input/output) with the matching retail meter.
4. Scale by expected duration or volume; state assumptions such as cache hit rate, because
   uncached re-sent context can change the result by an order of magnitude.
5. Reconcile with `Get-AzureCostSummary.ps1 -GroupBy ServiceName, Meter` a day later.

Applications that estimate cost themselves should take prices from configuration, copied from this
API, rather than calling it at runtime.

## Testing

`scripts/Invoke-Tests.ps1` runs the Pester suites with every Azure call mocked. The scripts
themselves are read-only, so running them for a requested report needs no further confirmation.

## Maintaining This Skill

- Cost Management `query` API version, dimension names, page `nextLink` shape and throttling limits.
- Azure Monitor metric names for Azure OpenAI and Foundry (`InputTokens`, `AudioInputTokens`,
  `cacheReadInputTokens`), and whether text and audio counts stay separate.
- Retail Prices API meter-naming scheme for new model generations, currency rounding and the
  `type`/`unitOfMeasure` values the price normalization recognizes.
- Azure CLI argument handling on Windows, where `az` is a `.cmd` wrapper that mangles complex
  `--query` expressions and inline JSON; the scripts filter in PowerShell and post bodies from files.

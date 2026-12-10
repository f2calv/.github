---
name: ai-rag
description: 'Design, implement, audit or troubleshoot retrieval-augmented generation (RAG): document ingestion, PDF preparation, reviewed chunks, embedding profiles, vector storage, tenant isolation, durable inference budgets, atomic publication, retrieval evaluation and cited answers. Use for Azure OpenAI, llama.cpp or Ollama embedding pipelines and cloud versus edge comparisons. Language-neutral workflow with optional .NET guidance; infrastructure provisioning and general HTTP resilience belong to their owning skills.'
---

# Retrieval-Augmented Generation

Build a verifiable path from an authorized source to a grounded answer. Embeddings are one stage,
not evidence that retrieval or end-to-end RAG works. Keep model runtime, API protocol, embedding
space and vector store separate.

## Modes And Boundaries

- **Design:** establish ownership, storage, lifecycle and measurable acceptance before implementation.
- **Implement:** deliver one bounded stage without implying later stages are complete.
- **Audit/troubleshoot:** inspect durable state and actual runtime evidence before changing anything.
- **Compare cloud/edge:** use the same approved corpus and evaluation questions, with separate
  embedding spaces and independently authorized inference budgets.

Inspect the existing ADR, ingestion workers, provider adapters and retrieval tests before adding
another pipeline. Use [ADR authoring](../docs-adr/SKILL.md) for the decision record. Deployment,
model downloads, model loading/switching and paid or GPU inference require their own authorization;
an offline fake, metadata response or completed cloud run does not authorize them.

Read [provider contracts](references/providers-and-budgets.md) for runtime terminology,
Azure throttling and local model verification. For C# implementations, also read the optional
[.NET integration reference](references/dotnet.md).

## Workflow

1. **Define retrieval acceptance first.** Apply the
   [retrieval contract](references/ingestion-and-publication.md#1-establish-the-retrieval-contract)
   for source rights, tenant boundaries, immutable embedding profiles and evaluation thresholds.
2. **Choose durable authorities and permissions.** Use the
   [storage and policy procedure](references/ingestion-and-publication.md#2-choose-authorities-not-just-a-vector-database)
   before selecting a vector backend or changing metadata restrictions, retention or access.
3. **Prepare immutable, reviewed inputs.** Follow
   [source preparation and manifest construction](references/ingestion-and-publication.md#3-prepare-and-review-immutable-inputs)
   to bind extraction, chunks and included selections to source/review revisions.
4. **Authorize and execute bounded embedding work.** Apply
   [durable execution](references/ingestion-and-publication.md#4-execute-bounded-durable-embedding-work)
   with the [provider checks](references/providers-and-budgets.md) for native limits, usage and
   receipt validation. Keep uncertain outcomes distinct from safe retries.
5. **Publish only complete eligible generations.** Follow
   [publication and retrieval enforcement](references/ingestion-and-publication.md#5-publish-completely-then-enforce-retrieval)
   for conditional cutover, current permissions, source revocation and citation access.
6. **Verify and report each milestone independently.** Use the
   [acceptance and reporting procedure](references/ingestion-and-publication.md#6-verify-and-report-by-milestone)
   to distinguish preparation, review, embeddings, publication, search and grounded answers.

## Maintaining This Skill

- Provider API routes, metadata guarantees, native token accounting, context and batching behavior.
- Azure quota scopes, SDK retry defaults and embedding deployment/version semantics.
- llama.cpp/Ollama revision, pooling, model-loading and usage-response contracts.
- Vector-index dimension/type limits, filtered ANN recall and generation-publication guarantees.
- Evaluation cases and new RAG-specific lessons; keep generic HTTP, DI and storage rules with
  their existing owners and implementation-specific details in the references.

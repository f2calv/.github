# Pull Request Without an Issue

The [pull-request draft](./pull-request.md) retains every section and checklist statement of the
[central template](../../../pull_request_template.md). It shows a bounded documentation change:
no issue is invented, unrelated branch content is disclosed, and unexecuted checks stay unexecuted.

The example's unchecked validation-sensitive item is intentional. The checklist is not a substitute
for required current-head checks. A local pass, a prior commit's result or a skipped check must not
be described as a passing PR gate.

Generate the final body from the **entire branch diff against its resolved base**, not `origin/main`
by assumption and not just the latest commit. Preserve template section order when describing:

* the main change and any small unrelated change;
* breaking changes, migrations, or their explicit absence;
* commands actually run and checks not run, with reasons;
* pending publication/operational verification and its owner;
* folded Dependabot changes, only if any were actually folded.

The draft's follow-up belongs to the documentation owner after the updated source is published.
It does not authorize a push or merge. For larger deferred implementation work, record a durable
same-visibility issue or declaration-level TODO rather than leaving an ambiguous PR checklist.

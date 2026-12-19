# [Task]: Document how to disable exports

## Draft

### Problem statement

The setup guide shows only the default export behaviour. Operators cannot tell how to opt out.

### Desired outcome

An operator can disable exports without removing the rest of the configuration.

### Scope

Add a minimal example and explain what happens when the setting is omitted.

### Out of scope

Changing the default or the export implementation.

### Acceptance criteria

- [ ] The example explicitly disables export without changing unrelated options.
- [ ] The guide distinguishes an omitted value from an explicit `false`.

### Verification

Compare the example and default with the configuration schema and existing behaviour.

### Dependencies

Confirm the supported option name before publishing.

### Context and references

Synthetic example for a project that supports `export.enabled`.

### Submission checks

- [ ] I searched existing issues and did not find a duplicate.
- [ ] I removed credentials, personal data and private-system details.

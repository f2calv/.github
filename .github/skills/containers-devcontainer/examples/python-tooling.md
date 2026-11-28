# Python Tooling Dev Container

Start with an official Python image for scripts and tooling. Match the Python
minor version to the project's manifest, lock file and CI; the image below
is a Python 3.12 example, not a fleet-wide pin.

```jsonc
{
  "name": "Python tooling",
  "image": "mcr.microsoft.com/devcontainers/python:3-3.12-bookworm",
  "remoteUser": "vscode",
  "customizations": {
    "vscode": {
      "extensions": ["ms-python.python"]
    }
  },
  "remoteEnv": {
    "PATH": "${containerEnv:PATH}:${containerEnv:HOME}/.local/bin"
  }
}
```

Mirror the Python extension in `.vscode/extensions.json`. Use the image's
interpreter; do not install Python through another Feature. Keep Python
dependencies and their lock in the project. If provisioning dependencies during
content setup, install the locked set into the image interpreter or its user
site from a thin, idempotent script. For a uv project, one option is to export
the lock with `uv export --locked --no-dev --no-emit-project` and install the exported
requirements with `python -m pip install --user --require-hashes -r <export>`,
selecting only the dependency groups and extras needed. Do not create a
virtual environment in the lifecycle hook.

## Add Native Libraries Only When Needed

For example, a project that renders PDFs using WeasyPrint needs native text
layout libraries and fonts. Replace `image` with `"build": {"dockerfile": "Dockerfile"}`
and put this Dockerfile beside `devcontainer.json`:

```dockerfile
FROM mcr.microsoft.com/devcontainers/python:3-3.12-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        fonts-dejavu-core \
        libharfbuzz-subset0 \
        libpango-1.0-0 \
        libpangoft2-1.0-0 \
    && rm -rf /var/lib/apt/lists/*
```

Keep system packages in the image build and Python packages in the project's
dependency setup. Do not add these native packages to a general-purpose
Python container or one that only extracts or previews PDFs with PyMuPDF.

## Validate

Parse the JSONC and confirm the image and extension choices. With build
approval, rebuild the container and verify the selected Python, dependency
imports and, for the rendering variant, a small PDF render. Keep tests,
credentials and Git hook installation out of lifecycle hooks.

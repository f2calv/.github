"""Configure diagnostics for the document conversion commands."""

from __future__ import annotations

import logging
import os


def configure_logging() -> bool:
    """Configure stderr logging; report an invalid level before processing inputs."""
    level = os.environ.get("LOG_LEVEL", "INFO").upper()
    levels = logging.getLevelNamesMapping()
    logging.basicConfig(level=levels.get(level, logging.INFO), format="%(levelname)s: %(message)s")
    if level not in levels:
        logging.getLogger(__name__).error("Unknown LOG_LEVEL; use a standard Python logging level")
        return False
    return True

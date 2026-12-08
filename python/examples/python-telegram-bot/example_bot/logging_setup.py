import logging
from typing import override


class ColorFormatter(logging.Formatter):
    COLORS: dict[int, str] = {
        logging.DEBUG: "\033[90m",
        logging.WARNING: "\033[33m",
        logging.ERROR: "\033[31m",
        logging.CRITICAL: "\033[31;1m",
    }
    RESET: str = "\033[0m"

    @override
    def format(self, record: logging.LogRecord) -> str:
        msg = super().format(record)
        colour = self.COLORS.get(record.levelno, "")
        return f"{colour}{msg}{self.RESET}" if colour else msg


def setup_logging() -> None:
    handler = logging.StreamHandler()
    handler.setFormatter(
        ColorFormatter(
            "%(asctime)s %(levelname)s:%(name)s %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S",
        )
    )

    # All loggers (inheriting from root) shall log at INFO...
    logging.basicConfig(handlers=[handler], level=logging.INFO)
    # ...except for our own package at DEBUG
    logging.getLogger("heyzec_bot").setLevel(logging.DEBUG)
    # httpx logs every Telegram request at INFO, which drowns out everything else
    logging.getLogger("httpx").setLevel(logging.WARNING)

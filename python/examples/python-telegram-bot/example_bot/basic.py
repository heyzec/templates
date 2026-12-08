import re
from collections.abc import Awaitable, Callable

from telegram import (
    MessageOriginChannel,
    MessageOriginChat,
    MessageOriginUser,
    Update,
)
from telegram.constants import ParseMode
from telegram.ext import CommandHandler, MessageHandler, filters

from .bot_types import BotApplication, BotContext
from .color import color_command


def synopsis(handler: Callable[..., Awaitable[object]]) -> str:
    """Helper to extract docstring from handler."""
    return (handler.__doc__ or "").splitlines()[0]


UWU_RULES = {"r": "w", "l": "w", "R": "W", "L": "W", "e": "ew", "o": "owo", "O": "OwO"}
_UWU_PATTERN = re.compile("|".join(map(re.escape, UWU_RULES)))


def uwuify(s: str) -> str:
    return _UWU_PATTERN.sub(lambda m: UWU_RULES[m.group()], s)


async def start(update: Update, context: BotContext):
    """By Telegram convention, users must send this command first."""
    await update.message.reply_text(f"Hello, {update.message.from_user.first_name}!")


async def help_command(update: Update, _context: BotContext):
    """Show the help message."""

    text = f"""
Basic commands:
- /help: {synopsis(help_command)}
- /color: {synopsis(color_command)}
- /long: {synopsis(long)}
- /boom: {synopsis(boom)}
    """.strip()
    await update.message.reply_text(text)


async def msg(update: Update, context: BotContext):
    """Respond to a message."""
    message = update.effective_message

    # Show IDs for ease of testing if forwarded
    if origin := message.forward_origin:
        info = {"from_user.id": message.from_user.id, "chat.id": message.chat.id}
        if isinstance(origin, MessageOriginUser):
            info["forward_origin.sender_user.id"] = origin.sender_user.id
        elif isinstance(origin, MessageOriginChat):
            info["forward_origin.sender_chat.id"] = origin.sender_chat.id
        elif isinstance(origin, MessageOriginChannel):
            info["forward_origin.chat.id"] = origin.chat.id
        width = max(len(k) for k in info) + 1
        text = "\n".join(f"`{k + ':':<{width}} {v}`" for k, v in info.items())
        await message.reply_text(text, parse_mode=ParseMode.MARKDOWN_V2)
        return

    # Echo but uwuify-ied
    assert message.text
    await message.reply_text(uwuify(message.text))


async def boom(update: Update, context: BotContext):
    """Test general error handling"""
    raise Exception("boom")


async def long(update: Update, context: BotContext):
    """Test long message error handling."""
    TELE_MAX_CHAR = 4096
    long_msg = "a" * (TELE_MAX_CHAR + 1)
    await update.message.reply_text(long_msg)


def register(app: BotApplication) -> None:
    app.add_handler(CommandHandler("start", start))
    app.add_handler(CommandHandler("help", help_command))
    app.add_handler(CommandHandler("boom", boom))
    app.add_handler(CommandHandler("long", long))
    # Catch-all text handler: must be registered after other features
    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, msg))

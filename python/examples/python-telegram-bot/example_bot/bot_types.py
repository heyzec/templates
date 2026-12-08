from typing import TYPE_CHECKING, Any, TypeAlias, TypedDict

from telegram.ext import (
    Application,
    CallbackContext,
    ContextTypes,
    ExtBot,
    JobQueue,
)

# TypeDict's total=False allows for absent keys


class UserData(TypedDict, total=False):
    """Per-user data stored in context.user_data."""

    name: str


class ChatData(TypedDict, total=False):
    """Per-chat data stored in context.chat_data."""


class BotData(TypedDict, total=False):
    """Bot-wide data stored in context.bot_data."""


# For some reason, PTB calls isinstance() on context.bot_data's type when
# loading persistence. Hence, we need to pass a plain dict to PTB at runtime
if TYPE_CHECKING:
    BotDataRuntime = BotData
else:
    BotDataRuntime = dict


# Context passed to every handler callback
BotContext: TypeAlias = CallbackContext[ExtBot[Any], UserData, ChatData, BotData]

# The Application type returned by ApplicationBuilder().build()
BotApplication: TypeAlias = Application[
    ExtBot[Any],
    BotContext,
    UserData,
    ChatData,
    BotData,
    JobQueue[ContextTypes.DEFAULT_TYPE],
]

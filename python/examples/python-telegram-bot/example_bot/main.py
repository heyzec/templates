import html
import logging
import os
import traceback

import dotenv  # python-dotenv
import jurigged  # pyright: ignore[reportMissingTypeStubs]
from telegram import Update
from telegram.constants import ParseMode
from telegram.error import BadRequest
from telegram.ext import (
    ApplicationBuilder,
    ContextTypes,
    PicklePersistence,
)

from . import basic, color
from .bot_types import BotApplication, BotContext, BotDataRuntime, ChatData, UserData
from .logging_setup import setup_logging

# Be careful of ordering for catch-all handlers
FEATURES = [color.register, basic.register]

logger = logging.getLogger("example_bot")  # to avoid __main__


async def handle_error(update: object, context: BotContext):
    """Log the error and send its traceback to the admin."""
    tb = "".join(traceback.format_exception(context.error))
    logger.error("Exception while handling an update", exc_info=context.error)

    admin_chat_id = os.environ.get("ADMIN_CHAT_ID")
    if admin_chat_id:
        message = (
            "An exception was raised while handling an update:\n"
            f"<pre>{html.escape(tb[-3500:])}</pre>"
        )
        await context.bot.send_message(
            admin_chat_id,
            message,
            parse_mode=ParseMode.HTML,
        )

    if not isinstance(update, Update) or not update.effective_message:
        return

    user_facing_reason = str(context.error)
    if isinstance(e := context.error, BadRequest) and str(e) in (
        "Message is too long",
        "Message_too_long",
    ):
        user_facing_reason = "message is too long to send"

    await update.effective_message.reply_text(
        f"Oops, an unexpected error occurred: {user_facing_reason}.\nThe admins have been notified."
    )


def register_handlers(app: BotApplication) -> None:
    for register in FEATURES:
        register(app)
    app.add_error_handler(handle_error)


def main():
    setup_logging()
    dotenv.load_dotenv()
    TELE_API_TOKEN = os.environ.get("TELE_API_TOKEN")
    assert TELE_API_TOKEN is not None

    def on_reload(path: str, _cf: object):
        logger.info("Reloaded %s, re-registering handlers", path)
        for handler_group in list(app.handlers.values()):
            for handler in list(handler_group):
                app.remove_handler(handler)
        for handler in list(app.error_handlers.keys()):
            app.remove_error_handler(handler)
        register_handlers(app)

    # jurigged is not well typed
    # Watch this package's files, wherever the bot is launched from
    watcher = jurigged.watch(os.path.join(os.path.dirname(__file__), "*.py"))  # pyright: ignore[reportUnknownMemberType]
    watcher.prerun.register(on_reload)  # pyright: ignore[reportUnknownMemberType]

    persistence = PicklePersistence(filepath="persistence.pickle")
    context_types = ContextTypes(
        user_data=UserData, chat_data=ChatData, bot_data=BotDataRuntime
    )
    app = (
        ApplicationBuilder()
        .token(TELE_API_TOKEN)
        .persistence(persistence)
        .context_types(context_types)
        .build()
    )
    register_handlers(app)
    app.run_polling()


if __name__ == "__main__":
    main()

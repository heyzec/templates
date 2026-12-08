from telegram import Update
from telegram.ext import (
    CommandHandler,
    ConversationHandler,
    MessageHandler,
    filters,
)

from .bot_types import BotApplication, BotContext

AWAITING_NAME, AWAITING_COLOR = range(2)


async def color_command(update: Update, context: BotContext):
    """Tell me your favourite color."""
    await update.message.reply_text("What's your name?")
    return AWAITING_NAME


async def receive_name(update: Update, context: BotContext):
    assert context.user_data is not None
    assert update.message.text is not None
    context.user_data["name"] = update.message.text
    await update.message.reply_text("What's your favourite colour?")
    return AWAITING_COLOR


async def receive_color(update: Update, context: BotContext):
    assert context.user_data is not None
    name = context.user_data.pop("name")
    await update.message.reply_text(f"{name}, {update.message.text} is a nice colour!")
    return ConversationHandler.END


async def cancel_color(update: Update, context: BotContext):
    assert context.user_data is not None
    context.user_data.pop("name", None)
    await update.message.reply_text("Cancelled.")
    return ConversationHandler.END


color_conversation = ConversationHandler(
    entry_points=[CommandHandler("color", color_command)],
    states={
        AWAITING_NAME: [MessageHandler(filters.TEXT & ~filters.COMMAND, receive_name)],
        AWAITING_COLOR: [
            MessageHandler(filters.TEXT & ~filters.COMMAND, receive_color)
        ],
    },
    fallbacks=[CommandHandler("cancel", cancel_color)],
)


def register(app: BotApplication) -> None:
    app.add_handler(color_conversation)

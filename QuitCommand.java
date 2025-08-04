/*
 * Copyright (c) 2024, KASTEL. All rights reserved.
 */

package codefight.command;

import codefight.model.CodeFight;
import codefight.model.game.Phase;

/**
 * This command quits a {@link CommandHandler command handler}.
 *
 * @author Programmieren-Team
 */
final class QuitCommand implements Command {

    private static final String HELP_MESSAGE = "Terminates the program";
    private final CommandHandler commandHandler;

    /**
     * Constructs a new QuitCommand.
     *
     * @param commandHandler the command handler to be quit.
     */
    QuitCommand(CommandHandler commandHandler) {
        this.commandHandler = commandHandler;
    }

    @Override
    public CommandResult execute(CodeFight codeFight, String[] commandArguments) {
        commandHandler.quit();
        return new CommandResult(CommandResultType.SUCCESS, null);
    }

    @Override
    public String getHelpMessage() {
        return HELP_MESSAGE;
    }

    @Override
    public Phase getPhase() {
        return Phase.UNIVERSAL;
    }

    @Override
    public int requiredArguments() {
        return 0;
    }
}

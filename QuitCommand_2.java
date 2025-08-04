/*
 * Copyright (c) 2024, KASTEL. All rights reserved.
 */

package command;

import model.SussySorter;

/**
 * This command quits a {@link CommandHandler command handler}.
 *
 * @author Programmieren-Team
 */
final class QuitCommand implements Command {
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
    public CommandResult execute(SussySorter codeFight, String[] commandArguments) {
        this.commandHandler.quit();
        return new CommandResult(CommandResultType.SUCCESS, null);
    }
    
}

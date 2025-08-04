package codefight.command;

import codefight.model.CodeFight;
import codefight.model.game.Phase;

/**
 * Represents the "remove-ai" command.
 *
 * @author ugmom
 */
final class RemoveAiCommand implements Command {

    private static final String NOTHING_FOUND = "'%s' was not found";

    private static final String HELP_MESSAGE = "Removes an AI";

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {
        String playerName = commandArguments[0];

        if (!model.removePlayer(playerName)) {
            return new CommandResult(CommandResultType.FAILURE, NOTHING_FOUND.formatted(playerName));
        }

        return new CommandResult(CommandResultType.SUCCESS, playerName);
    }

    @Override
    public String getHelpMessage() {
        return HELP_MESSAGE;
    }

    @Override
    public Phase getPhase() {
        return Phase.INIT_PHASE;
    }

    @Override
    public int requiredArguments() {
        return 1;
    }
}

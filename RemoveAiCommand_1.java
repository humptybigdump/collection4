package codefight.command;

import codefight.model.game.CodeFight;
import codefight.model.game.Phase;

/**
 * Represents the "remove-ai" command.
 *
 * @author ugmom
 */
final class RemoveAiCommand implements Command {

    private static final int REQUIRED_ARGS_LENGTH = 1;

    private static final String NOTHING_FOUND = "'%s' was not found";
    private static final String ERROR_ARGS = "wrong number of arguments (expected: %d)";
    private static final String ERROR_ILLEGAL_STATE = "this command can only executed in the %s";

    private static final String HELP_MESSAGE = "Removes an AI";
    private final Phase phase = Phase.INIT_PHASE;

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (phase != model.getPhase()) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ILLEGAL_STATE.formatted(phase.name()));
        } else if (commandArguments.length != REQUIRED_ARGS_LENGTH) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS.formatted(REQUIRED_ARGS_LENGTH));
        }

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
        return this.phase;
    }
}

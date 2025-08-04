package codefight.command;

import codefight.model.game.Phase;
import codefight.model.player.Player;
import codefight.model.memory.MemoryCommand;
import codefight.model.ai.State;
import codefight.model.game.CodeFight;

import java.util.StringJoiner;

/**
 * Represents the "show-ai" command.
 *
 * @author ugmom
 */
final class ShowAiCommand implements Command {
    private static final int REQUIRED_ARGS_LENGTH = 1;

    private static final String COMMAND_FORMAT = "%s|%d|%d";
    private static final String AI_FORMAT = "%s (%s@%d)";
    private static final String NEXT_COMMAND_FORMAT = "Next Command: %s @%d";

    private static final String ERROR_ARGS = "wrong number of arguments (required: %d)";
    private static final String ERROR_DEFAULT = "Received an unexpected value";
    private static final String ERROR_ILLEGAL_STATE = "this command can only executed in the %s";
    private static final String PLAYER_NOT_FOUND = "player '%s' was not found";

    private static final String HELP_MESSAGE = "Shows the position, state and next command of an AI";
    private final Phase phase = Phase.GAME_PHASE;

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (phase != model.getPhase()) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ILLEGAL_STATE.formatted(phase.name()));
        } else if (commandArguments.length != REQUIRED_ARGS_LENGTH) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS.formatted(REQUIRED_ARGS_LENGTH));
        }

        String playerName = commandArguments[0];
        Player player = model.findParticipant(playerName);
        MemoryCommand[] commandMemory = model.getMemory().getCommandMemory();

        if (player == null) {
            return new CommandResult(CommandResultType.FAILURE, PLAYER_NOT_FOUND.formatted(playerName));
        }

        if (player.getState() == State.STOPPED) {
            return new CommandResult(CommandResultType.SUCCESS,
                    AI_FORMAT.formatted(player.getName(), player.getState().name(), player.getExecutionCounter()));
        } else if (player.getState() == State.RUNNING) {
            return new CommandResult(CommandResultType.SUCCESS, runningPlayerFormat(player, commandMemory));
        }

        return new CommandResult(CommandResultType.FAILURE, ERROR_DEFAULT);
    }

    private String runningPlayerFormat(Player player, MemoryCommand[] commandMemory) {
        StringJoiner joiner = new StringJoiner(System.lineSeparator());
        joiner.add(AI_FORMAT.formatted(player.toString(), player.getState().name(), player.getExecutionCounter()));

        MemoryCommand command = commandMemory[player.getPosition()];
        String nextCommand = COMMAND_FORMAT.formatted(command.getAiCommand().name(), command.getValueA(), command.getValueB());

        joiner.add(String.format(NEXT_COMMAND_FORMAT, nextCommand, player.getPosition()));
        return joiner.toString();
    }

    @Override
    public String getHelpMessage() {
        return HELP_MESSAGE;
    }

    @Override
    public Phase getPhase() {
        return phase;
    }
}

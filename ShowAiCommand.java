package codefight.command;

import codefight.model.game.Phase;
import codefight.model.player.Player;
import codefight.model.memory.MemoryCommand;
import codefight.model.CodeFight;

import java.util.StringJoiner;

/**
 * Represents the "show-ai" command.
 *
 * @author ugmom
 */
final class ShowAiCommand implements Command {
    private static final String COMMAND_FORMAT = "%s|%d|%d";
    private static final String AI_FORMAT = "%s (%s@%d)";
    private static final String NEXT_COMMAND_FORMAT = "Next Command: %s @%d";
    private static final String ALIVE_AI = "RUNNING";
    private static final String DEAD_AI = "STOPPED";
    private static final String PLAYER_NOT_FOUND = "player '%s' was not found";

    private static final String HELP_MESSAGE = "Shows the position, state and next command of an AI";

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        String playerName = commandArguments[0];
        Player player = model.providePlayer((handler) -> handler.findParticipant(playerName));


        if (player == null) {
            return new CommandResult(CommandResultType.FAILURE, PLAYER_NOT_FOUND.formatted(playerName));
        }

        return (player.hasStopped())
                ? new CommandResult(CommandResultType.SUCCESS,
                AI_FORMAT.formatted(player.getName(), DEAD_AI, player.getExecutionCounter()))
                : new CommandResult(CommandResultType.SUCCESS,
                runningPlayerFormat(player, model.getCommand(player.getPosition()).getMemoryCommand()));
    }

    private String runningPlayerFormat(Player player, MemoryCommand command) {
        StringJoiner joiner = new StringJoiner(System.lineSeparator());

        joiner.add(AI_FORMAT.formatted(player.toString(), ALIVE_AI, player.getExecutionCounter()));
        String nextCommand = COMMAND_FORMAT.formatted(command.getAiCommand().name(), command.getValueA(), command.getValueB());

        return joiner.add(String.format(NEXT_COMMAND_FORMAT, nextCommand, player.getPosition())).toString();
    }

    @Override
    public String getHelpMessage() {
        return HELP_MESSAGE;
    }

    @Override
    public Phase getPhase() {
        return Phase.GAME_PHASE;
    }

    @Override
    public int requiredArguments() {
        return 1;
    }
}

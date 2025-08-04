package codefight.command;

import codefight.command.util.Entry;
import codefight.command.util.Table;
import codefight.model.game.Phase;
import codefight.model.CodeFight;

import java.util.StringJoiner;

/**
 * Represents the "show-memory" command.
 *
 * @author ugmom
 */
final class ShowMemoryCommand implements Command {

    private static final int MAX_COMMAND_DISPLAY_COUNT = 10;

    private static final String ERROR_OUT_OF_RANGE = "'%d' is out of bounds";
    private static final String ERROR_INVALID_ARGS = "memory position must be numerical, but it was '%s'";
    private static final String ERROR_ARGS = "wrong amount of arguments (expected: 0 or 1)";
    private static final String HELP_MESSAGE = "Displays the entire or a part of the memory";

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (commandArguments.length > 1) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS);
        }
        StringJoiner output = new StringJoiner(System.lineSeparator());
        int range;
        if (commandArguments.length == 1) {
            // Check if the range is valid
            try {
                range = Integer.parseInt(commandArguments[0]);
            } catch (NumberFormatException e) {
                return new CommandResult(CommandResultType.FAILURE, ERROR_INVALID_ARGS.formatted(commandArguments[0]));
            }

            //Check if it is out of bounds
            if (range >= model.getMemoryLength() || range < 0) {
                return new CommandResult(CommandResultType.FAILURE, ERROR_OUT_OF_RANGE.formatted(range));
            }

            // Add the boundary symbols
            output.add(model.boundedMemoryRepresentation(range, true));

            // Add the commands on the memory
            output.add(getNextCommands(model, range));
        } else {
            output.add(model.memoryRepresentation(true));
        }
        return new CommandResult(CommandResultType.SUCCESS, output.toString());
    }

    private String getNextCommands(CodeFight model, int range) {

        Table table = new Table();
        int memoryDisplayCount = Math.min(MAX_COMMAND_DISPLAY_COUNT, model.getMemoryLength());
        for (int i = range; i < range + memoryDisplayCount; i++) {
            if (i >= model.getMemoryLength()) {
                int iterator = i % model.getMemoryLength();
                table.addEntry(new Entry(iterator, model.getCommand(iterator)));
            } else {
                table.addEntry(new Entry(i, model.getCommand(i)));
            }
        }
        return table.toString();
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
        return -1;
    }
}

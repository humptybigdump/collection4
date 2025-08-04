package codefight.command;

import codefight.model.game.Phase;
import codefight.model.player.Player;
import codefight.model.ai.AiCommand;
import codefight.model.memory.MemoryCommand;
import codefight.model.game.CodeFight;

import java.util.ArrayList;
import java.util.List;
import java.util.StringJoiner;

/**
 * Represents the "show-memory" command.
 *
 * @author ugmom
 */
final class ShowMemoryCommand implements Command {

    private static final int MAX_COMMAND_DISPLAY_COUNT = 10;
    private static final int BOUNDARY_SYMBOL_INDEX = 1;
    private static final int NEXT_PLAYER_SYMBOL_INDEX = 2;
    private static final int OTHER_PLAYER_SYMBOL_INDEX = 3;
    private static final int COLUMN_PLAYER_SYMBOL = 0;
    private static final int COLUMN_MEMORY_NUMBER = 1;
    private static final int LAST_COLUMN = 4;


    private static final String WHITESPACE = " ";
    private static final String PREFIX_DIVIDER = ": ";
    private static final String DIVIDER = " | ";

    private static final String ERROR_OUT_OF_RANGE = "invalid argument (%s)";
    private static final String ERROR_INVALID_ARGS = "invalid argument ('%s')";
    private static final String ERROR_ARGS = "wrong amount of arguments (expected: 0 or 1)";
    private static final String HELP_MESSAGE = "Displays the entire or a part of the memory";
    private static final String ERROR_ILLEGAL_STATE = "this command can only executed in the %s";
    private final Phase phase = Phase.GAME_PHASE;

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (phase != model.getPhase()) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ILLEGAL_STATE.formatted(phase.name()));
        } else if (commandArguments.length > 1) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS);
        }


        List<Player> participants = model.getParticipants();
        String[] memory = model.getMemory().getDeepMemory();
        String[] symbols = model.getMemory().getMemorySymbols();
        MemoryCommand[] commandMemory = model.getMemory().getCommandMemory();
        int range;

        StringJoiner output = new StringJoiner(System.lineSeparator());

        applySymbols(model, memory);
        String mem = printMemory(model, memory, symbols, participants);

        if (commandArguments.length == 1) {
            try {
                range = Integer.parseInt(commandArguments[0]);
            } catch (NumberFormatException e) {
                return new CommandResult(CommandResultType.FAILURE, ERROR_INVALID_ARGS.formatted(commandArguments[0]));
            }

            if (range >= memory.length || range < 0) {
                return new CommandResult(CommandResultType.FAILURE, ERROR_OUT_OF_RANGE.formatted(range));
            }
            String memBoundary = addBoundary(model, model.getMemory().getDeepMemory(), range, symbols);

            output.add(memBoundary);
            String nextCommands = getNextCommands(memory, commandMemory, range);
            output.add(nextCommands);

        } else {
            output.add(mem);
        }
        return new CommandResult(CommandResultType.SUCCESS, output.toString());
    }

    private String addBoundary(CodeFight model, String[] memory, int range, String[] symbols) {

        int memoryDisplayCount = Math.min(MAX_COMMAND_DISPLAY_COUNT, memory.length);

        StringBuilder memBoundary = new StringBuilder();
        List<Player> participants = new ArrayList<>(model.getParticipants());
        Player currentPlayer = model.getCurrentPlayer();

        applyNextPlayerOnMemory(currentPlayer, participants, memory, symbols);

        for (int i = 0; i < memory.length; i++) {
            if (range + memoryDisplayCount <= memory.length) {
                if (i == range) {
                    memBoundary.append(symbols[BOUNDARY_SYMBOL_INDEX]);
                    memBoundary.append(memory[i]);
                } else if (i == range + memoryDisplayCount - 1) {
                    memBoundary.append(memory[i]);
                    memBoundary.append(symbols[BOUNDARY_SYMBOL_INDEX]);
                } else {
                    memBoundary.append(memory[i]);
                }
            } else if (range + memoryDisplayCount > memory.length) {
                if (i == range) {
                    memBoundary.append(symbols[BOUNDARY_SYMBOL_INDEX]);
                    memBoundary.append(memory[i]);
                } else if ((range + memoryDisplayCount - 1) % memory.length == i) {
                    memBoundary.append(memory[i]);
                    memBoundary.append(symbols[BOUNDARY_SYMBOL_INDEX]);
                } else {
                    memBoundary.append(memory[i]);
                }
            }
        }
        return memBoundary.toString();
    }

    private String printMemory(CodeFight model, String[] memory, String[] symbols, List<Player> participants) {
        StringBuilder builder = new StringBuilder();
        Player currentPlayer = model.getCurrentPlayer();

        applyNextPlayerOnMemory(currentPlayer, participants, memory, symbols);

        for (String s : memory) {
            builder.append(s);
        }

        return builder.toString();
    }

    private String getNextCommands(String[] memory, MemoryCommand[] commandMemory, int range) {

        int memoryDisplayCount = Math.min(MAX_COMMAND_DISPLAY_COUNT, memory.length);
        StringJoiner joiner = new StringJoiner(System.lineSeparator());
        List<MemoryCommand> subMemory = new ArrayList<>();
        int maxSymbolLength = 0;
        int maxIdLength = 0;
        int maxNameLength = 0;
        int maxValueALength = 0;
        int maxValueBLength = 0;

        //Adds the commands which should be displayed, whilst calculating the necessary amount of padding.
        for (int i = range; i < range + memoryDisplayCount; i++) {
            if (i >= memory.length) {
                int iterator = i % memory.length;
                subMemory.add(commandMemory[iterator]);
                maxSymbolLength = Math.max(maxSymbolLength, memory[iterator].codePointCount(0, memory[iterator].length()));
                maxIdLength = Math.max(maxIdLength, String.valueOf(iterator).length());
            } else {
                maxSymbolLength = Math.max(maxSymbolLength, memory[i].codePointCount(0, memory[i].length()));
                maxIdLength = Math.max(maxIdLength, String.valueOf(i).length());
                subMemory.add(commandMemory[i]);
            }
        }
        for (MemoryCommand command : subMemory) {
            maxNameLength = Math.max(maxNameLength, command.getAiCommand().name().length());
            maxValueALength = Math.max(maxValueALength, String.valueOf(command.getValueA()).length());
            maxValueBLength = Math.max(maxValueBLength, String.valueOf(command.getValueB()).length());
        }
        for (int i = range; i < range + memoryDisplayCount; i++) {
            //First if-clause handles the wrapping
            //Printable & maxValues content (in this order): symbol, memory number, command name, valueA, valueB
            if (i >= memory.length) {
                int iterator = i % memory.length;
                MemoryCommand command = commandMemory[iterator];

                String[] printable = new String[]{
                        memory[iterator],
                        String.valueOf(iterator),
                        command.getAiCommand().name(),
                        String.valueOf(command.getValueA()),
                        String.valueOf(command.getValueB())};

                int[] maxValues = new int[]{maxSymbolLength, maxIdLength, maxNameLength, maxValueALength, maxValueBLength};
                joiner.add(buildNextCommands(printable, maxValues));
            } else {
                MemoryCommand command = commandMemory[i];
                String[] printable = new String[]{
                        memory[i],
                        String.valueOf(i),
                        command.getAiCommand().name(),
                        String.valueOf(command.getValueA()),
                        String.valueOf(command.getValueB())};
                int[] maxValues = new int[]{maxSymbolLength, maxIdLength, maxNameLength, maxValueALength, maxValueBLength};
                joiner.add(buildNextCommands(printable, maxValues));
            }
        }
        return joiner.toString();
    }

    private String buildNextCommands(String[] printable, int[] maxValues) {

        StringBuilder builder = new StringBuilder();

        for (int i = 0; i < printable.length; i++) {
            builder.append(WHITESPACE.repeat(maxValues[i] - printable[i].codePointCount(0, printable[i].length())));
            builder.append(printable[i]);

            switch (i) {
                case COLUMN_PLAYER_SYMBOL -> builder.append(WHITESPACE);
                case COLUMN_MEMORY_NUMBER -> builder.append(PREFIX_DIVIDER);
                case LAST_COLUMN -> {
                    return builder.toString();
                }
                default -> builder.append(DIVIDER);
            }
        }

        return builder.toString();
    }

    private void applyNextPlayerOnMemory(Player currentPlayer, List<Player> participants, String[] memory, String[] symbols) {

        for (Player participant : participants) {
            if (!participant.hasStopped()) {
                memory[participant.getPosition()] = symbols[OTHER_PLAYER_SYMBOL_INDEX];
            }
        }
        if (!currentPlayer.hasStopped()) {
            memory[currentPlayer.getPosition()] = symbols[NEXT_PLAYER_SYMBOL_INDEX];
        }
    }

    private void applySymbols(CodeFight model, String[] memory) {
        MemoryCommand[] commandMemory = model.getMemory().getCommandMemory();
        List<Player> participants = model.getParticipants();

        for (Player participant : participants) {
            for (int i = 0; i < memory.length; i++) {
                if (commandMemory[i].lastModifiedByWhom().equals(participant) && isBomb(commandMemory[i])) {
                    memory[i] = participant.getBomb();
                } else if (commandMemory[i].lastModifiedByWhom().equals(participant)) {
                    memory[i] = participant.getSymbol();
                }
            }
        }
        model.getMemory().setMemory(memory);
    }

    private boolean isBomb(MemoryCommand command) {
        if (command.getAiCommand() == AiCommand.STOP && command.wasModified()) {
            return true;
        } else if (command.getAiCommand() == AiCommand.JMP && command.getValueA() == 0 && command.wasModified()) {
            return true;
        } else {
            return command.getAiCommand() == AiCommand.JMZ && command.getValueA() == 0 && command.getValueB() == 0 && command.wasModified();
        }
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

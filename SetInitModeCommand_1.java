package codefight.command;

import codefight.model.game.CodeFight;
import codefight.model.game.Phase;
import codefight.model.ai.AiCommand;
import codefight.model.memory.MemoryCommand;

/**
 * Represents the "set-init-mode" command.
 *
 * @author ugmom
 */
final class SetInitModeCommand implements Command {

    private static final int MAX_RANGE = 1337;
    private static final int MIN_RANGE = -1337;
    private static final int REQUIRED_ARGS_RANDOM = 2;

    private static final String RANDOM_TO_STOP = "Changed init mode from %s %d to %s";
    private static final String STOP_TO_RANDOM = "Changed init mode from %s to %s %d";
    private static final String RANDOM_TO_RANDOM = "Changed init mode from %s %d to %s %d";

    private static final String ERROR_ARGS = "wrong number of arguments!";
    private static final String ERROR_STOP_NO_ARGS = "INIT_MODE_STOP does not accept any arguments";
    private static final String ERROR_DEFAULT = "received an unexpected value (%s)";
    private static final String ERROR_INVALID_SEED = "the seed '%s' is not valid";
    private static final String ERROR_ILLEGAL_STATE = "This command can only executed in the %s";
    private static final String ERROR_OUT_OF_RANGE = "the seed '%d' does not match the allowed range";

    private static final String HELP_MESSAGE = "Sets the initialization mode [STOP|RANDOM]";
    private final Phase phase = Phase.INIT_PHASE;

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (phase != model.getPhase()) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ILLEGAL_STATE.formatted(phase.name()));
        } else if (commandArguments.length == 0) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS);
        }

        if (Phase.findPhaseByName(commandArguments[0]) == Phase.INIT_MODE_STOP) {
            return stopRandomToStop(model, commandArguments);

        }

        if (Phase.findPhaseByName(commandArguments[0]) == Phase.INIT_MODE_RANDOM) {
            return stopRandomToRandom(model, commandArguments);
        }

        return new CommandResult(CommandResultType.FAILURE, ERROR_DEFAULT.formatted(commandArguments[0]));
    }

    private CommandResult stopRandomToStop(CodeFight model, String[] commandArguments) {
        Phase currentGameMode = model.getGameMode();

        if (commandArguments.length >= REQUIRED_ARGS_RANDOM) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_STOP_NO_ARGS);
        } else if (currentGameMode == Phase.INIT_MODE_STOP) {
            return new CommandResult(CommandResultType.SUCCESS, null);
        }

        int currentSeed = Phase.INIT_MODE_RANDOM.getSeed();
        model.setGameMode(Phase.INIT_MODE_STOP);
        MemoryCommand[] commandMemory = model.getMemory().getCommandMemory();

        for (int i = 0; i < commandMemory.length; i++) {
            commandMemory[i] = new MemoryCommand();
        }

        model.getMemory().setCommandMemory(commandMemory);
        return new CommandResult(CommandResultType.SUCCESS,
                RANDOM_TO_STOP.formatted(currentGameMode.getName(), currentSeed, Phase.INIT_MODE_STOP.getName()));
    }

    private CommandResult stopRandomToRandom(CodeFight model, String[] commandArguments) {
        if (commandArguments.length != REQUIRED_ARGS_RANDOM) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS);
        }

        int newSeed;
        int oldSeed = 0;
        Phase currentGameMode = model.getGameMode();

        try {
            newSeed = Integer.parseInt(commandArguments[1]);
        } catch (NumberFormatException e) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_INVALID_SEED.formatted(commandArguments[1]));
        }

        if (newSeed < MIN_RANGE || newSeed > MAX_RANGE) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_OUT_OF_RANGE.formatted(newSeed));
        } else if (currentGameMode == Phase.INIT_MODE_RANDOM) {
            oldSeed = Phase.INIT_MODE_RANDOM.getSeed();
        }

        if (currentGameMode == Phase.INIT_MODE_STOP) {
            model.setGameMode(Phase.INIT_MODE_RANDOM);
            Phase.INIT_MODE_RANDOM.setSeed(newSeed);
            AiCommand.applySeed(model, newSeed);
            return new CommandResult(CommandResultType.SUCCESS,
                    STOP_TO_RANDOM.formatted(currentGameMode.getName(), Phase.INIT_MODE_RANDOM.getName(), newSeed));
        } else if (currentGameMode == Phase.INIT_MODE_RANDOM) {
            if (newSeed == oldSeed) {
                return new CommandResult(CommandResultType.SUCCESS, null);
            }
            Phase.INIT_MODE_RANDOM.setSeed(newSeed);
            AiCommand.applySeed(model, newSeed);
            return new CommandResult(CommandResultType.SUCCESS,
                    RANDOM_TO_RANDOM.formatted(Phase.INIT_MODE_RANDOM.getName(), oldSeed, Phase.INIT_MODE_RANDOM, newSeed));
        }
        return null;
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

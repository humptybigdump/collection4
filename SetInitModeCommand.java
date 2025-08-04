package codefight.command;

import codefight.model.CodeFight;
import codefight.model.game.Phase;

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
    private static final String ERROR_PHASE_NOT_EXIST = "phase %s does not exist";
    private static final String ERROR_STOP_NO_ARGS = "INIT_MODE_STOP does not accept any arguments";
    private static final String ERROR_INVALID_SEED = "the seed '%s' is not valid";
    private static final String ERROR_OUT_OF_RANGE = "the seed '%d' does not match the allowed range";

    private static final String HELP_MESSAGE = "Sets the initialization mode [STOP|RANDOM]";

    @Override
    public CommandResult execute(CodeFight model, String[] commandArguments) {

        if (commandArguments.length == 0) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGS);
        }

        Phase inputPhase = Phase.findPhaseByName(commandArguments[0]);
        if (inputPhase == null) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_PHASE_NOT_EXIST.formatted(commandArguments[0]));
        }

        return switch (inputPhase) {
            case INIT_MODE_STOP -> changeFromStop(model, commandArguments);
            case INIT_MODE_RANDOM -> changeFromRandom(model, commandArguments);
            default -> new CommandResult(CommandResultType.FAILURE, ERROR_INVALID_SEED);
        };
    }

    private CommandResult changeFromStop(CodeFight model, String[] commandArguments) {
        Phase currentGameMode = model.getGameMode();

        if (commandArguments.length >= REQUIRED_ARGS_RANDOM) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_STOP_NO_ARGS);
        } else if (currentGameMode == Phase.INIT_MODE_STOP) {
            return new CommandResult(CommandResultType.SUCCESS, null);
        }

        int currentSeed = model.getSeed();
        model.setGameMode(Phase.INIT_MODE_STOP);
        model.applySeed(Phase.INIT_MODE_STOP, 0);
        return new CommandResult(CommandResultType.SUCCESS,
                RANDOM_TO_STOP.formatted(currentGameMode.name(), currentSeed, Phase.INIT_MODE_STOP.name()));
    }

    private CommandResult changeFromRandom(CodeFight model, String[] commandArguments) {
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
            oldSeed = model.getSeed();
        }

        return switch (currentGameMode) {
            case INIT_MODE_STOP -> {
                model.setGameMode(Phase.INIT_MODE_RANDOM);
                model.applySeed(Phase.INIT_MODE_RANDOM, newSeed);
                yield new CommandResult(CommandResultType.SUCCESS,
                        STOP_TO_RANDOM.formatted(currentGameMode, Phase.INIT_MODE_RANDOM, newSeed));
            }
            case INIT_MODE_RANDOM -> {
                if (newSeed == oldSeed) {
                    yield new CommandResult(CommandResultType.SUCCESS, null);
                }
                model.applySeed(Phase.INIT_MODE_RANDOM, newSeed);
                yield new CommandResult(CommandResultType.SUCCESS,
                        RANDOM_TO_RANDOM.formatted(Phase.INIT_MODE_RANDOM, oldSeed, Phase.INIT_MODE_RANDOM, newSeed));
            }
            default -> null;
        };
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
        return -1;
    }
}

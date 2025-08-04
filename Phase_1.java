package codefight.model.game;

/**
 * Represents a phase of the game.
 *
 * @author ugmom
 */
public enum Phase {
    /**
     * This represents the initialisation phase.
     */
    INIT_PHASE("INIT_PHASE", 0),
    /**
     * This represents the game phase.
     */
    GAME_PHASE("GAME_PHASE", 0),
    /**
     * This represents any phase.
     */
    UNIVERSAL("UNIVERSAL", 0),
    /**
     * This represents a game mode with a seed.
     */
    INIT_MODE_RANDOM("INIT_MODE_RANDOM", 0),
    /**
     *  This represents a standard game mode.
     */
    INIT_MODE_STOP("INIT_MODE_STOP", 0);

    private static final String ERROR_RANDOM_SEED_ONLY = "%s cannot have a seed";

    private final String name;
    private int seed;
    
    /**
     * Constructs a phase.
     *
     * @param name is the name of the phase.
     * @param seed is only relevant for INIT_MODE_RANDOM.
     */
    Phase(String name, int seed) {
        this.name = name;
        this.seed = seed;
    }
    
    /**
     * Gets the name of the phase as a string.
     *
     * @return the name of the phase.
     */
    public String getName() {
        return this.name;
    }
    
    /**
     * Gets the current seed.
     *
     * @return the seed.
     * @throws UnsupportedOperationException if a seed of other phases is requested.
     */
    public int getSeed() {

        if (this != INIT_MODE_RANDOM) {
            throw new UnsupportedOperationException(ERROR_RANDOM_SEED_ONLY.formatted(this.name));
        }

        return this.seed;
    }
    
    /**
     * Replaces the current seed with the new seed.
     *
     * @param seed is the new seed.
     * @throws UnsupportedOperationException if the phase isn't INIT_MODE_RANDOM.
     */
    public void setSeed(int seed) {

        if (this != INIT_MODE_RANDOM) {
            throw new UnsupportedOperationException(ERROR_RANDOM_SEED_ONLY.formatted(this.name));
        }

        this.seed = seed;
    }
    
    /**
     * Looks for a Phase object which is associated with the inquired String.
     *
     * @param name is the name of the phase.
     * @return the respective Phase object.
     */
    public static Phase findPhaseByName(String name) {
        for (Phase phase : values()) {
            if (phase.getName().equals(name)) {
                return phase;
            }
        }
        return null;
    }
}

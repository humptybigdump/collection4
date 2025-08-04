package codefight.model.game;

import java.util.Arrays;

/**
 * Represents a phase of the game.
 *
 * @author ugmom
 */
public enum Phase {
    /**
     * This represents the initialisation phase.
     */
    INIT_PHASE,
    /**
     * This represents the game phase.
     */
    GAME_PHASE,
    /**
     * This represents any phase.
     */
    UNIVERSAL,
    /**
     * This represents a game mode with a seed.
     */
    INIT_MODE_RANDOM,
    /**
     *  This represents a standard game mode.
     */
    INIT_MODE_STOP;

    
    /**
     * Looks for a Phase object which is associated with the inquired String.
     *
     * @param name is the name of the phase.
     * @return the respective Phase object.
     */
    public static Phase findPhaseByName(String name) {
        return Arrays.stream(values()).filter(p -> p.name().equals(name)).findFirst().orElse(null);
    }
}

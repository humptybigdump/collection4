package codefight.model.game;

/**
 * Handles the phases.
 * @author ugmom
 */
public class PhaseHandler {
    private Phase phase;
    private Phase gamePhase;

    /**
     * Constructs a phase handler.
     * @param phase is the init phase
     * @param gamePhase is the game phase
     */
    public PhaseHandler(Phase phase, Phase gamePhase) {
        this.phase = phase;
        this.gamePhase = gamePhase;
    }

    /**
     * Gets the init phase.
     * @return the init phase
     */
    public Phase getPhase() {
        return phase;
    }

    /**
     * Gets the game mode.
     * @return the game mode
     */
    public Phase getGameMode() {
        return gamePhase;
    }

    /**
     * Changes the init phase.
     * @param phase the init phase
     */
    public void setPhase(Phase phase) {
        this.phase = phase;
    }

    /**
     * Changes the game mode.
     * @param gamePhase is the new game mode
     */
    public void setGameMode(Phase gamePhase) {
        this.gamePhase = gamePhase;
    }

    /**
     * Resets the phase handler.
     */
    public void reset() {
        this.phase = Phase.INIT_PHASE;
    }
}

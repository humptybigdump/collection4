package codefight.model.player;

/**
 * Provider of players.
 * @author ugmom
 */
@FunctionalInterface
public interface PlayerProvider {
    /**
     * Executes the request on the caller's behalf.
     * @param handler is the player handler
     * @return the provided player
     */
    Player provide(PlayerHandler handler);
}

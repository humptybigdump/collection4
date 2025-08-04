package codefight.model.player;

/**
 * Represents a request which involves a player.
 * @author ugmom
 */
@FunctionalInterface
public interface PlayerRequest {
    /**
     * Executes the handler of the caller's behalf.
     * @param handler is the player handler
     */
    void execute(PlayerHandler handler);
}

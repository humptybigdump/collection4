package codefight.model.player;

import java.util.ArrayList;
import java.util.List;

/**
 * Regulates the logic involving the players.
 *
 * @see Player
 *
 * @author ugmom
 */
public class PlayerHandler {
    private static final Player SYSTEM = new Player("SYSTEM", null);

    private final List<Player> players;
    private final List<Player> participants;
    private final List<Player> losers;
    private Player currentPlayer;

    private int turn;

    /**
     * Constructs a player handler.
     */
    public PlayerHandler() {
        players = new ArrayList<>();
        participants = new ArrayList<>();
        losers = new ArrayList<>();
        currentPlayer = null;
        turn = 0;
    }

    /**
     * Adds a player to catalogue.
     * @param player is the new player
     */
    public void addPlayer(Player player) {
        players.add(player);
    }

    /**
     * Removes a player from the catalogue.
     * @param player is the player to be removed
     * @return {@code true} if the player was present {@code false} otherwise
     */
    public boolean removePlayer(Player player) {
        return players.remove(player);
    }

    /**
     * Looks for a player with the specified name.
     * @param name is the name of the player
     * @return the specified the player or {@code null} if not found
     */
    public Player findPlayer(String name) {
        return this.players.stream().filter(p -> p.getName().equals(name)).findFirst().orElse(null);
    }

    /**
     * Looks for a participant with the specified name.
     * @param name is the name of the participant
     * @return the specified the participant or {@code null} if not found
     */
    public Player findParticipant(String name) {
        return this.participants.stream().filter(p -> p.toString().equals(name)).findFirst().orElse(null);
    }

    /**
     * Checks if the specified player is in the list.
     * @param player is the specified player
     * @return {@code true} if present {@code false} otherwise
     */
    public boolean exists(Player player) {
        return this.players.contains(player);
    }

    /**
     * Gets the list of participants.
     * @return the list of participants
     */
    public List<Player> getParticipants() {
        return new ArrayList<>(participants);
    }

    /**
     * Adds all participants to the participants list.
     * @param participants the list of participants partaking in the game
     */
    public void addAllParticipants(List<Player> participants) {
        this.participants.addAll(participants);
    }

    /**
     * Registers the player as a loser.
     * @param loser is the player that lost
     */
    public void addLoser(Player loser) {
        losers.add(loser);
    }

    /**
     * Gets the current player.
     * @return the current player
     */
    public Player getCurrentPlayer() {
        return this.currentPlayer;
    }

    /**
     * Passes the turn.
     */
    public void passTurn() {
        do {
            turn = (turn + 1) % participants.size();
            currentPlayer = participants.get(turn);
        } while (currentPlayer.hasStopped() && stillRunning());
    }

    /**
     * Resets the player handler.
     */
    public void reset() {
        participants.forEach(Player::reset);
        participants.clear();
        losers.clear();
        currentPlayer = null;
        turn = 0;
    }


    /**
     * Gets the System player, which represents nobody.
     * @return the system player
     */
    public static Player getSystem() {
        return SYSTEM;
    }

    /**
     * Checks if there are players that are still running.
     * @return {@code true} if there are {@code false} otherwise
     */
    public boolean stillRunning() {
        return losers.size() != participants.size();
    }

    /**
     * Starts the game, by selecting the first participant that was added to the list.
     */
    public void startGame() {
        currentPlayer = participants.get(0);
    }

}

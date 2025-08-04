package codefight.model.player;

import codefight.model.memory.MemoryCommand;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Objects;

/**
 * Represents a player.
 *
 * @author ugmom
 */
public class Player implements Iterable<MemoryCommand> {

    private static final String UNKNOWN_BOMB_SYMBOL = "Bomb symbol was an unexpected value and cannot be accepted";
    private static final String UNKNOWN_PLAYER_SYMBOL = "Player symbol was an unexpected value and cannot be accepted";
    private static final char DUPLICATE_SYMBOL = '#';
    
    private final String name;
    private String symbol;
    private String bomb;

    private int id = 0;
    private int position = 0;
    private int executionCounter = 0;

    private final List<MemoryCommand> memoryCommands;
    private boolean hasStopped = false;
    private boolean isDuplicate = false;
    
    /**
     * Constructs a player.
     *
     * @param name           is the name of the player.
     * @param memoryCommands are the commands of the player.
     */
    public Player(String name, List<MemoryCommand> memoryCommands) {
        this.name = name;
        this.memoryCommands = memoryCommands;
    }
    
    /**
     * Constructs a copy of a player.
     * @param other        is the name of the player.
     * @param id            is the identifier for duplicates.
     */
    public Player(Player other, int id) {
        this.name = other.name;
        // Deep copy
        List<MemoryCommand> clone = new ArrayList<>();
        for (MemoryCommand command : other.memoryCommands) {
            MemoryCommand cloneCommand = new MemoryCommand(command);
            clone.add(cloneCommand);
        }
        this.memoryCommands = clone;
        this.id = id;
        this.executionCounter = 0;
        other.isDuplicate = true;
        this.isDuplicate = true;
    }

    /**
     * Checks if the player has stopped.
     *
     * @return true if has stopped, false otherwise.
     */
    public boolean hasStopped() {
        return this.hasStopped;
    }

    /**
     * Stops the player.
     */
    public void stop() {
        this.hasStopped = true;
    }
    
    /**
     * Gets the name of the player.
     *
     * @return the name of the player.
     */
    public String getName() {
        return this.name;
    }
    
    /**
     * Gets the current position of the player.
     * @return the current position.
     */
    public int getPosition() {
        return position;
    }

    /**
     * Gets the inherent commands of the player.
     *
     * @return the commands of player.
     */
    public List<MemoryCommand> getMemoryCommands() {
        return new ArrayList<>(memoryCommands);
    }
    
    /**
     * Changes the position of the player.
     * @param position is the new position.
     */
    public void setPosition(int position) {
        this.position = position;
        
    }
    
    /**
     * Moves the player by one space.
     *
     * @param memoryLength is the length of the memory.
     */
    public void nextPosition(int memoryLength) {
        position = (position + 1) % memoryLength;
    }
    
    /**
     * Gets the symbol for the bomb.
     * @return is the bomb symbol.
     */
    public String getBomb() {
        return bomb;
    }
    
    /**
     * Replaces the symbol for the bomb.
     * @param bomb is the new bomb symbol.
     * @throws IllegalArgumentException if the bomb symbol is null.
     */
    public void setBomb(String bomb) {
        if (bomb == null) {
            throw new IllegalArgumentException(UNKNOWN_BOMB_SYMBOL);
        }

        this.bomb = bomb;
    }
    
    /**
     * Replaces the symbol for the player.
     * @param symbol is the new symbol.
     * @throws IllegalArgumentException if the player symbol is null.
     */
    public void setSymbol(String symbol) {
        if (symbol == null) {
            throw new IllegalArgumentException(UNKNOWN_PLAYER_SYMBOL);
        }
        
        this.symbol = symbol;
    }
    
    /**
     * Gets the respective player symbol.
     *
     * @return is the player symbol.
     */
    public String getSymbol() {
        return symbol;
    }

    /**
     * Gets the number of times the player has executed commands.
     * @return is the number of executions.
     */
    public int getExecutionCounter() {
        return executionCounter;
    }
    
    /**
     * Increases the execution counter of the player.
     */
    public void executed() {
        this.executionCounter++;
    }


    /**
     * Resets the player information.
     */
    public void reset() {
        this.position = 0;
        this.executionCounter = 0;
        this.hasStopped = false;
        this.isDuplicate = false;
    }
    
    @Override
    public String toString() {
        return (isDuplicate) ? name + DUPLICATE_SYMBOL + id : name;

    }

    @Override
    public int hashCode() {
        return 42 * Objects.hash(name, symbol, bomb);
    }

    @Override
    public boolean equals(Object other) {
        return this == other || other instanceof Player player && name.equals(player.name) && id == player.id;
    }

    @Override
    public Iterator<MemoryCommand> iterator() {
        return memoryCommands.iterator();
    }
}

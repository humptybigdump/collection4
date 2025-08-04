public class Player implements Comparable<Player>{
    private final String name;
    private final String id;
    private int score;
    private static final String OUTPUT_FORMAT = "Name: %s, ID: %s, Score: %d";

    public Player(String name, String id) {
        this.name = name;
        this.id = id;
        this.score = 0;
    }

    public String getName() { //only initialize required getters and setters
        return name;
    }

    public String getId() {
        return id;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    @Override
    public String toString() {
        return String.format(OUTPUT_FORMAT, name, id, score);
    }

    @Override
    public int compareTo(Player other) {
        return Integer.compare(other.score, this.score);
    }
}
